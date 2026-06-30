@isTest
public class Crt_Product_TriggerTest {
    
    @isTest
    static void productInsertTest() {
	
        Product2 product = new Product2(Name = 'cGrid-X',ProductCode='100',Family='cGrid', Description='Organic data',vlocity_cmt__Type__c ='Service' , vlocity_cmt__SubType__c='Amount',Crt_SendtoBRIM__c='No' );
        Insert product;
        
        List<Product2> productList = [Select id from Product2 ];
        System.assertEquals(true,productList.size() > 0,'Product is created');    

} 
}