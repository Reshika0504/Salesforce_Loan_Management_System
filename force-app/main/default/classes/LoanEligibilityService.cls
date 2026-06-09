public with sharing class LoanEligibilityService {
    private static final Decimal MAX_LOAN_TO_INCOME = 5;
    private static final Decimal MAX_DTI = 45;
    private static final Integer MIN_CREDIT_SCORE = 650;

    public static void applyEligibility(List<Loan_Application__c> applications) {
        for (Loan_Application__c application : applications) {
            applyEligibility(application);
        }
    }

    public static void applyEligibility(Loan_Application__c application) {
        if (application == null) {
            return;
        }
        if (application.Status__c == 'Approved' || application.Status__c == 'Rejected' || application.Status__c == 'Funded') {
            return;
        }

        List<String> reasons = new List<String>();
        if (application.Employment_Status__c == 'Unemployed') {
            reasons.add('Employment status is not eligible.');
        }
        if (application.Annual_Income__c == null || application.Annual_Income__c <= 0) {
            reasons.add('Annual income is required.');
        }
        if (application.Requested_Amount__c != null && application.Annual_Income__c != null
            && application.Annual_Income__c > 0
            && application.Requested_Amount__c > application.Annual_Income__c * MAX_LOAN_TO_INCOME) {
            reasons.add('Requested amount exceeds loan-to-income policy.');
        }
        if (application.Debt_To_Income_Ratio__c != null && application.Debt_To_Income_Ratio__c > MAX_DTI) {
            reasons.add('Debt-to-income ratio exceeds policy.');
        }
        if (application.Credit_Score__c != null && application.Credit_Score__c < MIN_CREDIT_SCORE) {
            reasons.add('Credit score is below policy.');
        }

        if (reasons.isEmpty()) {
            application.Eligibility_Status__c = 'Eligible';
            if (application.Status__c == 'Submitted') {
                application.Status__c = 'Under Review';
            }
            application.Rejection_Reason__c = null;
        } else {
            application.Eligibility_Status__c = 'Not Eligible';
            application.Status__c = 'Rejected';
            application.Rejection_Reason__c = String.join(reasons, ' ');
        }
    }
}
