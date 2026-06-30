/**
 * Mapper responsible for translating Order-related downstream requests into Order platform events.
 * Builds the Order payload (DTO) and serializes it to JSON for inclusion in the platform event,
 * including basic normalization (cleaning, date extraction, order number parsing).
 */

public inherited sharing class Crt_PFEventMapper_Order extends Crt_PFEventMapper_Abstract{

    public static final String STATUS_REPLACED = 'Replaced';
    public static final String STATUS_COMPLETED = 'Completed';
    public static final String STATUS_SUBMITTED = 'Submitted';
    public static final String CHANGE_ORDER = 'Change order';

    private static final string TYPE_ORDERINIT = 'Order Init';

    private static Crt_PFEventMapper_Order INSTANCE;

    private Map<Id, List<SOBject>> MAP_OF_ORDER_TO_ORDER_ITEMS;

    public Crt_PFEventMapper_Order(List<Crt_Downstream_Request__c> allDownstreamRequests){
        super(allDownstreamRequests);
    }

    public static Crt_PFEventMapper_Order getInstance(List<Crt_Downstream_Request__c> allDownstreamRequests){
        if(INSTANCE == null){
            INSTANCE = new Crt_PFEventMapper_Order(allDownstreamRequests);
        }
        return INSTANCE;
    }
    
    public override Object computePayload(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        
        Crt_DReq_PFEvent_Payloads_Wrap.Order_DTO orderDTO = new Crt_DReq_PFEvent_Payloads_Wrap.Order_DTO();
        Crt_OrderDatesWrapper orderDetails = retrieveDates(downstreamRequestToMap);
        Date startDate = orderDetails.earliestStartDate;
        Date endDate = orderDetails.latestEndDate;

        orderDTO.Order.OrderGUID                     = cleanString(downstreamRequestToMap.Crt_Order__r?.Crt_SF1_GUID__c);
        orderDTO.Order.POnumber                      = cleanString(downstreamRequestToMap?.Crt_Order__r.Crt_PO_Number__c);
        orderDTO.Order.OrderNumber                   = extractOrderNumber(downstreamRequestToMap.Crt_Order__r?.Crt_TECH_Reference_Number__c);
        orderDTO.Order.OrderStatus                   = computeStatus(downstreamRequestToMap);
        orderDTO.Order.StartDate                     = cleanString(''+startDate); // Would be better in cleanDateTime but to be aligned with origin, giving a cleanString
        orderDTO.Order.EndDate                       = cleanString(''+endDate);
        orderDTO.Order.OrderCurrency                 = cleanString(downstreamRequestToMap.Crt_Order__r?.CurrencyIsoCode);
        orderDTO.Subscription.SubscriptionGUID       = cleanString(downstreamRequestToMap.Crt_Subscription__r?.Crt_SF1_GUID__c);
        // Products
        List<OrderItem> orderItemsToAddToDTO = retrieveOrderItems(downstreamRequestToMap);
        for(OrderItem loopOrderItem : orderItemsToAddToDTO){
            Crt_DReq_PFEvent_Payloads_Wrap.OrderProductInfo orderProductInfo = computeProductDTOFromOrderItem(loopOrderItem);
            orderDTO.Product.add(orderProductInfo);
        }
        return orderDTO;
    }

    public override SObject mapDownstreamRequestToPlatformeEvent(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
        Crt_Order_Create_Event__e createOrderEvent = (Crt_Order_Create_Event__e)Crt_Order_Create_Event__e.sObjectType.newSObject(null, true);
        createOrderEvent.Crt_SF1_GUID__c = downstreamRequestToMap.Crt_SF1_GUID__c;
        createOrderEvent.Crt_Operation__c = downstreamRequestOperation;
        createOrderEvent.Crt_Payload__c = generatePayloadAsAString(downstreamRequestToMap, downstreamRequestOperation);
        return createOrderEvent;
    }

    private Crt_OrderDatesWrapper retrieveDates(Crt_Downstream_Request__c downstreamRequestToMap){
        Boolean isAChangeOrder = isAChangeOrder(downstreamRequestToMap);

        if (isAChangeOrder) {
            Crt_OrderDatesWrapper orderDetails = retrieveOrderDateSpan(downstreamRequestToMap);
            return orderDetails;
        } else {
            Crt_OrderDatesWrapper orderDetails = new Crt_OrderDatesWrapper();
            orderDetails.earliestStartDate = downstreamRequestToMap.Crt_Order__r.EffectiveDate;
            orderDetails.latestEndDate = downstreamRequestToMap.Crt_Order__r.EndDate;
            return orderDetails;
        }
    }

    private static Boolean isAChangeOrder(Crt_Downstream_Request__c downstreamRequestToMap){
        Boolean isAChangeOrder = downstreamRequestToMap.Crt_Order__r.Type == CHANGE_ORDER; 
        isAChangeOrder = isAChangeOrder && downstreamRequestToMap.Crt_Order__r.Crt_Replace_Previous_Order__c != null;
        isAChangeOrder = isAChangeOrder && downstreamRequestToMap.Crt_Order__r.ContractID != null;
        isAChangeOrder = isAChangeOrder && downstreamRequestToMap.Crt_Order__r.Crt_TECH_Reference_Number__c != null;
        return isAChangeOrder;
    }


    
    /**
     * Extracts the effective order number from an external or reference identifier.
     *
     * Supported input formats:
     * - O-yyy      returns yyy
     * - IO-yyy     returns yyy
     * - C-xxx-yyy  returns yyy (third segment)
     *
     * If the input does not match a supported format, the original value is returned unchanged.
     * Null or blank inputs result in an empty string.
     *
     * @param orderNumber the raw identifier (e.g., "O-12345", "IO-67890", "C-ABC-54321")
     * @return the extracted order number, the original value if not recognized, or an empty string if blank/null
     */
    @testVisible
    private String extractOrderNumber(String orderNumber){
        if(String.isBlank(orderNumber)){
            return '';
        }
        Matcher m = Pattern.compile('^(C-[^-]+|O|IO)-(.+)$').matcher(orderNumber);
        String returnValue = '';
        if (m.matches()) {
            returnValue = m.group(2);
        }
        return returnValue;
    }

    private String computeStatus(Crt_Downstream_Request__c downstreamRequestToMap){
        //SF1-27407 - Start
        String subStatusSalesforceValue =  cleanString(downstreamRequestToMap.Crt_Order__r.Crt_Sub_Status__c);
        switch on subStatusSalesforceValue {
            when 'Cancelled - Termination' {
                return 'Terminated';
            } 
            when 'Cancelled - Error' {
                return 'Cancelled';
            }
            when else{
                return cleanString(downstreamRequestToMap.Crt_Order__r?.Status);
            }
        }
    }



    /*
     * 
     * 
     * 
     * ⚠️ WARNING: This method is invoked inside a loop during downstream request mapping.
     * If the mapping volume increases, this implementation may contribute to hitting Salesforce
     * governor limits (e.g., "Too many SOQL queries: 101").
     *
     * 🚨 In case such limit errors appear, this method will likely require an evolution:
     * consider bulkification, query consolidation, caching, or moving SOQL outside of loops.
     * 
     * SF1-25039 ,SF1-25932
     * Method to retrieve the earliest start date and latest end date of all the related orders
     * Param : dSRequest
     * Return Type: Crt_OrderDatesWrapper
     */
    @testVisible
    private Crt_OrderDatesWrapper retrieveOrderDateSpan(Crt_Downstream_Request__c dSRequest) {
        List<Order> listOfRelatedOrders = new List<Order>();
        Date earliestStartDate;
        Date latestEndDate;
        if (dSRequest.Crt_Order__r.Crt_Replace_Previous_Order__c == 'Yes') {
            listOfRelatedOrders = [
                SELECT Id, Type, EffectiveDate, EndDate
                FROM Order
                WHERE Crt_TECH_Reference_Number__c = :dSRequest.Crt_Order__r.Crt_TECH_Reference_Number__c AND ContractId = :dSRequest.Crt_Order__r.ContractId AND (Status = :STATUS_REPLACED OR Status = :STATUS_COMPLETED OR Status =:STATUS_SUBMITTED)
            ];
        } else if (dSRequest.Crt_Order__r.Crt_Replace_Previous_Order__c == 'No') {
            listOfRelatedOrders = [
                SELECT Id, Type, EffectiveDate, EndDate
                FROM Order
                WHERE Crt_TECH_Reference_Number__c = :dSRequest.Crt_Order__r.Crt_TECH_Reference_Number__c AND ContractId = :dSRequest.Crt_Order__r.ContractId AND (Status = :STATUS_COMPLETED OR Status =:STATUS_SUBMITTED)
            ];
        }

        if (!listOfRelatedOrders.isEmpty()) {
            earliestStartDate = listOfRelatedOrders[0].EffectiveDate;
            latestEndDate = listOfRelatedOrders[0].EndDate;

            for (Order ord : listOfRelatedOrders) {
                if (ord.EffectiveDate != null && (earliestStartDate == null || ord.EffectiveDate < earliestStartDate)) {
                    earliestStartDate = ord.EffectiveDate;
                }
                if (ord.EndDate != null && (latestEndDate == null || ord.EndDate > latestEndDate)) {
                    latestEndDate = ord.EndDate;
                }
            }
        }
        Crt_OrderDatesWrapper orderDetails = new Crt_OrderDatesWrapper();
        orderDetails.earliestStartDate = earliestStartDate;
        orderDetails.latestEndDate = latestEndDate;
        return orderDetails;
    }

    private Crt_DReq_PFEvent_Payloads_Wrap.OrderProductInfo computeProductDTOFromOrderItem(OrderItem orderItem){
        Crt_DReq_PFEvent_Payloads_Wrap.OrderProductInfo productDTOToReturn = new Crt_DReq_PFEvent_Payloads_Wrap.OrderProductInfo();

        productDTOToReturn.OrderProductName = cleanString(orderItem.Product2?.Name);
        productDTOToReturn.BillingFrequency = cleanString(orderItem.vlocity_cmt__RecurringUOM__c);
        productDTOToReturn.StartDate        = cleanDate(orderItem.ServiceDate);
        productDTOToReturn.EndDate          = cleanDate(orderItem.EndDate);
        productDTOToReturn.Amount           = orderItem.vlocity_cmt__FinancedAmountTotal__c != null ? orderItem.vlocity_cmt__FinancedAmountTotal__c : 0;
        productDTOToReturn.Percentage       = orderItem.vlocity_cmt__OneTimeMargin__c != null ? orderItem.vlocity_cmt__OneTimeMargin__c : 0;

        return productDTOToReturn;
    }

    /**
     * Build a map that can be called in a loop to retrieve OrderItems related to the Order of the downstream request being processed, and transform them into product info DTOs to be included in the payload.
     */
    private List<OrderItem> retrieveOrderItems(Crt_Downstream_Request__c downstreamRequestToMap){
        // First call ? init map !
        if(MAP_OF_ORDER_TO_ORDER_ITEMS == null){
            MAP_OF_ORDER_TO_ORDER_ITEMS = new Map<Id, List<OrderItem>>();

            Set<Id> setOfOrderIds = new Set<Id>();
            for(Crt_Downstream_Request__c loopDownstreamRequest : allDownstreamRequests){
                if(loopDownstreamRequest.Crt_Type__c == TYPE_ORDERINIT){
                    setOfOrderIds.add(loopDownstreamRequest.Crt_Order__c);
                }
            }
            List<OrderItem> orderItems = [
                SELECT
                    Id,
                    OrderId,
                    Product2.Crt_SendtoBRIM__c,
                    Product2.Name,
                    vlocity_cmt__RecurringUOM__c,
                    ServiceDate,
                    EndDate,
                    vlocity_cmt__FinancedAmountTotal__c,
                    vlocity_cmt__OneTimeMargin__c
                FROM
                    OrderItem
                WHERE
                    OrderId IN:setOfOrderIds
                        AND
                    Product2.Crt_SendtoBRIM__c = 'Yes'
            ];
            // Transform the list to a Map of OrderId - List of OrderItems
            MAP_OF_ORDER_TO_ORDER_ITEMS = transformListOfOrderItemsToAMapOfIdOfOrderToOrderItems(orderItems);    
        }
        List<OrderItem> orderItemsToReturn = MAP_OF_ORDER_TO_ORDER_ITEMS.get(downstreamRequestToMap.Crt_Order__c);
        return Crt_Helper_CommonUtils.isEmptyList(orderItemsToReturn) ? new List<OrderItem>() : orderItemsToReturn;
    }

    private Map<Id, List<OrderItem>> transformListOfOrderItemsToAMapOfIdOfOrderToOrderItems(List<OrderItem> orderItems){
        Map<Id, List<OrderItem>> mapOfOrderToOrderItems = new Map<Id, List<OrderItem>>();
        if(Crt_Helper_CommonUtils.isEmptyList(orderItems)){
            return mapOfOrderToOrderItems;
        }
        for(OrderItem loopOrderItem : orderItems){
            if(!mapOfOrderToOrderItems.containsKey(loopOrderItem.OrderId)){
                mapOfOrderToOrderItems.put(loopOrderItem.OrderId, new List<OrderItem>());
            }
            mapOfOrderToOrderItems.get(loopOrderItem.OrderId).add(loopOrderItem);
        }
        return mapOfOrderToOrderItems;
    }


    public override String getClassNameForLoggin(){
        return 'Crt_PFEventMapper_Order';
    }



    public class Crt_OrderDatesWrapper {
        public Date earliestStartDate;
        public Date latestEndDate;
    }
}