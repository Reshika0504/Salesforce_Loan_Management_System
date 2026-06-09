public with sharing class LoanApprovalService {
    @AuraEnabled
    public static void approve(Id applicationId, String comments) {
        updateStatus(applicationId, 'Approved', comments, null);
    }

    @AuraEnabled
    public static void reject(Id applicationId, String reason) {
        updateStatus(applicationId, 'Rejected', null, reason);
    }

    private static void updateStatus(Id applicationId, String status, String comments, String rejectionReason) {
        if (applicationId == null) {
            throw new AuraHandledException('Application Id is required.');
        }
        Loan_Application__c application = [
            SELECT Id, Status__c, Credit_Score__c
            FROM Loan_Application__c
            WHERE Id = :applicationId
            LIMIT 1
        ];
        if (status == 'Approved' && application.Credit_Score__c == null) {
            throw new AuraHandledException('Credit score must be available before approval.');
        }
        application.Status__c = status;
        application.Approval_Comments__c = comments;
        application.Rejection_Reason__c = rejectionReason;
        update application;
    }
}
