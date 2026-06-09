public with sharing class LoanApplicationTriggerHandler {
    public static void beforeInsert(List<Loan_Application__c> newApplications) {
        LoanEligibilityService.applyEligibility(newApplications);
        LoanAssignmentService.assignOfficer(newApplications);
    }

    public static void beforeUpdate(List<Loan_Application__c> newApplications) {
        LoanEligibilityService.applyEligibility(newApplications);
    }

    public static void afterUpdate(List<Loan_Application__c> newApplications, Map<Id, Loan_Application__c> oldMap) {
        LoanNotificationService.queueStatusChangeNotifications(newApplications, oldMap);
    }
}
