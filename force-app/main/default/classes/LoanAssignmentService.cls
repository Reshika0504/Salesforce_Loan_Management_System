public with sharing class LoanAssignmentService {
    public static void assignOfficer(List<Loan_Application__c> applications) {
        Id officerId = findOfficerId();
        for (Loan_Application__c application : applications) {
            if (application.Assigned_Officer__c == null && application.Status__c != 'Rejected') {
                application.Assigned_Officer__c = officerId;
            }
        }
    }

    public static void assignOfficer(Loan_Application__c application) {
        assignOfficer(new List<Loan_Application__c>{ application });
    }

    private static Id findOfficerId() {
        List<PermissionSetAssignment> assignments = [
            SELECT AssigneeId
            FROM PermissionSetAssignment
            WHERE PermissionSet.Name = 'Loan_Officer'
            AND Assignee.IsActive = true
            ORDER BY CreatedDate ASC
            LIMIT 1
        ];
        return assignments.isEmpty() ? UserInfo.getUserId() : assignments[0].AssigneeId;
    }
}
