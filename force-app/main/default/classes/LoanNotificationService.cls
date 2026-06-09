public with sharing class LoanNotificationService {
    public static void queueSubmissionNotification(List<Loan_Application__c> applications) {
        List<Loan_Notification__c> notifications = new List<Loan_Notification__c>();
        for (Loan_Application__c application : applications) {
            if (String.isBlank(application.Applicant_Email__c)) {
                continue;
            }
            notifications.add(new Loan_Notification__c(
                Loan_Application__c = application.Id,
                Recipient_Email__c = application.Applicant_Email__c,
                Status__c = 'Queued',
                Message__c = 'Your loan application has been received. Current status: ' + application.Status__c
            ));
        }
        if (!notifications.isEmpty()) {
            insert notifications;
        }
    }

    public static void queueStatusChangeNotifications(List<Loan_Application__c> applications, Map<Id, Loan_Application__c> oldMap) {
        List<Loan_Notification__c> notifications = new List<Loan_Notification__c>();
        for (Loan_Application__c application : applications) {
            Loan_Application__c oldApplication = oldMap.get(application.Id);
            if (oldApplication == null || oldApplication.Status__c == application.Status__c || String.isBlank(application.Applicant_Email__c)) {
                continue;
            }
            notifications.add(new Loan_Notification__c(
                Loan_Application__c = application.Id,
                Recipient_Email__c = application.Applicant_Email__c,
                Status__c = 'Queued',
                Message__c = 'Your loan application status changed to ' + application.Status__c + '.'
            ));
        }
        if (!notifications.isEmpty()) {
            insert notifications;
        }
    }
}
