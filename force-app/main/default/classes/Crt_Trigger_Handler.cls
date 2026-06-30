/**
* @description virtual (actually abstract) class for all trigger handlers 
*/
public virtual without sharing class Crt_Trigger_Handler {

	/**
	* @description Constructor 
	*/
    public Crt_Trigger_Handler() {

    }
    
	/**
	* @description this method will be executed before insert. Should be overriden if needed.
	* @param context Trigger Context instance with all trigger data 
	*/
    public virtual void beforeInsert(Crt_TriggerContext context) {

    }

	/**
	* @description this method will be executed after insert. Should be overriden if needed.
	* @param context Trigger Context instance with all trigger data 
	*/
    public virtual void afterInsert(Crt_TriggerContext context) {

    }

	/**
	* @description this method will be executed before update. Should be overriden if needed.
	* @param context Trigger Context instance with all trigger data 
	*/
    public virtual void beforeUpdate(Crt_TriggerContext context) {

    }

	/**
	* @description this method will be executed after update. Should be overriden if needed.
	* @param context Trigger Context instance with all trigger data 
	*/
    public virtual void afterUpdate(Crt_TriggerContext context) {

    }

	/**
	* @description this method will be executed before delete. Should be overriden if needed.
	* @param context Trigger Context instance with all trigger data 
	*/
    public virtual void beforeDelete(Crt_TriggerContext context) {

    }

	/**
	* @description this method will be executed after delete. Should be overriden if needed.
	* @param context Trigger Context instance with all trigger data 
	*/
    public virtual void afterDelete(Crt_TriggerContext context) {

    }

    /**
	* @description this method will be executed before undelete. Should be overriden if needed.
	* @param context Trigger Context instance with all trigger data 
	*/
    public virtual void beforeUndelete(Crt_TriggerContext context) {

    }

    /**
	* @description this method will be executed after undelete. Should be overriden if needed.
	* @param context Trigger Context instance with all trigger data 
	*/
    public virtual void afterUndelete(Crt_TriggerContext context) {

    }
    
	/**
	* @description this method will be executed in the end of trigger handler execution. Should be overriden if needed.
	* @param context Trigger Context instance with all trigger data 
	*/
    public virtual void finish(Crt_TriggerContext context) {

    }

}