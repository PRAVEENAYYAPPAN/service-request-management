/**
 * @description Trigger Handler for Service Request lifecycle automation.
 *              Handles all trigger events with bulkified logic.
 * @author      Praveena Ayyappan
 * @date        2024
 */
public with sharing class ServiceRequestTriggerHandler {

    /**
     * @description Executes before-insert logic: sets default fields.
     * @param       newRequests  List of new Service_Request__c records
     */
    public static void handleBeforeInsert(List<Service_Request__c> newRequests) {
        for (Service_Request__c sr : newRequests) {
            if (String.isBlank(sr.Status__c)) {
                sr.Status__c = 'New';
            }
            if (sr.SLA_Due_Date__c == null) {
                sr.SLA_Due_Date__c = calculateSLADate(sr.Priority__c);
            }
        }
    }

    /**
     * @description Executes after-insert logic: sends creation notifications.
     * @param       newRequests  List of newly inserted Service_Request__c records
     */
    public static void handleAfterInsert(List<Service_Request__c> newRequests) {
        List<Task> tasks = new List<Task>();
        for (Service_Request__c sr : newRequests) {
            tasks.add(new Task(
                Subject      = 'Review New Service Request: ' + sr.Name,
                WhatId       = sr.Id,
                Status       = 'Not Started',
                Priority     = sr.Priority__c,
                ActivityDate = Date.today().addDays(1)
            ));
        }
        if (!tasks.isEmpty()) insert tasks;

        // Notify external system via callout (async)
        if (!newRequests.isEmpty()) {
            List<Id> ids = new List<Id>();
            for (Service_Request__c sr : newRequests) ids.add(sr.Id);
            ExternalServiceIntegration.notifyExternalAsync(ids);
        }
    }

    /**
     * @description Executes before-update logic: validates status transitions.
     * @param       newRequests  New versions of the records
     * @param       oldMap       Map of old record versions
     */
    public static void handleBeforeUpdate(
        List<Service_Request__c> newRequests,
        Map<Id, Service_Request__c> oldMap
    ) {
        for (Service_Request__c sr : newRequests) {
            Service_Request__c oldSr = oldMap.get(sr.Id);
            if (!isValidTransition(oldSr.Status__c, sr.Status__c)) {
                sr.Status__c.addError(
                    'Invalid status transition from ' + oldSr.Status__c + ' to ' + sr.Status__c
                );
            }
            // Stamp closed date when resolved
            if (sr.Status__c == 'Closed' && oldSr.Status__c != 'Closed') {
                sr.Closed_Date__c = Date.today();
            }
        }
    }

    /**
     * @description Executes after-update logic: notifies on resolution.
     * @param       newRequests  Updated records
     * @param       oldMap       Previous record state
     */
    public static void handleAfterUpdate(
        List<Service_Request__c> newRequests,
        Map<Id, Service_Request__c> oldMap
    ) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Service_Request__c sr : newRequests) {
            if (sr.Status__c == 'Resolved' && oldMap.get(sr.Id).Status__c != 'Resolved') {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setTargetObjectId(sr.OwnerId);
                mail.setSubject('Service Request Resolved: ' + sr.Name);
                mail.setPlainTextBody(
                    'Your service request ' + sr.Name + ' has been resolved.\n' +
                    'Please review and close it if no further action is needed.'
                );
                mail.setSaveAsActivity(false);
                emails.add(mail);
            }
        }
        if (!emails.isEmpty()) Messaging.sendEmail(emails);
    }

    // ─── Private Helpers ──────────────────────────────────────────────────────

    private static Date calculateSLADate(String priority) {
        Map<String, Integer> slaDays = new Map<String, Integer>{
            'High'   => 1,
            'Medium' => 3,
            'Low'    => 7
        };
        return Date.today().addDays(slaDays.containsKey(priority) ? slaDays.get(priority) : 7);
    }

    private static Boolean isValidTransition(String fromStatus, String toStatus) {
        Map<String, Set<String>> validTransitions = new Map<String, Set<String>>{
            'New'         => new Set<String>{'In Progress', 'Cancelled'},
            'In Progress' => new Set<String>{'Pending Approval', 'Resolved', 'Cancelled'},
            'Pending Approval' => new Set<String>{'Approved', 'Rejected'},
            'Approved'    => new Set<String>{'In Progress'},
            'Resolved'    => new Set<String>{'Closed', 'Reopened'},
            'Reopened'    => new Set<String>{'In Progress'},
            'Closed'      => new Set<String>(),
            'Cancelled'   => new Set<String>()
        };
        Set<String> allowed = validTransitions.get(fromStatus);
        return allowed != null && allowed.contains(toStatus);
    }
}
