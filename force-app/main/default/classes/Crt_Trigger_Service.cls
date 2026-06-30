/**
 * @description       : 
 * @author            : Pelika Gupta
 * @group             : 
 * @last modified on  : 12-09-2024
 * @last modified by  : Pelika Gupta
**/
global without sharing class Crt_Trigger_Service {

    
    // Public only for testing reason
    // a Map of Object API Name => List of handlers
    public static final Map<String, List<Trigger_Handler_Setting__mdt>> TRIGGER_HANDLER_SETTINGS = new Map<String, List<Trigger_Handler_Setting__mdt>>();

 
    private static List<Trigger_Handler_Setting__mdt> getCrt_Trigger_HandlerSetting(String objectApiName){
        if(! TRIGGER_HANDLER_SETTINGS.containsKey(objectApiName)){
            List<Trigger_Handler_Setting__mdt> handlersForAPIName = [
                SELECT
                    Crt_Handler_Class_Name__c,
                    Crt_Execution_Order__c,
                    Crt_Object_API_Name__c
                FROM
                    Trigger_Handler_Setting__mdt
                WHERE
                    Crt_Object_API_Name__c = :objectApiName
                    AND
                    Crt_Active__c = true
                ORDER BY
                    Crt_Execution_Order__c ASC
            ];
            TRIGGER_HANDLER_SETTINGS.put(objectApiName , handlersForAPIName);
        }        
        return TRIGGER_HANDLER_SETTINGS.get(objectApiName);
    }

    //Bypass Triggers flag from user data
	public static Boolean bypassTrigger {
		get {
			if(bypassTrigger == null) {
				//Search for active user (Automated User doesn't exist in this table)
				List<User> listUser = [SELECT Crt_Bypass_Automations__c FROM User WHERE Id = :UserInfo.getUserId()];
				if(!listUser.isEmpty()){
					bypassTrigger = listUser.get(0).Crt_Bypass_Automations__c;
				}
				else{
					bypassTrigger = false;
				}
			}
			return bypassTrigger;
		}
		set;
	}


    public static void run(){
        if (!Trigger.isExecuting) {
			throw new TriggerServiceException('This method should be called only from trigger');
		}
        Crt_TriggerContext context = generateContext();
        executeActions(context);
    }

    public static void run(Type handlerClass){
        if (!Trigger.isExecuting) {
			throw new TriggerServiceException('This method should be called only from trigger');
		}
        Crt_Trigger_Handler singleHandler = (Crt_Trigger_Handler) handlerClass.newInstance();
        Crt_TriggerContext context = generateContext();
        executeActions(context, new List<Crt_Trigger_Handler>{singleHandler});
    }

    @TestVisible
	private static void executeActions(Crt_TriggerContext context) {
        String sobjectType = getSObjectType(context);
        Map<String, Schema.SObjectField> mapofField = Schema.getGlobalDescribe().get(sobjectType).getDescribe().fields.getMap();

        // Handle GUID filling
        Crt_GUID_Service.handleGUIDFieldFilling(context);
        List<Crt_Trigger_Handler> handlers = instantiateHandlers(sobjectType);
        executeActions(context , handlers);
        
        // Enforce GUID update only if allowed
        Crt_GUID_Service.handleGUIDUpdateEnforcment(context);
    }

    private static Crt_TriggerContext generateContext(){
        return new Crt_TriggerContext(Trigger.old, Trigger.oldMap, Trigger.new, Trigger.newMap, Trigger.isBefore, Trigger.isAfter, Trigger.isInsert, Trigger.isUpdate, Trigger.isDelete, Trigger.isUndelete);
    }

	private static void executeActions(Crt_TriggerContext context, List<Crt_Trigger_Handler> handlers) {
        if (bypassTrigger) {
			return;
		}
		
		// execute handlers
		for (Crt_Trigger_Handler loopHandler : handlers) {
			executeHandlerActions(loopHandler , context);
		}
		// execute finish actions        
		if (context.isAfter) {
			for (Crt_Trigger_Handler loopHandler : handlers) {
				loopHandler.finish(context);
			}
            // flush all logs
            Crt_Helper_LogManager.flush();
		}
	}

    private static void executeHandlerActions(Crt_Trigger_Handler handler, Crt_TriggerContext context){
        if (context.isBefore) {
            if (context.isInsert) {
                handler.beforeInsert(context);
            } else if (context.isUpdate) {
                handler.beforeUpdate(context);
            } else if (context.isDelete) {
                handler.beforeDelete(context);
            }
        } else if (context.isAfter) {
            if (context.isInsert) {
                handler.afterInsert(context);
            } else if (context.isUpdate) {
                handler.afterUpdate(context);
            } else if (context.isDelete) {
                handler.afterDelete(context);
            } else if (context.isUndelete) {
                handler.afterUndelete(context);
            }
        }
    }


    private static List<Crt_Trigger_Handler> instantiateHandlers(String objectApiName) {
		List<Crt_Trigger_Handler> handlers = new List<Crt_Trigger_Handler>();
		for (Trigger_Handler_Setting__mdt setting : getCrt_Trigger_HandlerSetting(objectApiName)) {
			try {
				Type handlerType = Type.forName(setting.Crt_Handler_Class_Name__c);
				if (handlerType <> null) {
					handlers.add( (Crt_Trigger_Handler) handlerType.newInstance());
				} else {
					System.debug(LoggingLevel.ERROR, 'Crt_Trigger_Service can\'t instantiate handler for setting: ' + setting);
				}
			} catch (Exception exp) {
				System.debug(LoggingLevel.ERROR, 'Crt_Trigger_Service::onTrigger exception instantiating handler for setting: ' + setting + ' Exception: ' + exp.getMessage());
			}
		}
		return handlers;

	}


    

    public static String getSObjectType(Crt_TriggerContext context) {
		List<SObject> sobjects = context.isDelete ? context.oldList : context.newList;
		return sobjects.getSObjectType().getDescribe().getName();
	}

    /**
	* @description Exception from the trigger functionality 
	*/
	private class TriggerServiceException extends Exception{

	}
    
}