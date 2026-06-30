public class Crt_Opportunity_Handler extends Crt_Trigger_Handler{

    public override void beforeInsert(Crt_TriggerContext context){
        
        Crt_Opportunity_Service.insertOppFieldValues((List<Opportunity>) context.newList);
    }


    public override void beforeUpdate(Crt_TriggerContext context){
        Crt_Opportunity_Service.updateOppFieldValues( (Map<Id,Opportunity>) context.newMap, (Map<Id,Opportunity>) context.oldMap);
       
    }


}