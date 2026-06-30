@IsTest
private class Crt_PFEventMapper_AbstractTest {

    

    @IsTest
    static void testCleanHelpers() {
        TestMapper mapper = new TestMapper(new List<Crt_Downstream_Request__c>());

        System.assertEquals('', mapper.cleanString(null));
        System.assertEquals('', mapper.cleanString(''));
        System.assertEquals('', mapper.cleanString('   '));
        System.assertEquals('abc', mapper.cleanString('abc'));

        System.assertEquals(false, mapper.cleanBoolean(null));
        System.assertEquals(true, mapper.cleanBoolean(true));

        System.assertEquals(0, mapper.cleanDecimal(null));
        System.assertEquals(12.34, mapper.cleanDecimal(12.34));

        System.assertEquals('', mapper.cleanDecimalAsAString(null));
        System.assertEquals('12.34', mapper.cleanDecimalAsAString(12.34));

        System.assertEquals('', mapper.cleanDate(null));
        System.assertNotEquals('', mapper.cleanDate(Date.today()));

        System.assertEquals('', mapper.cleanDateTime(null));
        System.assertNotEquals('', mapper.cleanDateTime(DateTime.now()));
    }



    @IsTest
    static void testMappers() {

        String valueToVerify = 'Truc DE OUF X()';
        Crt_Downstream_Request__c fakeDR = new Crt_Downstream_Request__c();
        fakeDR.Crt_Subscription_Contract_ID__c = valueToVerify;
        TestMapper mapper = new TestMapper(new List<Crt_Downstream_Request__c>{fakeDR});
        String result =  mapper.generatePayloadAsAString(fakeDR, '');

        // Now verify
        Assert.isTrue(result.contains(valueToVerify), 'the value should be in the JSON');
        Assert.isTrue(result.contains('SomeOtherField'), 'this field should be present');
        Assert.isFalse(result.contains('AS_variable'), 'this value should have been replaced');
        Assert.isFalse(result.contains('Crt_Currency'), 'this value should have been replaced');
        
    }


    @IsTest
    static void testPFEventMapper() {
        
        String valueToVerify = 'La même';
        Crt_Downstream_Request__c fakeDR = new Crt_Downstream_Request__c();
        fakeDR.Crt_Subscription_Contract_ID__c = valueToVerify;

        TestMapper mapper = new TestMapper(new List<Crt_Downstream_Request__c>{fakeDR});
        List<SObject> pfEvents = mapper.mapDownstreamRequestsToPlatformeEvents(new List<Crt_Downstream_Request__c>{fakeDR}, new Map<Id , String>());
        Assert.isFalse(pfEvents.isEmpty());
        
    }


    /**
     * Concrete test implementation to exercise the abstract base class behavior.
     */
    private class TestMapper extends Crt_PFEventMapper_Abstract {

        public TestMapper(List<Crt_Downstream_Request__c> allDownstreamRequests) {
            super(allDownstreamRequests);
        }

        

        public override Object computePayload(Crt_Downstream_Request__c downstreamRequestToMap, String downstreamRequestOperation) {
            if (downstreamRequestOperation == 'NULL') {
                return null;
            }
            // Intentionally uses field names that must be replaced by base class:
            // Crt_Currency -> Currency
            // AS_variable  -> AS
            return new PayloadDto('EUR', 'SOME_AS_VALUE', downstreamRequestToMap.Crt_Subscription_Contract_ID__c);
        }

        public override SObject mapDownstreamRequestToPlatformeEvent(Crt_Downstream_Request__c downstreamRequestToMap, String downstreamRequestOperation) {
            // We return any SObject to validate base behavior (signature is SObject).
            // Using Account avoids dependency on an actual Platform Event definition.
            String payload = generatePayloadAsAString(downstreamRequestToMap , null);
            Crt_Billing_Contact_Relationship_Event__e event = new Crt_Billing_Contact_Relationship_Event__e(Crt_Payload__c = payload);
            return event;
        }

        public override String getClassNameForLoggin() {
            return 'TestMapper';
        }
    }

    // DTO used only for JSON serialization testing.
    private class PayloadDto {
        public String Crt_Currency;
        public String AS_variable;
        public String SomeOtherField;

        public PayloadDto(String currencyIso, String asValue, String other) {
            this.Crt_Currency = currencyIso;
            this.AS_variable  = asValue;
            this.SomeOtherField = other;
        }
    }
}