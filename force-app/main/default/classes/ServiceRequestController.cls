/**
 * @description Controller class for Service Request Management System.
 *              Provides Apex methods accessible from Lightning Web Components.
 * @author      Praveena Ayyappan
 * @date        2024
 */
public with sharing class ServiceRequestController {

    /**
     * @description Fetches all service requests for the current user's account.
     * @return      List of Service_Request__c records
     */
    @AuraEnabled(cacheable=true)
    public static List<Service_Request__c> getServiceRequests() {
        return [
            SELECT Id, Name, Status__c, Priority__c, Category__c,
                   Description__c, Assigned_To__c, CreatedDate, SLA_Due_Date__c,
                   Account__c, Account__r.Name
            FROM   Service_Request__c
            WHERE  CreatedById = :UserInfo.getUserId()
            ORDER  BY CreatedDate DESC
            LIMIT  200
        ];
    }

    /**
     * @description Creates a new Service Request record.
     * @param       category    The category of the request
     * @param       priority    Priority level (High/Medium/Low)
     * @param       description Detailed description of the request
     * @return      Id of the newly created record
     */
    @AuraEnabled
    public static Id createServiceRequest(String category, String priority, String description) {
        if (String.isBlank(category) || String.isBlank(priority) || String.isBlank(description)) {
            throw new AuraHandledException('All fields are required to create a service request.');
        }

        Service_Request__c sr = new Service_Request__c(
            Category__c    = category,
            Priority__c    = priority,
            Description__c = description,
            Status__c      = 'New',
            SLA_Due_Date__c = calculateSLADueDate(priority)
        );

        try {
            insert sr;
            return sr.Id;
        } catch (DmlException e) {
            throw new AuraHandledException('Failed to create service request: ' + e.getMessage());
        }
    }

    /**
     * @description Updates the status of an existing Service Request.
     * @param       requestId  The Id of the service request
     * @param       newStatus  The new status value
     */
    @AuraEnabled
    public static void updateRequestStatus(Id requestId, String newStatus) {
        Service_Request__c sr = [
            SELECT Id, Status__c FROM Service_Request__c WHERE Id = :requestId LIMIT 1
        ];
        sr.Status__c = newStatus;
        try {
            update sr;
        } catch (DmlException e) {
            throw new AuraHandledException('Failed to update status: ' + e.getMessage());
        }
    }

    /**
     * @description Retrieves service requests by status for dashboard filtering.
     * @param       status  Status to filter by
     * @return      Filtered list of Service_Request__c
     */
    @AuraEnabled(cacheable=true)
    public static List<Service_Request__c> getRequestsByStatus(String status) {
        return [
            SELECT Id, Name, Status__c, Priority__c, Category__c, CreatedDate
            FROM   Service_Request__c
            WHERE  Status__c = :status
            ORDER  BY Priority__c, CreatedDate DESC
        ];
    }

    /**
     * @description Calculates SLA due date based on priority.
     * @param       priority  Priority string (High/Medium/Low)
     * @return      Calculated SLA Date
     */
    private static Date calculateSLADueDate(String priority) {
        Integer slaDays = 7;
        if (priority == 'High')        slaDays = 1;
        else if (priority == 'Medium') slaDays = 3;
        return Date.today().addDays(slaDays);
    }
}
