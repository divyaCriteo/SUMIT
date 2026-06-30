public class Crt_DownstreamRequest_BpNumberAction {

    @InvocableMethod(
        label = 'Update Account BP Number from Downstream Request'
        description = 'Updates BP Number on CLE/ALE accounts based on Downstream Request data'
    )
    public static void updateBpNumber(List<Id> drIds) {
        List<Crt_Downstream_Request__c> requests = new List<Crt_Downstream_Request__c>();
        
        for (Id drId : drIds) {
            requests.add(new Crt_Downstream_Request__c(Id = drId));
        }

        Crt_DownstreamRequest_Service.updateLeBpNumberOnSubscriptionCompleted(requests);
    }
}