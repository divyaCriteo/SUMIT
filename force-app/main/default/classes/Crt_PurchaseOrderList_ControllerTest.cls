/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : Crt_PurchaseOrderList_ControllerTest
 * Author          : Kalyani (LTIM)
 * Created Date    : May 11, 2026
 * Last Modified By: Kalyani (LTIM)
 * Last Modified On: May 11, 2026
 * Description     : This class is test class for Crt_PurchaseOrderList_Controller
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  May 11, 2026  │ Kalyani (LTIM)   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

@IsTest
public class Crt_PurchaseOrderList_ControllerTest {

    @TestSetup
    static void setupTestData() {

        Account objDirectOA = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax','Brands L','www.gg.com');
        Account objRetailerId = Crt_Test_Data_Factory.generateDirectOperationAccount('CYield','Retailers L','www.thh.com');
        Account legalEntity = Crt_Test_Data_Factory.generateLegalEntityAccount('Test Legal entity 23786');
        
        insert new List<Account>{objDirectOA,objRetailerId,legalEntity};
      
        List<Crt_Purchase_Order__c> poList = new List<Crt_Purchase_Order__c>();

        for (Integer i = 0; i < 3; i++) {

            poList.add(
                new Crt_Purchase_Order__c(
				Crt_PONumber__c = 'PO-00' + i,
                Crt_AccountId__c =objDirectOA.Id,
                Crt_ClientLegalEntity__c = legalEntity.Id,
                Crt_POLevel__c = 'Level 1',
				Crt_POScope__c = 'Global',
				Crt_StartDate__c = Date.today(),
                Crt_EndDate__c = Date.today().addDays(30)
                )
            );
        }

        insert poList;
    }

    
    @IsTest
    static void testGetPurchaseOrderDetails() {

        // Get Client LE
        Account clientLE = [SELECT Id FROM Account WHERE Name = 'Test Legal entity 23786' LIMIT 1];

        Test.startTest();
			List<Crt_Purchase_Order__c> result = Crt_PurchaseOrderList_Controller.getPurchaseOrderDetails(clientLE.Id);
        Test.stopTest();

        System.assertEquals(3,result.size());
    }

    
    @IsTest
    static void testDeletePurchaseOrder() {

        Crt_Purchase_Order__c po = [SELECT Id FROM Crt_Purchase_Order__c LIMIT 1 ];

        Test.startTest();
        	Crt_PurchaseOrderList_Controller.deletePurchaseOrder(po.Id);
        Test.stopTest();

        Integer countPO = [SELECT COUNT() FROM Crt_Purchase_Order__c WHERE Id = :po.Id];

        System.assertEquals(0, countPO);
    }
    
     // catch block
    @IsTest
    static void testDeletePurchaseOrder_CatchBlock() {
       Crt_Purchase_Order__c po = [
            SELECT Id
            FROM Crt_Purchase_Order__c
            LIMIT 1
        ];
    
        delete po;
       Test.startTest();

        try {
             Crt_PurchaseOrderList_Controller.deletePurchaseOrder(po.Id);
             System.assert(false,'Exception Expected');
        } catch (AuraHandledException e) {
              System.assert(e.getMessage().contains('Script-thrown exception'));
        }

        Test.stopTest();
    }


}