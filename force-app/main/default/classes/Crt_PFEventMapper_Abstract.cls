/**
 * Master abstract class for all existing and future mappers that translate downstream requests
 * into platform events.
 *
 * Responsibilities:
 * - Iterate over a list of downstream requests.
 * - Delegate mapping of each request to the mapDownstreamRequestToPlatformEvent method
 *   implemented by subclasses.
 * - Return the resulting platform events.
 * - Handle payload serialization into a String for inclusion in the platform event.
 *
 * Subclasses must implement the methods for Data Transfer Object Mapping as well as Platform events mapping
 */
public abstract inherited sharing class Crt_PFEventMapper_Abstract {

    protected List<Crt_Downstream_Request__c> allDownstreamRequests;

    public Crt_PFEventMapper_Abstract(List<Crt_Downstream_Request__c> allDownstreamRequests){
        this.allDownstreamRequests = allDownstreamRequests;
    }
    
    public List<SObject> mapDownstreamRequestsToPlatformeEvents(List<Crt_Downstream_Request__c> downstreamRequestsToMap, Map<Id , String> mapOfDownstreamRequestIdAndOperation){
            List<SObject> listToReturn = new List<SObject>();
            for(Crt_Downstream_Request__c loopDRToMap : downstreamRequestsToMap) {
                String downstreamRequestOperation = mapOfDownstreamRequestIdAndOperation.get(loopDRToMap.Id);
                SObject mappedPlatformEvent = mapDownstreamRequestToPlatformeEvent(loopDRToMap , downstreamRequestOperation);
                listToReturn.add(mappedPlatformEvent);
            }
            String debug = 'finished mapping of DR: size: ' + downstreamRequestsToMap.size();
            Crt_Helper_LogManager.pushDebug(debug, getClassNameForLoggin() , null);
            return listToReturn;
        }

        public String generatePayloadAsAString(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation){
            Object payloadToSerialize = computePayload(downstreamRequestToMap , downstreamRequestOperation);
            if(payloadToSerialize == null){
                return null;
            }
            JSONGenerator generator = JSON.createGenerator(true);
            generator.writeObject(payloadToSerialize);
            String payloadAsAJson = generator.getAsString();
            // now we can do the necessary replacements like Currecy that must be renamed since we can't call a variable currency in Apex class
            
            Map<String, String> payLoadreplacements = getMapOfValuesToBeReplacedInThePayload();
            if(payLoadreplacements != null && !payLoadreplacements.isEmpty()){
                for(String keyToReplace : payLoadreplacements.keySet()){
                    String valueToReplaceWith = payLoadreplacements.get(keyToReplace);
                    payloadAsAJson = payloadAsAJson.replace(keyToReplace, valueToReplaceWith);
                }
            }
            payloadAsAJson = payloadAsAJson.replace('Crt_Currency', 'Currency');
            payloadAsAJson = payloadAsAJson.replace('AS_variable', 'AS');

            String infoLog = 'DOWNSTREAM REQUEST PAYLAOD VALUE: ' + payloadAsAJson;
            Crt_Helper_LogManager.pushInfo(infoLog, getClassNameForLoggin(), downstreamRequestToMap.Id);
            return payloadAsAJson;
        }

        protected virtual Map<String, String> getMapOfValuesToBeReplacedInThePayload(){
            // this is common, can be extended by overriding the method
            return new Map<String, String>{
                'Crt_Currency' => 'Currency',
                'AS_variable' => 'AS'
            };
        }

        public String cleanString(String s){
            return String.isNotBlank(s) ? s : '';
        }

        public Boolean cleanBoolean(Boolean b){
            return b != null ? b : false;
        }

        public String cleanDecimalAsAString(Decimal d){
            return d != null ? String.valueOf(d) : '';
        }

        public Decimal cleanDecimal(Decimal d){
            return d != null ? d : 0;
        }

        public String cleanDateTime(DateTime d){
            return cleanString(String.valueOf(d));
        }

        public String cleanDate(Date d){
            return cleanString(String.valueOf(d));
        }

        /**
         * 
         * Computes a payload object to be serialized and sent in the platform event, based on the provided downstream request and operation.
         * 
         */
        public abstract Object computePayload(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation);

        /**
         * 
         * Build the platform event
         * 
         */
        public abstract SObject mapDownstreamRequestToPlatformeEvent(Crt_Downstream_Request__c downstreamRequestToMap , String downstreamRequestOperation);

        
        /**
         * 
         * Simply put the class name to be used in the logs for better traceability of logs related to this mapper
         * 
         */
        public abstract String getClassNameForLoggin();
}