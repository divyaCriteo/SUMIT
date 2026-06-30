/**
* @File Name : Crt_OrderLookup_LWCCtrl.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : December 23, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 23, 2025 |   | Initial Version
**/

public class Crt_OrderLookup_LWCCtrl {

    public class ProductAggregationDTO {
        //@AuraEnabled public Id product2Id;
        @AuraEnabled public String compositeKey;
        @AuraEnabled public String productName;
        @AuraEnabled public String productCode;
        @AuraEnabled public String totalUnitPrice;
        

        public ProductAggregationDTO(String compositeKey, String productName, String productCode, String totalUnitPrice) {
            //this.product2Id = product2Id;
            this.compositeKey = compositeKey;
            this.productName = productName;
            this.productCode = productCode;
            this.totalUnitPrice = totalUnitPrice;
        }
    }

    @AuraEnabled
    public static List<ProductAggregationDTO> getProductAggregationsByReference(Id orderId,String TechReference, String replacePreviousOrder) {
		system.debug('orderId-->'+orderId);
		system.debug('TechReference-->'+TechReference);
        // Early return if no Id
        if (orderId == null) {
            system.debug('orderId1-->'+orderId);
            return new List<ProductAggregationDTO>();

            }

		
		if (String.isBlank(TechReference)) {return new List<ProductAggregationDTO>();}

        /*List<AggregateResult> rollups = [
            SELECT Product2Id pId, SUM(UnitPrice) totalPrice
            FROM OrderItem
            WHERE Order.Crt_TECH_Reference_Number__c = :TechReference
            GROUP BY Product2Id
        ];
		if (rollups.isEmpty()) {return new List<ProductAggregationDTO>();}*/
		/*Set<Id> productIds = new Set<Id>();
        for (AggregateResult ar : rollups) {
            Id pId = (Id) ar.get('pId');
            if (pId != null) productIds.add(pId);
			Decimal total = (Decimal) ar.get('totalPrice');
			system.debug('Product2Id Amount:'+pId+'-'+total);
			results.add(new ProductAggregationDTO(
                pId,'', '',
                total != null ? total : 0
            ));
        }*/
        system.debug('**replacePreviousOrder**'+replacePreviousOrder);
        List<OrderItem> orderProducts = new List<OrderItem>();
        if(replacePreviousOrder == 'Yes'){
            orderProducts = [SELECT Product2Id , UnitPrice,Crt_Retailer__c FROM OrderItem WHERE OrderId != :orderId AND Order.Status = 'Completed' AND Order.Crt_TECH_Reference_Number__c = :TechReference];
        system.debug('**orderProducts if**'+orderProducts);
        } else {
            orderProducts = [SELECT Product2Id , UnitPrice,Crt_Retailer__c FROM OrderItem WHERE Order.Status = 'Completed' AND Order.Crt_TECH_Reference_Number__c = :TechReference];
            system.debug('**orderProducts else**'+orderProducts);
        }
		Map<String,Decimal> product2IdAmountMap = new Map<String,Decimal>();//Map<Id,Decimal>
		for(OrderItem oItem : orderProducts){
            System.debug('oItem.Product2Id'+ oItem.Product2Id);
            System.debug('oItem.Crt_Retailer__c'+ oItem.Crt_Retailer__c);
			String compositeKey = String.valueOf(oItem.Product2Id) + '*' + oItem.Crt_Retailer__c;//SF1-27396
            system.debug('compositeKey '+compositeKey);
			if(!product2IdAmountMap.containskey(compositeKey)){ //!product2IdAmountMap.containskey(oItem.Product2Id)
				Decimal amt = oItem.UnitPrice;
                system.debug('if amt:'+amt);
				product2IdAmountMap.put(compositeKey,amt);//product2IdAmountMap.put(oItem.Product2Id,amt);
			}
			else {
				//Decimal amount = oItem.UnitPrice + product2IdAmountMap.get(oItem.Product2Id+'*'+oItem.Crt_Retailer__c);
                //product2IdAmountMap.put(oItem.Product2Id,amount);
                Decimal amount = oItem.UnitPrice + product2IdAmountMap.get(compositeKey);
                system.debug('else amount:'+amount);
				product2IdAmountMap.put(compositeKey,amount);
			}		
		}
        
		if(product2IdAmountMap == null) {
            System.debug('**product2IdAmountMap**'+product2IdAmountMap);
            return new List<ProductAggregationDTO>();}
        List<ProductAggregationDTO> results = new List<ProductAggregationDTO>();
        for(String pId : product2IdAmountMap.keyset()){
			//system.debug('Product2Id Amount:'+pId+'*'+product2IdAmountMap.get(pId));
			String total = String.valueOf(product2IdAmountMap.get(pId)); 
			results.add(new ProductAggregationDTO(
                pId,'', '', total
            ));

		}
        System.debug('**results**'+results);
        return results;
    }
}