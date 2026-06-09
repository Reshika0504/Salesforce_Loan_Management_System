trigger LoanApplicationTrigger on Loan_Application__c (before insert, before update, after update) {
    if (Trigger.isBefore && Trigger.isInsert) {
        LoanApplicationTriggerHandler.beforeInsert(Trigger.new);
    }
    if (Trigger.isBefore && Trigger.isUpdate) {
        LoanApplicationTriggerHandler.beforeUpdate(Trigger.new);
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        LoanApplicationTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
    }
}
