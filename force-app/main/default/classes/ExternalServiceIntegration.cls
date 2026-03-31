/**
 * @description Handles outbound REST API callouts to external service providers.
 * @author      Praveena Ayyappan
 * @date        2024
 */
public with sharing class ExternalServiceIntegration {

    private static final String NAMED_CREDENTIAL = 'callout:ExternalServiceAPI';
    private static final String NOTIFY_ENDPOINT  = '/api/v1/service-requests/notify';

    /**
     * @description Asynchronously notifies an external system about new service requests.
     *              Uses @future to avoid governor limits on callouts.
     * @param       requestIds  List of Service Request Ids to notify
     */
    @future(callout=true)
    public static void notifyExternalAsync(List<Id> requestIds) {
        List<Service_Request__c> requests = [
            SELECT Id, Name, Status__c, Priority__c, Category__c, Description__c
            FROM   Service_Request__c
            WHERE  Id IN :requestIds
        ];

        for (Service_Request__c sr : requests) {
            notifyExternal(sr);
        }
    }

    /**
     * @description Sends a REST POST request to the external system for a single record.
     * @param       sr  The Service Request to notify about
     */
    private static void notifyExternal(Service_Request__c sr) {
        Map<String, Object> payload = new Map<String, Object>{
            'salesforce_id' => sr.Id,
            'name'          => sr.Name,
            'status'        => sr.Status__c,
            'priority'      => sr.Priority__c,
            'category'      => sr.Category__c,
            'description'   => sr.Description__c,
            'timestamp'     => String.valueOf(Datetime.now())
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(NAMED_CREDENTIAL + NOTIFY_ENDPOINT);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(payload));
        req.setTimeout(10000);

        try {
            HttpResponse res = new Http().send(req);
            if (res.getStatusCode() != 200 && res.getStatusCode() != 201) {
                logCalloutError(sr.Id, res.getStatusCode(), res.getBody());
            }
        } catch (CalloutException e) {
            logCalloutError(sr.Id, 0, e.getMessage());
        }
    }

    /**
     * @description Logs callout errors to a custom object for auditing.
     */
    private static void logCalloutError(Id requestId, Integer statusCode, String message) {
        System.debug(LoggingLevel.ERROR,
            'Callout failed for ' + requestId +
            ' | HTTP ' + statusCode + ' | ' + message
        );
        // Insert to Callout_Log__c custom object in production
    }
}
