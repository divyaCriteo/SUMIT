/**
 * @description       : Test class for Apex class - Crt_DAAPService
 * @author            : LTIM
 * @created on        : 07-Jan-2026
**/

@IsTest
public class Crt_DAAPServiceTest {

    /**
     * Mock HTTP response for DAAP callout
     */
    private class DAAPHttpMock implements HttpCalloutMock {
		
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');

            String mockBody = '{' +
                '"statement_id":"01f0e8af-cc05-1c3d-ad64-5c5f28281801",' +
                '"status":{"state":"SUCCEEDED"},' +
                '"manifest":{' +
                    '"format":"JSON_ARRAY",' +
                    '"schema":{' +
                        '"column_count":2,' +
                        '"columns":[' +
                            '{"name":"employee_criteo_id","type_text":"BIGINT","type_name":"LONG","position":0},' +
                            '{"name":"criteo_id","type_text":"BIGINT","type_name":"LONG","position":1}' +
                        ']' +
                    '},' +
                    '"total_chunk_count":1,' +
                    '"chunks":[{"chunk_index":0,"row_offset":0,"row_count":2}],' +
                    '"total_row_count":2,' +
                    '"truncated":false' +
                '},' +
                '"result":{' +
                    '"chunk_index":0,' +
                    '"row_offset":0,' +
                    '"row_count":2,' +
                    '"data_array":[' +
                        '["32808671","35402585"],' +
                        '["37425030","31059531"]' +
                    ']' +
                '}' +
            '}';

            res.setBody(mockBody);
            return res;
        }
    }

    @IsTest
    static void testGetFpUserIds_success() {
        Test.setMock(HttpCalloutMock.class, new DAAPHttpMock());
        List<String> criteoIds = new List<String>{'32808671','37425030'};
        Test.startTest();
        Map<String, String> result = Crt_DAAPService.getFpUserIds(criteoIds);
        Test.stopTest();
        System.assertEquals('35402585', result.get('32808671'));
    }
    
    @IsTest
    static void testGetFpUserIds_emptyInput() {
        Test.startTest();
        Map<String, String> result = Crt_DAAPService.getFpUserIds(new List<String>());
		Test.stopTest();
        System.assertNotEquals(null, result);
    }
}