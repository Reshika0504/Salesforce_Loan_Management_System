public with sharing class CreditScoreService {
    public class CreditResponse {
        public Integer score;
        public String referenceId;
    }

    @future(callout=true)
    public static void requestCreditScore(Id applicationId) {
        if (applicationId == null) {
            return;
        }

        Loan_Application__c application = [
            SELECT Id, Applicant_Email__c, Credit_Score__c
            FROM Loan_Application__c
            WHERE Id = :applicationId
            LIMIT 1
        ];

        Credit_Score_Request__c requestLog = new Credit_Score_Request__c(
            Loan_Application__c = application.Id,
            Status__c = 'Requested'
        );
        insert requestLog;

        try {
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:External_Credit_API/v1/credit-score?email=' + EncodingUtil.urlEncode(application.Applicant_Email__c, 'UTF-8'));
            request.setMethod('GET');
            request.setTimeout(10000);

            HttpResponse response = new Http().send(request);
            requestLog.Raw_Response__c = response.getBody();

            if (response.getStatusCode() >= 200 && response.getStatusCode() < 300) {
                CreditResponse payload = (CreditResponse) JSON.deserialize(response.getBody(), CreditResponse.class);
                application.Credit_Score__c = payload.score;
                application.External_Credit_Reference__c = payload.referenceId;
                LoanEligibilityService.applyEligibility(application);
                update application;

                requestLog.Status__c = 'Completed';
            } else {
                requestLog.Status__c = 'Failed';
            }
        } catch (Exception ex) {
            requestLog.Status__c = 'Failed';
            requestLog.Raw_Response__c = ex.getMessage();
        }
        update requestLog;
    }
}
