@IsTest
private class LoanApplicationServiceTest {
    private class CreditScoreMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setStatusCode(200);
            response.setBody('{"score":720,"referenceId":"CR-12345"}');
            return response;
        }
    }

    @IsTest
    static void submitApplicationCreatesLoanAndNotification() {
        Test.setMock(HttpCalloutMock.class, new CreditScoreMock());

        LoanApplicationController.ApplicationRequest request = new LoanApplicationController.ApplicationRequest();
        request.applicantName = 'Asha Mehta';
        request.applicantEmail = 'asha@example.com';
        request.annualIncome = 1200000;
        request.requestedAmount = 2500000;
        request.loanTermMonths = 120;
        request.debtToIncomeRatio = 28;
        request.employmentStatus = 'Salaried';

        Test.startTest();
        LoanApplicationController.ApplicationResponse response = LoanApplicationController.submitApplication(request);
        Test.stopTest();

        Loan_Application__c application = [
            SELECT Status__c, Eligibility_Status__c, Assigned_Officer__c, Credit_Score__c, External_Credit_Reference__c
            FROM Loan_Application__c
            WHERE Id = :response.applicationId
        ];
        System.assertEquals('Under Review', application.Status__c);
        System.assertEquals('Eligible', application.Eligibility_Status__c);
        System.assertNotEquals(null, application.Assigned_Officer__c);
        System.assertEquals(720, application.Credit_Score__c);
        System.assertEquals('CR-12345', application.External_Credit_Reference__c);

        System.assertEquals(1, [SELECT COUNT() FROM Credit_Score_Request__c WHERE Loan_Application__c = :application.Id AND Status__c = 'Completed']);
        System.assert([SELECT COUNT() FROM Loan_Notification__c WHERE Loan_Application__c = :application.Id] > 0);
    }

    @IsTest
    static void ineligibleApplicationIsRejected() {
        Loan_Application__c application = new Loan_Application__c(
            Applicant_Name__c = 'Ravi Shah',
            Applicant_Email__c = 'ravi@example.com',
            Annual_Income__c = 300000,
            Requested_Amount__c = 3000000,
            Loan_Term_Months__c = 60,
            Debt_To_Income_Ratio__c = 50,
            Employment_Status__c = 'Unemployed',
            Status__c = 'Submitted'
        );

        insert application;

        application = [
            SELECT Status__c, Eligibility_Status__c, Rejection_Reason__c
            FROM Loan_Application__c
            WHERE Id = :application.Id
        ];
        System.assertEquals('Rejected', application.Status__c);
        System.assertEquals('Not Eligible', application.Eligibility_Status__c);
        System.assert(application.Rejection_Reason__c.contains('Employment status'));
    }
}
