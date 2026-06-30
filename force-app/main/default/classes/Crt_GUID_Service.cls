public class Crt_GUID_Service {
    
    private static Map<String , Boolean> MAP_OF_SOBJECT_TO_GUID_FIELD_EXIST = new Map<String , Boolean>();
    public static final String GUID_API_NAME_ON_ALL_OBJECTS = 'Crt_SF1_GUID__c';


    //Bypass GUID logic
    public static Boolean bypassGUIDLogic {
        get {
                if(bypassGUIDLogic == null) {
                    //Search for active user (Automated User doesn't exist in this table)
                    List<User> listUser = [SELECT Crt_Bypass_GUID_logic__c FROM User WHERE Id = :UserInfo.getUserId()];
                    if(!listUser.isEmpty()){
                        bypassGUIDLogic = listUser.get(0).Crt_Bypass_GUID_logic__c;
                    }
                    else{
                        bypassGUIDLogic = false;
                    }
                }
                return bypassGUIDLogic;
            }
        set;
    }


    public static Boolean keepExistingGUID {
        get {
                if(keepExistingGUID == null) {
                    //Search for active user (Automated User doesn't exist in this table)
                    List<User> listUser = [SELECT Crt_Keep_Existing_GUID__c FROM User WHERE Id = :UserInfo.getUserId()];
                    if(!listUser.isEmpty()){
                        keepExistingGUID = listUser.get(0).Crt_Keep_Existing_GUID__c;
                    }
                    else{
                        keepExistingGUID = false;
                    }
                }
                return keepExistingGUID;
            }
        set;
    }



    public static void handleGUIDFieldFilling(Crt_TriggerContext context){
        Boolean contextIsAppropriate = context.isBefore && context.isInsert;
        if(! contextIsAppropriate){
            return;
        }
        
        Boolean doNotExecuteLogic = userHaveAByPassOrObjectDontHaveGUIDField(context);
        if(doNotExecuteLogic){
            return;
        }
        Boolean keepExistingGUIDOnRecord = keepExistingGUID;
        for(SObject objectToSetGUID: context.newList){
            // If checkbox is ticked on user, check if there is an existing GUID
            if(keepExistingGUIDOnRecord){
                String actualValueOfGUID = (String) objectToSetGUID.get(GUID_API_NAME_ON_ALL_OBJECTS);
                Boolean guidIsNotEmpty = String.isNotBlank(actualValueOfGUID);
                // If checkbox is ticked and GUID is existing, skip GUID creation for this record
                if(guidIsNotEmpty){
                    continue;
                }
            }
            String guidForRecord = String.valueOf(UUID.randomUUID());
            objectToSetGUID.put(GUID_API_NAME_ON_ALL_OBJECTS ,guidForRecord);
        }
    }
	
    public static void handleGUIDUpdateEnforcment(Crt_TriggerContext context){
        Boolean contextIsAppropriate = context.isBefore && context.isUpdate;
        
        if(! contextIsAppropriate){
            return;
        }
               
        Boolean doNotExecuteLogic = userHaveAByPassOrObjectDontHaveGUIDField(context);
        if(doNotExecuteLogic){
            return;
        }
               
        for(SObject objectToBeVerified: context.newList){
            SOBject oldRecord = context.oldMap.get(objectToBeVerified.Id);
            String oldGuidValue = (String) oldRecord.get(GUID_API_NAME_ON_ALL_OBJECTS);
            String newGuidValue = (String) objectToBeVerified.get(GUID_API_NAME_ON_ALL_OBJECTS);
               
            // If different, go back to the old value
            if(oldGuidValue != newGuidValue){
                objectToBeVerified.put(GUID_API_NAME_ON_ALL_OBJECTS , oldGuidValue);
            }
        }
    }
        
    


    public static Boolean objectOfTheContextHasGUIDField(Crt_TriggerContext context){
        String objectAPIName = Crt_Trigger_Service.getSObjectType(context);
        if(! MAP_OF_SOBJECT_TO_GUID_FIELD_EXIST.containsKey(objectAPIName)){
            String fieldApiName = GUID_API_NAME_ON_ALL_OBJECTS.toLowerCase();
            Map<String, Schema.SObjectField> mapofField = Schema.getGlobalDescribe().get(objectAPIName).getDescribe().fields.getMap();
            Boolean sObjectHaveAGUIDField = mapofField.keyset().contains(fieldApiName);
            MAP_OF_SOBJECT_TO_GUID_FIELD_EXIST.put(objectAPIName , sObjectHaveAGUIDField);
    }
        return MAP_OF_SOBJECT_TO_GUID_FIELD_EXIST.get(objectAPIName);
    }

    private static Boolean userHaveAByPassOrObjectDontHaveGUIDField(Crt_TriggerContext context){
        Boolean objectDontHaveAGuidField = ! objectOfTheContextHasGUIDField(context);
        Boolean userHaveAByPassOrObjectDontHaveGUIDField = bypassGUIDLogic || objectDontHaveAGuidField;
        return userHaveAByPassOrObjectDontHaveGUIDField;
    }

}