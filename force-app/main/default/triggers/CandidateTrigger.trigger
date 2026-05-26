trigger CandidateTrigger on Candidate__c (before insert, before update) {
    CandidateTriggerHandler handler = new CandidateTriggerHandler();
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            handler.beforeInsert(Trigger.new);
        } else if (Trigger.isUpdate) {
            handler.beforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
