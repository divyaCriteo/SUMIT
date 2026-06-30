@isTest
public class Crt_Trigger_ServiceTest {

    private static List<Trigger_Handler_Setting__mdt> HANDLER_LIST = new List<Trigger_Handler_Setting__mdt>();

    static{
        

        Trigger_Handler_Setting__mdt setting1 = new Trigger_Handler_Setting__mdt();
        setting1.Crt_Handler_Class_Name__c = 'Crt_Trigger_ServiceTest.TriggerHandlerTest';
        setting1.Crt_Execution_Order__c = 1;
        setting1.Crt_Object_API_Name__c = 'Product2';
        setting1.Crt_Active__c = true;


        Trigger_Handler_Setting__mdt setting2 = new Trigger_Handler_Setting__mdt();
        setting2.Crt_Handler_Class_Name__c = 'Crt_Trigger_ServiceTest.TriggerHandlerTest';
        setting2.Crt_Execution_Order__c = 2;
        setting2.Crt_Object_API_Name__c = 'Product2';
        setting2.Crt_Active__c = true;

        List<Trigger_Handler_Setting__mdt> product2HandlerList = new List<Trigger_Handler_Setting__mdt>();
        HANDLER_LIST.add(setting1);
        HANDLER_LIST.add(setting2);

    }


    @isTest
    static void testBeforeInsert(){
        Product2 product = generateProduct();
        Crt_TriggerContext triggerContext = new Crt_TriggerContext(null, null, new List<Product2>{product}, null, true, false, true, false, false, false);
        Crt_Trigger_Service.TRIGGER_HANDLER_SETTINGS.put('Product2',HANDLER_LIST);
        Crt_Trigger_Service.executeActions(triggerContext);

        Assert.isTrue(String.isNotBlank(product.Name) , 'Name should have been modified by the handler');
        List<String> valuesAddedByHandlers = product.Name.split(';');
        Assert.areEqual(2, valuesAddedByHandlers.size(), 'There are 2 handlers so 2 values should have been concatenate');
        
        // Only after insert should have been executed
        Assert.areEqual('beforeInsert',valuesAddedByHandlers[0]);
        Assert.areEqual('beforeInsert',valuesAddedByHandlers[1]);
    }

    @isTest
    static void testAfterInsert(){
        Product2 product = generateProduct();
        Crt_TriggerContext triggerContext = new Crt_TriggerContext(null, null, new List<Product2>{product}, null, false, true, true, false, false, false);
        Crt_Trigger_Service.TRIGGER_HANDLER_SETTINGS.put('Product2',HANDLER_LIST);
        Crt_Trigger_Service.executeActions(triggerContext);

        Assert.isTrue(String.isNotBlank(product.Name) , 'Name should have been modified by the handler');
        List<String> valuesAddedByHandlers = product.Name.split(';');
        Assert.areEqual(4, valuesAddedByHandlers.size(), 'There are 2 handlers so 2 values should have been concatenate + 2 for finish');
        
        // Only after insert should have been executed
        Assert.areEqual('afterInsert',valuesAddedByHandlers[0]);
        Assert.areEqual('afterInsert',valuesAddedByHandlers[1]);
        Assert.areEqual('finish',valuesAddedByHandlers[2]);
        Assert.areEqual('finish',valuesAddedByHandlers[3]);
    }


    @isTest
    static void testBeforeUpdate(){
        Product2 product = generateProductForUpdate();
        Map<id,sobject> oldMapValue = generateProductOldMap();
        Crt_TriggerContext triggerContext = new Crt_TriggerContext(null, oldMapValue, new List<Product2>{product}, null, true, false, false, true, false, false);
        Crt_Trigger_Service.TRIGGER_HANDLER_SETTINGS.put('Product2',HANDLER_LIST);
        Crt_Trigger_Service.executeActions(triggerContext);

        Assert.isTrue(String.isNotBlank(product.Name) , 'Name should have been modified by the handler');
        List<String> valuesAddedByHandlers = product.Name.split(';');
        Assert.areEqual(2, valuesAddedByHandlers.size(), 'There are 2 handlers so 2 values should have been concatenate');
        
        // Only after insert should have been executed
        Assert.areEqual('beforeUpdate',valuesAddedByHandlers[0]);
        Assert.areEqual('beforeUpdate',valuesAddedByHandlers[1]);
    }


    @isTest
    static void testAfterUpdate(){
        Product2 product = generateProduct();
        
        Crt_TriggerContext triggerContext = new Crt_TriggerContext(null, null, new List<Product2>{product}, null, false, true, false, true, false, false);
        Crt_Trigger_Service.TRIGGER_HANDLER_SETTINGS.put('Product2',HANDLER_LIST);
        Crt_Trigger_Service.executeActions(triggerContext);

        Assert.isTrue(String.isNotBlank(product.Name) , 'Name should have been modified by the handler');
        List<String> valuesAddedByHandlers = product.Name.split(';');
        Assert.areEqual(4, valuesAddedByHandlers.size(), 'There are 2 handlers so 2 values should have been concatenate + 2 for finish');
        
        // Only after insert should have been executed
        Assert.areEqual('afterUpdate',valuesAddedByHandlers[0]);
        Assert.areEqual('afterUpdate',valuesAddedByHandlers[1]);
        Assert.areEqual('finish',valuesAddedByHandlers[2]);
        Assert.areEqual('finish',valuesAddedByHandlers[3]);
    }



    @isTest
    static void testBeforeDelete(){
        Product2 product = generateProduct();
        Crt_TriggerContext triggerContext = new Crt_TriggerContext(new List<Product2>{product}, null, null, null, true, false, false, false, true, false);
        Crt_Trigger_Service.TRIGGER_HANDLER_SETTINGS.put('Product2',HANDLER_LIST);
        Crt_Trigger_Service.executeActions(triggerContext);

        Assert.isTrue(String.isNotBlank(product.Name) , 'Name should have been modified by the handler');
        List<String> valuesAddedByHandlers = product.Name.split(';');
        Assert.areEqual(2, valuesAddedByHandlers.size(), 'There are 2 handlers so 2 values should have been concatenate');
        
        // Only after insert should have been executed
        Assert.areEqual('beforeDelete',valuesAddedByHandlers[0]);
        Assert.areEqual('beforeDelete',valuesAddedByHandlers[1]);
    }
    
    @isTest
    static void testAfterDelete(){
        Product2 product = generateProduct();
        Crt_TriggerContext triggerContext = new Crt_TriggerContext(new List<Product2>{product}, null, null, null, false, true, false, false, true, false);
        Crt_Trigger_Service.TRIGGER_HANDLER_SETTINGS.put('Product2',HANDLER_LIST);
        Crt_Trigger_Service.executeActions(triggerContext);

        Assert.isTrue(String.isNotBlank(product.Name) , 'Name should have been modified by the handler');
        List<String> valuesAddedByHandlers = product.Name.split(';');
        Assert.areEqual(4, valuesAddedByHandlers.size(), 'There are 2 handlers so 2 values should have been concatenate + 2 for finish');
        
        // Only after insert should have been executed
        Assert.areEqual('afterDelete',valuesAddedByHandlers[0]);
        Assert.areEqual('afterDelete',valuesAddedByHandlers[1]);
        Assert.areEqual('finish',valuesAddedByHandlers[2]);
        Assert.areEqual('finish',valuesAddedByHandlers[3]);
    }



    @isTest
    static void testAfterUnDelete(){
        Product2 product = generateProduct();
        Crt_TriggerContext triggerContext = new Crt_TriggerContext(null, null, new List<Product2>{product}, null, false, true, false, false, false, true);
        Crt_Trigger_Service.TRIGGER_HANDLER_SETTINGS.put('Product2',HANDLER_LIST);
        Crt_Trigger_Service.executeActions(triggerContext);

        Assert.isTrue(String.isNotBlank(product.Name) , 'Name should have been modified by the handler');
        List<String> valuesAddedByHandlers = product.Name.split(';');
        Assert.areEqual(4, valuesAddedByHandlers.size(), 'There are 2 handlers so 2 values should have been concatenate + 2 for finish');
        
        // Only after insert should have been executed
        Assert.areEqual('afterUndelete',valuesAddedByHandlers[0]);
        Assert.areEqual('afterUndelete',valuesAddedByHandlers[1]);
        Assert.areEqual('finish',valuesAddedByHandlers[2]);
        Assert.areEqual('finish',valuesAddedByHandlers[3]);
    }
    
    @isTest
    static void testWrongHandler(){
        Product2 product = generateProduct();
        product.Name = 'test';
        Crt_TriggerContext triggerContext = new Crt_TriggerContext(null, null, new List<Product2>{product}, null, false, true, false, false, false, true);
        // This handler doesn't extend the handler superclass, hence, it should not do anything
        Crt_Trigger_Service.TRIGGER_HANDLER_SETTINGS.put('Product2',new List<Trigger_Handler_Setting__mdt>{
            new Trigger_Handler_Setting__mdt(
                Crt_Handler_Class_Name__c = 'Crt_Trigger_ServiceTest.Crt_Trigger_ServiceTest',
                Crt_Execution_Order__c = 1,
                Crt_Object_API_Name__c = 'Product2',
                Crt_Active__c = true
            )
        });


        Crt_Trigger_Service.executeActions(triggerContext);
        Assert.areEqual('test', product.Name);
    }

    @isTest
    static void testByPass(){
        // Create a User
        User sysadmin = Crt_Test_Factory_User.generateSysAdminUser('this-is-a-@sysadmincriteo.user');
        // Set Bypass
        sysadmin.Crt_Bypass_Automations__c = true;
        insert sysadmin;
        
        System.runAs(sysadmin) {
            String productName = 'PRODUCT NAME THAT SHOULDNT MOVE DUE TO BYPASS';
            Product2 product = generateProductForUpdate();
             Map<id,sobject> oldMapValue = generateProductOldMap();
            product.Name = productName;
            Crt_TriggerContext triggerContext = new Crt_TriggerContext(null, oldMapValue, new List<Product2>{product}, null, true, false, false, true, false, false);
            Crt_Trigger_Service.bypassTrigger = true;
            Crt_Trigger_Service.TRIGGER_HANDLER_SETTINGS.put('Product2',HANDLER_LIST);
            Crt_Trigger_Service.executeActions(triggerContext);

            Assert.areEqual(productName, product.Name, 'Since the bypass have been set to true, the product name should not have been updated by handlers');
            
        }
        
    }

    private static Product2 generateProduct() {
        return new Product2(
            name = '',
            description = 'Description',
            Crt_SF1_GUID__c =''
        );
        
    }

    private static Product2 generateProductForUpdate() {
        return new Product2(
            Id = '01tAP00000B65ZlYAJ',
            name = '',
            description = 'Description',
            Crt_SF1_GUID__c =''
        );
        
    }
	
    private static Map<id,sobject> generateProductOldMap() {
        Product2 pro =  new Product2(
            Id = '01tAP00000B65ZlYAJ',
            name = '',
            description = 'Description',
            Crt_SF1_GUID__c =''
        );
        
        //insert pro;
        Map<id,sobject> oldMap = new Map<id,sobject>();
        //list<sobject> productsobject = new list<sobject>();
        //productsobject.add('')
        oldMap.put(pro.id,pro);
        return oldMap;
    }



    public class TriggerHandlerTest extends Crt_Trigger_Handler{
        
        public override void beforeInsert(Crt_TriggerContext context) {
            for (SObject obj : context.newList) {
                Product2 product = (Product2) obj;
                product.name = product.name + 'beforeInsert;';
            }
        }
        
        public override void afterInsert(Crt_TriggerContext context) {
            for (SObject obj : context.newList) {
                Product2 product = (Product2) obj;
                product.name = product.name + 'afterInsert;';
            }            
        }
        
        public override void beforeUpdate(Crt_TriggerContext context) {

            for (SObject obj : context.newList) {
                Product2 product = (Product2) obj;
                product.name = product.name + 'beforeUpdate;';
            }
        }
        
        public override void afterUpdate(Crt_TriggerContext context) {

            for (SObject obj : context.newList) {
                Product2 product = (Product2) obj;
                product.name = product.name + 'afterUpdate;';
            }
        }
       
        public override void beforeDelete(Crt_TriggerContext context) {

            for (SObject obj : context.oldList) {
                Product2 product = (Product2) obj;
                product.name = product.name + 'beforeDelete;';
            }
        }
       
        public override void afterDelete(Crt_TriggerContext context) {

            for (SObject obj : context.oldList) {
                Product2 product = (Product2) obj;
                product.name = product.name + 'afterDelete;';
            }
        }
       
        public override void afterUndelete(Crt_TriggerContext context) {
            for (SObject obj : context.newList) {
                Product2 product = (Product2) obj;
                product.name = product.name + 'afterUndelete;';
            }
        }
        
        public override void finish(Crt_TriggerContext context) {
            List<SObject> listFromContext = context.newList ?? context.oldList;
            for (SObject obj : listFromContext) {
                Product2 product = (Product2) obj;
                product.name = product.name + 'finish;';
            }
        }
    }


    public class TriggerHandlerTestNotExtendingHandlerClass {

    }
}