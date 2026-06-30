@IsTest
	global class DAAPHttpMock implements HttpCalloutMock {
    global HttpResponse respond(HttpRequest req) {

        HttpResponse res = new HttpResponse();
        res.setStatusCode(200);
        res.setHeader('Content-Type', 'application/json');

        res.setBody(
            '{"result":{"data_array":[["32808671","35402585"],["37425030","31059531"]]}}'
        );

        return res;
    }
}