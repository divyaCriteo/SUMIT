/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_NewScrModalController
 * Author          : M.Ranjith Kumar
 * Created Date    : Mar 17, 2026
 * Description     : Controller class used by the SCR modal LWC(CrtNewSubscriptionContact) to manage billing contact operations.(SF1-26758)
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Mar 17, 2026  │ Ranjith Kumar M   │ Initial version
 *  Apr 01, 2026  │ Ranjith Kumar M   │ addded createContactFromModal method (SF1-27136)
 *  Apr 17, 2026  │ Ranjith Kumar M   │ in getImpactedSubscriptions method added contact as extract param,
                                        removed whovalue and added 'Client & Agency' in where conditions(SF1-29227)
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */
public without sharing class Crt_NewScrModalController {
    
    public class HeaderDto {
        @AuraEnabled public String subscriptionName;
        @AuraEnabled public String whoReceivesBill;
        @AuraEnabled public String subscriptionStatus;
        @AuraEnabled public String directOAName;
        @AuraEnabled public String indirectOAName;
        @AuraEnabled public String clientLEName;
        @AuraEnabled public String agencyLEName;
    }
    
     /**
    * @description : get the Subscription informtaion based on subscriptionId (LWC: CrtNewSubscriptionContact)
    * @param : subscriptionId (api : recordId)
    * @return : HeaderDto
    */
    @AuraEnabled(cacheable=true)
    public static HeaderDto getHeader(Id subscriptionId) {
        HeaderDto dto = new HeaderDto();
        if (subscriptionId == null) return dto;
        
        vlocity_cmt__Subscription__c s = [
            SELECT
            Id,
            Name,
            Crt_Send_Bill_Option__c,
            vlocity_cmt__Status__c,
            Crt_Service_Account__r.Name,
            Crt_Contract_Version__r.CRT_QuoteId__r.Account.Name,
            vlocity_cmt__BillingAccountId__r.Name,
            Crt_Contracted_Agency__r.Name,
            
            Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__r.Name
            FROM vlocity_cmt__Subscription__c
            WHERE Id = :subscriptionId
            LIMIT 1
        ];
        
        dto.subscriptionName = s.Name;
        dto.whoReceivesBill = String.valueOf(s.Crt_Send_Bill_Option__c);
        dto.subscriptionStatus = String.valueOf(s.vlocity_cmt__Status__c);
        dto.directOAName = (s.Crt_Contract_Version__r != null && s.Crt_Contract_Version__r.CRT_QuoteId__r != null &&
                            s.Crt_Contract_Version__r.CRT_QuoteId__r.Account != null)
                            ? s.Crt_Contract_Version__r.CRT_QuoteId__r.Account.Name
                            : '—';
        dto.clientLEName  = (s.vlocity_cmt__BillingAccountId__r != null) ? s.vlocity_cmt__BillingAccountId__r.Name : '—';
        dto.agencyLEName  = (s.Crt_Contracted_Agency__r != null) ? s.Crt_Contracted_Agency__r.Name : '—';
        dto.indirectOAName = (s.Crt_Contract_Version__r != null && s.Crt_Contract_Version__r.CRT_QuoteId__r != null
                            && s.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__r != null)
                            ? s.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__r.Name
                            : '—';
        
        return dto;
    }
    

    public class CreateContactResultDto {
        @AuraEnabled public Id contactId;
        @AuraEnabled public String fullName;
        @AuraEnabled public String email;
        @AuraEnabled public String status;
        @AuraEnabled public String type;
    }
    
    /**
    * @description : Creates a new Contact record from modal input and returns basic contact details(LWC: CrtNewSubscriptionContact)
    * @param : firstName,lastName,email,contactType
    * @return : CreateContactResultDto
    */
    @AuraEnabled
    public static CreateContactResultDto createContactFromModal(String firstName, String lastName, String email,String contactType) {
        if (String.isBlank(lastName)) {
            throw new AuraHandledException('Last Name is required.');
        }

        Contact c = new Contact();
        c.FirstName = firstName;
        c.LastName = lastName;
        c.Email = email;
        c.CRT_Contact_Type__c = contactType;
        c.Salutation = 'Mx.';
        c.Title = 'Admin Email';
        c.CRT_Seniority_Level__c = 'Admin Email';
        c.vlocity_cmt__Status__c = 'Active';
        insert c;
        
        c = [
            SELECT Id, Name, Email, vlocity_cmt__Status__c, CRT_Contact_Type__c
            FROM Contact
            WHERE Id = :c.Id
            LIMIT 1
        ];
        
        CreateContactResultDto dto = new CreateContactResultDto();
        dto.contactId = c.Id;
        dto.fullName = c.Name;
        dto.email = c.Email;
        dto.status = String.valueOf(c.vlocity_cmt__Status__c);
        dto.type = String.valueOf(c.CRT_Contact_Type__c);
        return dto;
    }
    
    public class ImpactedSubDTO {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String status;
        @AuraEnabled public String sendBillOption;
        @AuraEnabled public String whoReceivesBill;
        @AuraEnabled public String clientLEName;
        @AuraEnabled public String agencyLEName;
        @AuraEnabled public String shortId;
    }
    
    /**
    * @description : Retrieves impacted subscriptions based on selected billing contact role 
    *                and applies filtering logic based on subscription status and end date.
    *                i.added contact as extract param,removed whovalue and added 'Client & Agency' in where conditions(SF1-29227)
    * @param : subscriptionId,selectedBillContactRole,limitSize,offsetVal
    * @return : List<ImpactedSubDTO>
    */
    @AuraEnabled(cacheable=true)
    public static List<ImpactedSubDTO> getImpactedSubscriptions(Id subscriptionId, String selectedBillContactRole,Id contactId) {
        
        if (subscriptionId == null || String.isBlank(selectedBillContactRole))
            return new List<ImpactedSubDTO>();
        
        if (selectedBillContactRole == 'Subscription')
            return new List<ImpactedSubDTO>();
        
        Map<String, String> roleMap = new Map<String, String>{
            'DirectOA' => 'Direct OA',
            'IndirectOA' => 'Indirect OA',
            'ClientLE' => 'Client LE',
            'AgencyLE' => 'Agency LE'
        };

        String roleLabel = roleMap.get(selectedBillContactRole);

        Set<Id> excludedSubIds = new Set<Id>();
        
        if (contactId != null && roleLabel != null) {
            List<Crt_Subscription_Contact_Relationship__c> scrList = [
                SELECT Crt_Subscription__c, Crt_Source__c
                FROM Crt_Subscription_Contact_Relationship__c
                WHERE Crt_Contact__c = :contactId
            ];

            for (Crt_Subscription_Contact_Relationship__c scr : scrList) {
                if (String.isBlank(scr.Crt_Source__c)) {
                    continue;
                }

                Set<String> sources = new Set<String>();
                for (String s : scr.Crt_Source__c.split(';')) {
                    sources.add(s.trim());
                }
                if (sources.contains(roleLabel)) {
                    excludedSubIds.add(scr.Crt_Subscription__c);
                }
            }

        }

        
        vlocity_cmt__Subscription__c s = [
            SELECT Id,
            Crt_Send_Bill_Option__c,
            Crt_Service_Account__c,
            Crt_Contract_Version__r.CRT_QuoteId__r.AccountId,
            vlocity_cmt__BillingAccountId__c,
            Crt_Contracted_Agency__c,
            Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c
            FROM vlocity_cmt__Subscription__c
            WHERE Id = :subscriptionId
            LIMIT 1
        ];
        
        String whoValue = s.Crt_Send_Bill_Option__c;
        
        Id directOAId   = (s.Crt_Contract_Version__r != null && s.Crt_Contract_Version__r.CRT_QuoteId__r != null)
            ? s.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId
            : null;
        Id clientLEId   = s.vlocity_cmt__BillingAccountId__c;
        Id agencyLEId   = s.Crt_Contracted_Agency__c;
        Id indirectOAId = (s.Crt_Contract_Version__r != null && s.Crt_Contract_Version__r.CRT_QuoteId__r != null)
            ? s.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c
            : null;
        
        Date sixMonthsAgo = Date.today().addMonths(-6);
        
        List<vlocity_cmt__Subscription__c> subs;
        
        if (selectedBillContactRole == 'DirectOA' && directOAId != null) {
            
            subs = [
                SELECT Id, Name, vlocity_cmt__Status__c, Crt_Send_Bill_Option__c,
                vlocity_cmt__BillingAccountId__r.Name,
                Crt_Contracted_Agency__r.Name,
                vlocity_cmt__EndDate__c
                FROM vlocity_cmt__Subscription__c
                WHERE Crt_Contract_Version__r.CRT_QuoteId__r.AccountId = :directOAId
                AND Crt_Send_Bill_Option__c IN ('Client only','Client & Agency')
                ORDER BY Name
            ];
            
        } else if (selectedBillContactRole == 'ClientLE' && clientLEId != null) {
            
            subs = [
                SELECT Id, Name, vlocity_cmt__Status__c, Crt_Send_Bill_Option__c,
                vlocity_cmt__BillingAccountId__r.Name,
                Crt_Contracted_Agency__r.Name,
                vlocity_cmt__EndDate__c
                FROM vlocity_cmt__Subscription__c
                WHERE vlocity_cmt__BillingAccountId__c = :clientLEId
                AND Crt_Send_Bill_Option__c IN ('Client only','Client & Agency')
                ORDER BY Name
            ];
            
        } else if (selectedBillContactRole == 'AgencyLE' && agencyLEId != null) {
            
            subs = [
                SELECT Id, Name, vlocity_cmt__Status__c, Crt_Send_Bill_Option__c,
                vlocity_cmt__BillingAccountId__r.Name,
                Crt_Contracted_Agency__r.Name,
                vlocity_cmt__EndDate__c
                FROM vlocity_cmt__Subscription__c
                WHERE Crt_Contracted_Agency__c = :agencyLEId
                AND Crt_Send_Bill_Option__c IN ('Agency Only','Client & Agency')
                ORDER BY Name 
            ];
            
        } else if (selectedBillContactRole == 'IndirectOA' && indirectOAId != null) {
            
            subs = [
                SELECT Id, Name, vlocity_cmt__Status__c, Crt_Send_Bill_Option__c,
                vlocity_cmt__BillingAccountId__r.Name,
                Crt_Contracted_Agency__r.Name,
                vlocity_cmt__EndDate__c
                FROM vlocity_cmt__Subscription__c
                WHERE Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c = :indirectOAId
                AND Crt_Send_Bill_Option__c IN ('Agency Only','Client & Agency')
                ORDER BY Name 
            ];
            
        } else {
            return new List<ImpactedSubDTO>();
        }
        
        List<vlocity_cmt__Subscription__c> filtered = new List<vlocity_cmt__Subscription__c>();
        
        for (vlocity_cmt__Subscription__c x : subs) {
            
            if (excludedSubIds.contains(x.Id)) {
                continue;
            }
            
            String st = String.valueOf(x.vlocity_cmt__Status__c);
            
            if (st == 'Cancelled' || st == 'Terminated') {
                
                if (x.vlocity_cmt__EndDate__c == null) {
                    continue;
                }
                
                Date endDate = x.vlocity_cmt__EndDate__c.date();
                
                if (endDate < sixMonthsAgo) {
                    continue;
                }
            }
            
            filtered.add(x);
        }
        
        Map<Id, vlocity_cmt__Subscription__c> uniq = new Map<Id, vlocity_cmt__Subscription__c>();
        for (vlocity_cmt__Subscription__c x : filtered)
            uniq.put(x.Id, x);
        
        List<ImpactedSubDTO> outList = new List<ImpactedSubDTO>();
        
        for (vlocity_cmt__Subscription__c x : uniq.values()) {
            ImpactedSubDTO dto = new ImpactedSubDTO();
            dto.id = x.Id;
            dto.shortId = String.valueOf(x.Id).right(8);
            dto.name = x.Name;
            dto.status = String.valueOf(x.vlocity_cmt__Status__c);
            dto.whoReceivesBill = String.valueOf(x.Crt_Send_Bill_Option__c);
            dto.clientLEName = (x.vlocity_cmt__BillingAccountId__r != null) ? x.vlocity_cmt__BillingAccountId__r.Name : '—';
            dto.agencyLEName = (x.Crt_Contracted_Agency__r != null) ? x.Crt_Contracted_Agency__r.Name : '—';
            outList.add(dto);
        }
        
        return outList;
    }
    
    public class SaveResultDto {
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
        @AuraEnabled public Id scrId;
        @AuraEnabled public Id acrId;
    }
    
    /**
    * @description : Saves the billing contact based on selected role.
    *                - Creates/updates Subscription Contact Relationship (SCR) for Subscription role
    *                - Creates/updates Account Contact Relationship (ACR) for other roles
    *                - Assigns contact to appropriate account if not already assigned
    * @param : subscriptionId,contactId,selectedBillContactRole
    * @return : SaveResultDto
    */
    
    @AuraEnabled
    public static SaveResultDto saveFromModal(Id subscriptionId, Id contactId, String selectedBillContactRole) {
        SaveResultDto res = new SaveResultDto();
        res.success = false;
        System.debug(LoggingLevel.ERROR, '[saveFromModal] subscriptionId=' + subscriptionId
                     + ' contactId=' + contactId
                     + ' role=' + selectedBillContactRole);
        
        try {
            if (subscriptionId == null || contactId == null || String.isBlank(selectedBillContactRole)) {
                res.message = 'Missing required data (subscription/contact/role).';
                return res;
            }
            
            if (selectedBillContactRole == 'Subscription') {
                Crt_Subscription_Contact_Relationship__c existingScr;
                
                List<Crt_Subscription_Contact_Relationship__c> scrList = [
                    SELECT Id, Crt_Source__c
                    FROM Crt_Subscription_Contact_Relationship__c
                    WHERE Crt_Subscription__c = :subscriptionId
                    AND Crt_Contact__c = :contactId
                    LIMIT 1
                ];
                
                if (!scrList.isEmpty()) {
                    existingScr = scrList[0];
                    existingScr.Crt_Source__c = mergeMultiPicklist(existingScr.Crt_Source__c, 'Subscription');
                    update existingScr;
                    res.scrId = existingScr.Id;
                } else {
                    Crt_Subscription_Contact_Relationship__c scr = new Crt_Subscription_Contact_Relationship__c();
                    scr.Crt_Subscription__c = subscriptionId;
                    scr.Crt_Contact__c = contactId;
                    scr.Crt_Source__c = 'Subscription';
                    insert scr;
                    res.scrId = scr.Id;
                }
                
                res.success = true;
                res.message = 'SCR saved successfully.';
                return res;
            }
            
            vlocity_cmt__Subscription__c s = [
                SELECT Id,
                Crt_Service_Account__c,
                vlocity_cmt__BillingAccountId__c,
                Crt_Contracted_Agency__c,
                Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c,
                Crt_Contract_Version__r.CRT_QuoteId__r.Opportunity.AccountId,
                Crt_Contract_Version__r.CRT_QuoteId__r.AccountId
                FROM vlocity_cmt__Subscription__c
                WHERE Id = :subscriptionId
                LIMIT 1
            ];
            
            Id targetAccountId;
            
            if (selectedBillContactRole == 'DirectOA') {
                targetAccountId =(s.Crt_Contract_Version__r != null &&
                                s.Crt_Contract_Version__r.CRT_QuoteId__r != null)
                                ? s.Crt_Contract_Version__r.CRT_QuoteId__r.AccountId
                                : null;
                
            } else if (selectedBillContactRole == 'ClientLE') {
                targetAccountId = s.vlocity_cmt__BillingAccountId__c;
                
            } else if (selectedBillContactRole == 'AgencyLE') {
                targetAccountId = s.Crt_Contracted_Agency__c;
                
            } else if (selectedBillContactRole == 'IndirectOA') {
                targetAccountId =
                    (s.Crt_Contract_Version__r != null &&
                     s.Crt_Contract_Version__r.CRT_QuoteId__r != null)
                    ? s.Crt_Contract_Version__r.CRT_QuoteId__r.Crt_Contracted_Agency__c
                    : null;
            }
            
            if (targetAccountId == null) {
                res.message = 'Selected role has no related Account/LE/OA on Subscription.';
                return res;
            }
            
            Contact c = [
                SELECT Id, AccountId
                FROM Contact
                WHERE Id = :contactId
                LIMIT 1
            ];
            
            if (c.AccountId == null) {
                c.AccountId = targetAccountId;
                update c;
            }
            
            
            List<AccountContactRelation> acrList = [
                SELECT Id, Roles, EndDate
                FROM AccountContactRelation
                WHERE AccountId = :targetAccountId
                AND ContactId = :contactId
                LIMIT 1
            ];
            
            if (!acrList.isEmpty()) {
                AccountContactRelation acr = acrList[0];
                acr.Roles = mergeMultiPicklist(acr.Roles, 'Bill Contact');
                acr.EndDate = null;
                update acr;
                res.acrId = acr.Id;
            } else {
                AccountContactRelation acr = new AccountContactRelation();
                acr.AccountId = targetAccountId;
                acr.ContactId = contactId;
                acr.Roles = 'Bill Contact';
                acr.EndDate = null;
                acr.StartDate = Date.today();
                insert acr;
                res.acrId = acr.Id;
            }
            
            List<Crt_Subscription_Contact_Relationship__c> scrList = [
                SELECT Id, Crt_Source__c
                FROM Crt_Subscription_Contact_Relationship__c
                WHERE Crt_Subscription__c = :subscriptionId
                AND Crt_Contact__c = :contactId
                LIMIT 1
            ];

            String roleLabel;

            if (selectedBillContactRole == 'DirectOA') {
                roleLabel = 'Direct OA';
            } else if (selectedBillContactRole == 'IndirectOA') {
                roleLabel = 'Indirect OA';
            } else if (selectedBillContactRole == 'ClientLE') {
                roleLabel = 'Client LE';
            } else if (selectedBillContactRole == 'AgencyLE') {
                roleLabel = 'Agency LE';
            }

            if (!scrList.isEmpty()) {
                Crt_Subscription_Contact_Relationship__c scrRec = scrList[0];

                if (!String.isBlank(roleLabel)) {
                    scrRec.Crt_Source__c = mergeMultiPicklist(scrRec.Crt_Source__c, roleLabel);
                }
                update scrRec;
                res.scrId = scrRec.Id;

            } else {
                Crt_Subscription_Contact_Relationship__c scr = new Crt_Subscription_Contact_Relationship__c();
                scr.Crt_Subscription__c = subscriptionId;
                scr.Crt_Contact__c = contactId;

                String src;

                if (!String.isBlank(roleLabel)) {
                    src = roleLabel; 
                } else {
                    src = 'Subscription';
                }


                scr.Crt_Source__c = src;
                insert scr;

                res.scrId = scr.Id;
            }


            res.success = true;
            res.message = 'ACR saved successfully.';
            return res;
            
        } catch (Exception e) {
            res.success = false;
            res.message = e.getMessage();
            return res;
        }
    }
    
    private static String mergeMultiPicklist(String existingValue, String addValue) {
        Set<String> items = new Set<String>();
        
        if (!String.isBlank(existingValue)) {
            for (String x : existingValue.split(';')) {
                if (!String.isBlank(x)) items.add(x.trim());
            }
        }
        if (!String.isBlank(addValue)) items.add(addValue.trim());
        
        List<String> out = new List<String>();
        out.addAll(items);
        out.sort();
        return String.join(out, ';');
    }
    
}