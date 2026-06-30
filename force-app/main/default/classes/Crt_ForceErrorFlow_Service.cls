public with sharing class Crt_ForceErrorFlow_Service {
    
    public class CustomException extends Exception {}
    
    @InvocableMethod(label='Throw Custom Flow Exception')
    public static void throwCustomFlowException(Inputs[] input){
        throw new CustomException(input[0].message);
    }
    
    public class Inputs{
        @InvocableVariable(label='Error Message')
        public string message;


        @InvocableVariable(label='Downstream Request Record ID')
        public Id downstreamRequesRecordId;
    }

    

}