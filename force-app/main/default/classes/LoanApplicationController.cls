public with sharing class LoanApplicationController {
    public class ApplicationRequest {
        @AuraEnabled public String applicantName { get; set; }
        @AuraEnabled public String applicantEmail { get; set; }
        @AuraEnabled public Decimal annualIncome { get; set; }
        @AuraEnabled public Decimal requestedAmount { get; set; }
        @AuraEnabled public Integer loanTermMonths { get; set; }
        @AuraEnabled public Decimal debtToIncomeRatio { get; set; }
        @AuraEnabled public String employmentStatus { get; set; }
    }

    public class ApplicationResponse {
        @AuraEnabled public Id applicationId { get; set; }
        @AuraEnabled public String status { get; set; }
        @AuraEnabled public String eligibilityStatus { get; set; }
        @AuraEnabled public String message { get; set; }
    }

    @AuraEnabled
    public static ApplicationResponse submitApplication(ApplicationRequest request) {
        validateRequest(request);

        Loan_Application__c application = new Loan_Application__c(
            Applicant_Name__c = request.applicantName,
            Applicant_Email__c = request.applicantEmail,
            Annual_Income__c = request.annualIncome,
            Requested_Amount__c = request.requestedAmount,
            Loan_Term_Months__c = request.loanTermMonths,
            Debt_To_Income_Ratio__c = request.debtToIncomeRatio,
            Employment_Status__c = request.employmentStatus,
            Status__c = 'Submitted',
            Eligibility_Status__c = 'Pending'
        );

        LoanEligibilityService.applyEligibility(application);
        LoanAssignmentService.assignOfficer(application);
        insert application;

        CreditScoreService.requestCreditScore(application.Id);
        LoanNotificationService.queueSubmissionNotification(new List<Loan_Application__c>{ application });

        ApplicationResponse response = new ApplicationResponse();
        response.applicationId = application.Id;
        response.status = application.Status__c;
        response.eligibilityStatus = application.Eligibility_Status__c;
        response.message = 'Loan application submitted successfully.';
        return response;
    }

    private static void validateRequest(ApplicationRequest request) {
        if (request == null) {
            throw new AuraHandledException('Application details are required.');
        }
        if (String.isBlank(request.applicantName) || String.isBlank(request.applicantEmail)) {
            throw new AuraHandledException('Applicant name and email are required.');
        }
        if (request.annualIncome == null || request.annualIncome <= 0) {
            throw new AuraHandledException('Annual income must be greater than zero.');
        }
        if (request.requestedAmount == null || request.requestedAmount <= 0) {
            throw new AuraHandledException('Requested amount must be greater than zero.');
        }
        if (request.loanTermMonths == null || request.loanTermMonths < 6 || request.loanTermMonths > 360) {
            throw new AuraHandledException('Loan term must be between 6 and 360 months.');
        }
    }
}
