/**
* @File Name : Crt_PicklistLabelUtilTest.cls
* @Description : Test class for CrtPicklistLabelUtil
* @Author : Kalyani Nirate
* @Last Modified By : Kalyani Nirate
* @Last Modified On : December 9, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 5, 2025 |   | Initial Version - SF1-24704
**/

@IsTest
public class Crt_PicklistLabelUtilTest {

    @IsTest
    static void testValidPicklistValue() {
        Crt_PicklistLabelUtil.PicklistRequest requestObj =new Crt_PicklistLabelUtil.PicklistRequest();
        requestObj.objectApiName = 'vlocity_cmt__ContractTerm__c';
        requestObj.fieldApiName  = 'Crt_Principal_Contract_Term_Value__c';
        requestObj.selectedApiValue = 'PY07'; // valid API value

        List<Crt_PicklistLabelUtil.PicklistRequest> requests = new List<Crt_PicklistLabelUtil.PicklistRequest>{ requestObj };

      
        Test.startTest();
        List<String> result = Crt_PicklistLabelUtil.getPicklistLabels(requests);
        Test.stopTest();

        // Assert
        System.assertEquals(1, result.size(), 'One label should be returned');
        System.assertEquals('7 days', result[0], 'Label is valid');
    }

    @IsTest
    static void testInvalidObjectApiName() {
        // Arrange
        Crt_PicklistLabelUtil.PicklistRequest requestObj = new Crt_PicklistLabelUtil.PicklistRequest();
        requestObj.objectApiName = 'vlocity_cmt__ContractTerm';
        requestObj.fieldApiName  = 'Crt_Principal_Contract_Term_Type__c';
        requestObj.selectedApiValue = 'PY07';
        
         Crt_PicklistLabelUtil.PicklistRequest requestObj1 = new Crt_PicklistLabelUtil.PicklistRequest();
        requestObj1.objectApiName = 'vlocity_cmt__ContractTerm__c';
        requestObj1.fieldApiName  = 'Crt_Principal_Contract_Term_Type';
        requestObj1.selectedApiValue = 'PY07';

        List<Crt_PicklistLabelUtil.PicklistRequest> requests = new List<Crt_PicklistLabelUtil.PicklistRequest>{ requestObj,requestObj1};

      
        Test.startTest();
        List<String> result = Crt_PicklistLabelUtil.getPicklistLabels(requests);
        Test.stopTest();

        // Assert
        System.assertEquals(2, result.size());
        System.assertEquals(null, result[1], 'Label should be null for invalid object');
    }

   
}