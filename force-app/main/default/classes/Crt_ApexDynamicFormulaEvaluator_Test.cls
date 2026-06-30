/*
*@File Name : Crt_ApexDynamicFormulaEvaluator_Test.cls
* @Description : Test class for Crt_ApexDynamicFormulaEvaluator.cls
* @Author : Jyotishna [LTM]
* @Reviewer: Dhananjay [LTM]
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | March 25, 2025 |  Jyotishna [LTIM]  | SF1-28152
*/
@isTest
private class Crt_ApexDynamicFormulaEvaluator_Test {
    
    @IsTest
static void testDynamicFormulaEvaluator_AllPaths() {
    
    Crt_Test_Data_Factory.ProductWrapper objPWrap= new Crt_Test_Data_Factory.ProductWrapper();
        objPWrap.productName = 'CMax - Onsite';
        objPWrap.productCode = 'BRL4';
        objPWrap.description =  'Test';
        objPWrap.productFamily = 'cMax';
        objPWrap.productType = 'Product';
        objPWrap.subtype = 'Amount';
        objPWrap.sendToBrim = 'No';
        
        Product2 objProduct = Crt_Test_Data_Factory.generateProduct(objPWrap);
    insert objProduct;
    
     Pricebook2 objPriceBook = Crt_Test_Data_Factory.generateCustomPriceBook('CMax', 'Test Cmax pricebook');
        insert objPriceBook;
        Pricebook2 pb = Crt_Test_Data_Factory.generateCustomPriceBook('PB - CMax', 'Test custom PB');
        insert pb;
    PricebookEntry objPricebookEntry = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,Test.getStandardPricebookId());
        PricebookEntry objPricebookEntryCust = Crt_Test_Data_Factory.genaratePricebookEntry(objProduct.Id,objPriceBook.Id);
    insert new List<PricebookEntry>{objPricebookEntry,objPricebookEntryCust}; 
        Account oa = Crt_Test_Data_Factory.generateDirectOperationAccount('CMax', 'Brands L', 'https://example.com');
    insert oa;

    Account le = Crt_Test_Data_Factory.generateLegalEntityAccount('LE A');
    insert le;
    
     Contract otherActive = Crt_Test_Data_Factory.generateContract(oa.Id, 'Contract-Active');
        otherActive.StartDate = Date.today().addMonths(-1);
        otherActive.EndDate = Date.today().addMonths(12); // Data w przyszłości = aktywny
        otherActive.Crt_Client_Legal_Entity__c = le.Id;
        //otherActive.Crt_Contracted_Agency__c = ale.Id;
    insert otherActive;

    // Create Order with required fields
    Order ord = new Order(
        AccountId = oa.Id,
        EffectiveDate = Date.today(),
        Status = 'Draft',
        ContractId = otherActive.Id
    );
    insert ord;

    // -------------------------------
    // 1. NULL RECORD TEST
    // -------------------------------
    Object result1 = Crt_ApexDynamicFormulaEvaluator.evaluate(
        null,
        'Order',
        'TEXT(AccountId)',
        'STRING'
    );
    System.assertEquals(null, result1, 'Should return null when record is null');

    // -------------------------------
    // 2. BLANK FORMULA TEST
    // -------------------------------
    Object result2 = Crt_ApexDynamicFormulaEvaluator.evaluate(
        ord,
        'Order',
        '',
        'STRING'
    );
    System.assertEquals(null, result2, 'Should return null for blank formula');

    // -------------------------------
    // 3. CACHE MISS (first execution)
    // -------------------------------
    String formula = 'TEXT(EffectiveDate)';

    Object result3 = Crt_ApexDynamicFormulaEvaluator.evaluate(
        ord,
        'Order',
        formula,
        'STRING'
    );

    System.assertNotEquals(null, result3, 'Formula should evaluate');

    // -------------------------------
    // 4. CACHE HIT (second execution)
    // -------------------------------
    Object result4 = Crt_ApexDynamicFormulaEvaluator.evaluate(
        ord,
        'Order',
        formula,
        'STRING'
    );

    System.assertEquals(result3, result4, 'Cached result should match');

}
}