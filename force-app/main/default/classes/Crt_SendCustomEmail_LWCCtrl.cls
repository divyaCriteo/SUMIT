/**
* @File Name : Crt_SendCustomEmail_LWCCtrl.cls
* @Description : Class to create custom email component
* @Author : Kalyani Vairagade (LTIM) 
* @Last Modified By : Kalyani Vairagade (LTIM) 
* @Last Modified On : September 8, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 8, 2025 | Kalyani Vairagade (LTIM) | Initial Version Created the class as a part of SF1-22286
* 2.0 | October 24, 2025  | Kalyani Vairagade (LTIM) | Change the table display to query it from order product instead opportunity product SF1-25110
* 2.1 | 07/11/2025 | Bartosz Jagiello | SF1-24634 : Order Flow - Order reference new management
* 2.2 | 19/11/2025  | Kalyani Vairagade (LTIM) | SF1-25938: Added method updateOrderOnClickConfirmAck to update order on click marked as confirm
* 2.3 | 19/12/2025 | Mallesh Gavara(LTIM)| SF1-26368 [SF1] Order - Client Acknowledgement email template adjustments (feedback from CS)
**/

public without sharing class Crt_SendCustomEmail_LWCCtrl {

    public static final String PRODUCT_NAME = 'ProductName';
    public static final String OPPORTUNITY_NAME = 'OpportunityName';
    public static final String RETAILER_NAME = 'Crt_Retailer__c';
    public static final String EXPECTED_LAUNCH_DATE = 'ServiceDate';
    public static final String EXPECTED_END_DATE = 'EndDate';
    public static final String PREVIOUS_AMOUNT = 'CRT_Previous_Amount__c';
    public static final String ORDER_AMOUNT = 'CRT_Order_Amount__c';
    public static final String UNIT_PRICE = 'UnitPrice';
    public static final String COMMERCE_MAX_SERVICES = 'Commerce Max Services';
    public static final String CMAX_PLATFORM = 'CMax';
    public static final List<String> PLATFORM_LIST = new List<String>{'CYield', 'CMax', 'CGrowth', 'CGrid'};
    public static final String CRITEO_LOGO_DOC = 'CriteoImageEmailTemplate';
    public static final String CRITEO_LOGO_DOC_TEST = 'CriteoImageEmailTemplateTest';
    public static final String EMAIL_CONFIRMATION_STATUS = 'Accepted';
    public static final Map<String, String> COLUMN_LABEL_MAP = new Map<String, String>{
                                                                                        'ProductName' => 'Product',
                                                                                        'OpportunityName' => 'Campaign Name',
                                                                                        'Crt_Retailer__c' => 'Retailer',
                                                                                        'CRT_Previous_Amount__c' => 'Original Budget',
                                                                                        'UnitPrice' => 'Added Budget',
                                                                                        'CRT_Order_Amount__c' => 'New Total Budget',
                                                                                        'ServiceDate' => 'Expected Start Date',
                                                                                        'EndDate' => 'End Date',
                                                                                        'CRT_Billing_Unit__c' => 'Billing Unit'
                                                                                    };                                                                                
    
    /**
    * @description : method to create dynamic email body
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : orderId - order id passed from lwc
    * @return      : string - returns the emailbody
    */
    @AuraEnabled(Cacheable=true)
    public static string getHtmlBody(String orderId){
        String htmlBody;
        
        Order orderDetails = [SELECT Id,
                                     OpportunityId,
                                     TotalAmount,
                                     Crt_TECH_Reference_Number__c,
                                     Account.Crt_Client_Name__c,
                                     Account.Crt_Country__c,
                                     Account.Website,
                                     Contract.Crt_IO_Name__c,
                                     Crt_Current_Cumulative_Amount__c,
                                     Crt_Adjusted_Amount__c,
                                     CurrencyIsoCode
                                     FROM Order 
                                     WHERE Id =:orderId WITH SYSTEM_MODE];
        //getting the image for email body
        String htmlTable = generateOrderLineItemsTable(orderId);
        
        String logoUrl = getCriteoLogoHtml();
        
        htmlBody = '<html>'+ '<body style="margin:0; padding:0; background-color:white;"><table width="100%" align="left" border="0" cellspacing="0" cellpadding="0" style="margin:0; text-align:left;"><tr><td align="left" style="padding-left:0;">'+logoUrl+'<br/></td></tr>'
        +'<tr><td align="left" style="padding-left:0;">Dear '+ 'Recipient' +',<br/></td></tr></table><br/><br/><table width="100%" align="left" border="0" cellspacing="0" cellpadding="0" style="margin:0; text-align:left;"><tr><td align="left" style="padding-left:0;"><br/>Please find below the details of your campaign '+'(reference: '+orderDetails.Crt_TECH_Reference_Number__c +'),'+' specifically related to '+orderDetails.Account.Crt_Client_Name__c+' in '+orderDetails.Account.Crt_Country__c+' – '+'<a href="'+orderDetails.Account.Website+'">'+orderDetails.Account.Website+'</a>'+' and associated with the Insertion Order '+orderDetails.Contract.Crt_IO_Name__c+','+'</td></tr></table><br/><br/><table width="100%" align="left" border="0" cellspacing="0" cellpadding="0" style="margin:0; text-align:left;"><tr><th align="left" style="padding-left:0; font-weight:bold;"><br/>•  Original Budget: <span style="font-weight:normal;">' +formatCurrencyField(orderDetails.Crt_Current_Cumulative_Amount__c,orderDetails.CurrencyIsoCode )+ '</span></th></tr><tr><th align="left" style="padding-left:0; font-weight:bold;">•   Added Budget: <span style="font-weight:normal;">' +formatCurrencyField(orderDetails.TotalAmount,orderDetails.CurrencyIsoCode)+'</span></th></tr><tr><th align="left" style="padding-left:0; font-weight:bold;">•  New Total Budget: <span style="font-weight:normal;">' +formatCurrencyField(orderDetails.Crt_Adjusted_Amount__c,orderDetails.CurrencyIsoCode )+'<br/></span></th></tr><tr><td height="25" style="font-size:0; line-height:0;">&nbsp;</td></tr></table><br/><br/><br/>' + htmlTable +'<br/>';
        
        htmlBody += '<br/><br/><table width="100%" align="left" border="0" cellpadding="0" cellspacing="0" style="margin:0; padding:0; border-collapse:collapse; text-align:left;"><tr><td align="left" style="padding:0; margin:0; line-height:1.4;"><br/>Please confirm these new campaign parameters by replying to this email.<br/></td></tr><tr><td align="left" style="padding:0; margin:0; line-height:1.4;"><br/>Kind Regards,<br/>'+UserInfo.getName()+'<br/>'+'<a href="">'+UserInfo.getUserEmail()+'</a>'+'</td></tr></table></body>'+'</html>';
        return htmlBody;
        
    }
    
    /**
    * @description : method to create table based on order line items present related to order 
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : orderId - order id
    * @return      : string - returns the htmltable
    */
    private static String generateOrderLineItemsTable(String orderId){
        String tableHTML ='';
         List<OrderItem> orderLineItems = [SELECT Id,
                                                  Product2.Name,
                                                  Product2Id,
                                                  Order.OpportunityId,
                                                  Order.Opportunity.Name,
                                                  CurrencyIsoCode,
                                                  Crt_Retailer__c,
                                                  CRT_Billing_Unit__c,
                                                  CRT_Budget_Type__c,
                                                  UnitPrice,
                                                  ServiceDate,
                                                  EndDate,
                                                  CRT_Previous_Amount__c,
                                                  CRT_Order_Amount__c
                                            FROM OrderItem 
                                            WHERE OrderId=:orderId WITH SYSTEM_MODE];
                          
        if(!orderLineItems.isEmpty()){
            // Check if Billing Unit has at least one value
            Boolean showBillingUnit = false;
            for (OrderItem oi : orderLineItems) {
                if (oi.CRT_Billing_Unit__c != null) {
                    showBillingUnit = true;
                    break;
                }
            }
            // Build the list of columns to display
            Set<String> columnsToDisplay = new Set<String>();
            for (String column : COLUMN_LABEL_MAP.keySet()) {
                if (column == 'CRT_Billing_Unit__c' && !showBillingUnit) {
                    continue; // Skip Billing Unit column
                }
                columnsToDisplay.add(column);
            }
            // Initializing  the HTML table
            tableHTML = '<table align="left" style="border: 1px solid; text-align:left;">';
            
            // Creating the table headers
            tableHTML += '<tr>';
            for (String column : columnsToDisplay) {
                String columnLabel = COLUMN_LABEL_MAP.get(column);
                tableHTML += '<th align="left" style="border:1px solid;">' + columnLabel + '</th>';
            }
            tableHTML += '</tr>';
            
            // Creating the table rows
            for (OrderItem lineItem : orderLineItems) {
                tableHTML += '<tr>';
                for (String column : columnsToDisplay) {
                    String formattedValue = formatValue(lineItem, column); 
                    tableHTML += '<td align="left" style="border:1px solid; padding:5px;">' + (formattedValue != null ? formattedValue : '') + '</td>';
                }
            }
            tableHTML += '</tr>';
            tableHTML += '</table>';
        }
        
        
        return tableHTML;
    }
    
    /**
    * @description : method formats the values for date and currency fields and other fields as needed
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : lineItem - opportunity line items and column- column name
    * @return      : string - returns the formatted value
    */
    private static String formatValue(OrderItem lineItem, String column) {
        if (lineItem == null || String.isBlank(column)){ return '';}
        if (column == PRODUCT_NAME) {
            return formatProductName(lineItem.Product2);
        } else if (column == OPPORTUNITY_NAME) {
            return lineItem.Order.OpportunityId != null && lineItem.Order.Opportunity.Name != null
            ? lineItem.Order.Opportunity.Name 
            : '';
        } else if (column == RETAILER_NAME) {
            return formatRetailerName(lineItem.Crt_Retailer__c);
        } else if (column == EXPECTED_LAUNCH_DATE || column == EXPECTED_END_DATE) {
            return formatDateField(lineItem, column);
        } else if (column == UNIT_PRICE) {
            return formatCurrencyField(lineItem.UnitPrice, lineItem.CurrencyIsoCode);
        }else if (column == PREVIOUS_AMOUNT) {
            return formatCurrencyField(lineItem.CRT_Previous_Amount__c, lineItem.CurrencyIsoCode);
        }else if (column == ORDER_AMOUNT) {
            return formatCurrencyField(lineItem.CRT_Order_Amount__c, lineItem.CurrencyIsoCode);
        } else {
            Object value = lineItem.get(column);
            return value != null ? String.valueOf(value) : '';
        }
    }
    
    /**
    * @description : method adds formate product name
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : prod - product name
    * @return      : string - returns formated product name
    */
    private static String formatProductName(Product2 prod) {
        if (prod == null || String.isBlank(prod.Name)) {return '';}
        return prod.Name.startsWith(CMAX_PLATFORM) ? COMMERCE_MAX_SERVICES : prod.Name;
    }
    
    /**
    * @description : method adds formate retailer name
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : retailer - retailer name
    * @return      : string - returns formated retailer name
    */
    private static String formatRetailerName(String retailer) {
        if (String.isBlank(retailer)) {return '';} 
        for (String platform : PLATFORM_LIST) {
            String suffix = ' - ' + platform;
            if (retailer.endsWith(suffix)) {
             return retailer.removeEnd(suffix).trim();
            }
        }
       return retailer;
    }
    
    /**
    * @description : method adds formate date field
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : lineItem - opp line item record and column - column name
    * @return      : string - returns date value
    */
    private static String formatDateField(OrderItem lineItem, String column) {
        Date d = (Date) lineItem.get(column);
        if (d == null) {return '';}
        Datetime dt = Datetime.newInstance(d, Time.newInstance(0, 0, 0, 0));
        return dt.format('MM/dd/yyyy');
    }
    
    /**
    * @description : method adds formate currency field
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : value - decimal value and currencyVal - currency of order
    * @return      : string - returns currency value
    */
    private static String formatCurrencyField(Decimal value, String currencyVal) {
        return value != null ? formatCurrency(value, currencyVal) : '';
    }
    
    
    /**
    * @description : method adds currencyISO code to the currency fields
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : value - decimal value and currencyIsoCode - currency of order
    * @return      : string - returns currency value
    */
    private Static String formatCurrency(Decimal value, String currencyIsoCode) {
        return  value.setScale(2).format()+' '+currencyIsoCode;
    }
    
    /**
    * @description : method get criteo logo
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : null
    * @return      : return logo
    */
    private static String getCriteoLogoHtml() {
        Document criteoLogo;
        if(!Test.isRunningTest()){
            criteoLogo =[SELECT Id FROM Document WHERE DeveloperName =:CRITEO_LOGO_DOC WITH SYSTEM_MODE];
        }
        if(Test.isRunningTest()){
            criteoLogo =[SELECT Id FROM Document WHERE DeveloperName =:CRITEO_LOGO_DOC_TEST WITH SYSTEM_MODE];
            
        }
        
        // Get Org Id
        Organization org = [SELECT Id FROM Organization WITH SYSTEM_MODE LIMIT 1];
        String baseUrl = System.URL.getOrgDomainUrl().toExternalForm();
        String logoImg = '<img style="height:40px;" ' +
        'src="' + baseUrl +
        '/servlet/servlet.ImageServer?id=' + criteoLogo.Id +
        '&oid=' + org.Id + '" ' +
        'border="0" align="left" alt="Criteo Logo">';
        
        return logoImg;
    }
    
    
    /**
    * @description : method get the input from lwc to send the email
    * @author      : Kalyani Vairagade
    * Jira Number  : SF1-22286
    * @param       : emailDetailStr - email contents from lwc , files - files attached
    * @return      : return void
    */    
    @AuraEnabled
    public static void sendEmail(String emailDetailStr, List<String> files) {
        //deserializing the input
        EmailWrapper emailDetails = (EmailWrapper) JSON.deserialize(emailDetailStr, EmailWrapper.class);
        
        //sending the single email message
        try {
            messaging.SingleEmailMessage mail = new messaging.SingleEmailMessage();
            mail.setToAddresses(emailDetails.toAddress);
            mail.setCcAddresses(emailDetails.ccAddress);
            mail.setBCcAddresses(emailDetails.bccAddress);
            mail.setSubject(emailDetails.subject);
            mail.setWhatId(emailDetails.orderId);
            mail.setHtmlBody(emailDetails.emailBody);
            mail.setTargetObjectId(UserInfo.getUserId());
            mail.setSaveAsActivity(true);
            mail.setTreatTargetObjectAsRecipient(false);
            
            if(!(files.isEmpty())){
                mail.setEntityAttachments(files);
            }
            
            Messaging.sendEmail(new List<messaging.SingleEmailMessage>{ mail });
            
            // update order as email send
            Order objOrder = new Order();
            objOrder.id = emailDetails.orderId;
            objOrder.Crt_Is_Email_Sent__c=true;
            if(objOrder != null){
                update as System objOrder;
            }
        } catch (exception e) {
            System.debug('error::'+e.getMessage());
            throw new AuraHandledException('Failed to send email: ' +e.getMessage());
        }
        
    }
    
    Class EmailWrapper {
        public List<String> toAddress;
        public List<String> ccAddress;
        public List<String> bccAddress;
        public String subject;
        public String emailBody;
        public string orderId;
    }

    /**
    * @description : method to update order on click mark as confirm by client
    * Jira Number  : SF1-25938
    * @param       : recordId - order id passed from lwc
    * @return      : nothing
    */
     @AuraEnabled
     public static void updateOrderOnClickConfirmAck(Id orderId){
           Order objOrder = new Order();
           objOrder.Id = orderId;
           objOrder.Email_Confirmation_Status__c = EMAIL_CONFIRMATION_STATUS;
           objOrder.Crt_Is_Email_Sent__c = false;
           objOrder.Crt_Marked_Email_as_Confirmed__c = UserInfo.getUserId();
           update as system objOrder;
    }
    
}