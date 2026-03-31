/**
 * @description Service Request Trigger — bulkified, handler-pattern implementation.
 * @author      Praveena Ayyappan
 * @date        2024
 */
trigger ServiceRequestTrigger on Service_Request__c (
    before insert, after insert,
    before update, after update
) {
    switch on Trigger.operationType {
        when BEFORE_INSERT {
            ServiceRequestTriggerHandler.handleBeforeInsert(Trigger.new);
        }
        when AFTER_INSERT {
            ServiceRequestTriggerHandler.handleAfterInsert(Trigger.new);
        }
        when BEFORE_UPDATE {
            ServiceRequestTriggerHandler.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
        when AFTER_UPDATE {
            ServiceRequestTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
