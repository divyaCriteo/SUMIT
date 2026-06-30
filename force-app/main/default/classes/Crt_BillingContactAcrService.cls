/**
* @File Name : Crt_BillingContactAcrService.cls
* @Description : helper class for Crt_MoveBillingContactController to create/delete scr based on move button click
* @Author : Kalyani Vairagade (LTIM) 
* @Last Modified By : Kalyani Vairagade (LTIM) 
* @Last Modified On : March 30, 2026
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
**/

public without sharing class Crt_BillingContactAcrService {
    private static final String BILL_CONTACT_ROLE = 'Bill Contact';

     /**
    * @description : method to created ACR 
    * @param       : AccountId - account related to target and ContactId -Contact for which acr to create
    * @return      : nothing
    */
    public static void addBillContactRoleToAcr(Id accountId, Id contactId) {
        List<AccountContactRelation> existing = [
            SELECT Id, Roles 
            FROM AccountContactRelation
            WHERE AccountId = :accountId
            AND ContactId = :contactId
            LIMIT 1
        ];

        if (!existing.isEmpty()) {
            AccountContactRelation acr = existing[0];

            Set<String> roles = new Set<String>();
            if (!String.isBlank(acr.Roles)) {
                for (String roleValue : acr.Roles.split(';')) {
                    if (String.isNotBlank(roleValue)) {
                        roles.add(roleValue.trim());
                    }
                }
            }

            roles.add(BILL_CONTACT_ROLE);
            acr.Roles = String.join(new List<String>(roles), ';');
            acr.EndDate = null;
            update acr;
        } else {
            AccountContactRelation acr = new AccountContactRelation();
            acr.AccountId = accountId;
            acr.ContactId = contactId;
            acr.Roles = BILL_CONTACT_ROLE;
            acr.StartDate = Date.today();
            acr.EndDate = null;
            insert acr;
        }
    }

     /**
    * @description : method to remove ACR 
    * @param       : AccountId - account related to source and ContactId -Contact for which acr to create
    * @return      : nothing
    */
    public static void removeBillContactRoleFromAcr(Id accountId, Id contactId) {
        List<AccountContactRelation> acrList = [
            SELECT Id, Roles, EndDate, IsDirect
            FROM AccountContactRelation
            WHERE AccountId = :accountId
            AND ContactId = :contactId
            LIMIT 1
        ];
        if (acrList.isEmpty()) {
            return;
        }

        AccountContactRelation acr = acrList[0];

        Set<String> roles = new Set<String>();
        if (!String.isBlank(acr.Roles)) {
            for (String roleValue : acr.Roles.split(';')) {
                if (String.isNotBlank(roleValue)) {
                    roles.add(roleValue.trim());
                }
            }
        }

       
       try {
        // Check if there is only one role and it's BILL_CONTACT_ROLE
        if (roles.size() == 1 && roles.contains(BILL_CONTACT_ROLE)) {
            acr.EndDate = Date.today();
            update acr;
        }
        else
        {
            roles.remove(BILL_CONTACT_ROLE);
            if (roles.isEmpty()) {
                    acr.EndDate = Date.today();
                    acr.Roles = String.join(new List<String>(roles), ';');
                    update acr;
            }else{
                acr.Roles = String.join(new List<String>(roles), ';');
                update acr;
            }
        }
        } catch (AuraHandledException e) {
            throw new AuraHandledException(e.getMessage());
        }
       
       


      /*  Database.DeleteResult dr = Database.delete(acr, false);
        if (dr.isSuccess()) {
            return;
        }
        if (!dr.isSuccess()) {
           // throw new AuraHandledException(dr.getErrors()[0].getMessage());
            acr.EndDate = Date.today();
            Database.SaveResult sr = Database.update(acr, false);
            if (!sr.isSuccess()) {
                throw new AuraHandledException(sr.getErrors()[0].getMessage());
            }
        }*/
    }
}