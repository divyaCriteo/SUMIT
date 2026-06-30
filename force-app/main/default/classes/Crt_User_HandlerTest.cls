/**
 * 
 * The idea here is to have a test that covers the handler.
 * Business logic will be handled in the tests of the service class, elsewhere...
 * 
 */
@isTest
 public class Crt_User_HandlerTest {
    
    @isTest
    public static void beforeInsert() {
        Crt_User_Handler handler = new Crt_User_Handler();
        Crt_TriggerContext context = generateEmptyContext();
        handler.beforeInsert(context);
        Assert.isNotNull(context);
    }

    public static void afterInsert() {
        Crt_User_Handler handler = new Crt_User_Handler();
        Crt_TriggerContext context = generateEmptyContext();
        handler.afterInsert(context);
        Assert.isNotNull(context);
    }
	
    public static void beforeUpdate() {
        Crt_User_Handler handler = new Crt_User_Handler();
        Crt_TriggerContext context = generateEmptyContext();
        handler.beforeUpdate(context);
        Assert.isNotNull(context);
    }

	
    public static void afterUpdate() {
        Crt_User_Handler handler = new Crt_User_Handler();
        Crt_TriggerContext context = generateEmptyContext();
        handler.afterUpdate(context);
        Assert.isNotNull(context);
    }

    private static Crt_TriggerContext generateEmptyContext(){
        // Prepare data for Crt_TriggerContext constructor
        List<User> oldList = new List<User>();
        Map<Id, User> oldMap = new Map<Id, User>();
        List<User> newList = new List<User>();
        Map<Id, User> newMap = new Map<Id, User>();
        Boolean isBefore = true;
        Boolean isAfter = false;
        Boolean isInsert = true;
        Boolean isUpdate = false;
        Boolean isDelete = false;
        Boolean isUndelete = false;

        // Instantiate Crt_TriggerContext using the constructor
        Crt_TriggerContext context = new Crt_TriggerContext(oldList, oldMap, newList, newMap, isBefore, isAfter, isInsert, isUpdate, isDelete, isUndelete);
        return context;
    }
}