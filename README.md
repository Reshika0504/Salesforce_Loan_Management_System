# Salesforce Loan Management System

A Salesforce-based loan application and approval system for banks. The project demonstrates end-to-end Salesforce development using custom objects, Apex, Lightning Web Components, validation rules, permission sets, approval-ready workflow design, and REST API integration patterns.

## Project Overview

Banks receive loan applications from customers and need a controlled workflow to validate eligibility, assign applications to officers, route approvals, integrate credit score checks, notify customers, and restrict sensitive data visibility.

This project implements that workflow on the Salesforce Platform using a deployable Salesforce DX structure.

## Key Features

- Customer loan application form built with Lightning Web Components.
- Custom data model for loan applications, documents, credit score requests, and notifications.
- Automated eligibility validation using Apex trigger handler and service classes.
- Officer assignment based on the `Loan_Officer` permission set.
- Approval-ready lifecycle using statuses such as `Submitted`, `Under Review`, `Approved`, `Rejected`, and `Funded`.
- External credit score integration pattern using Apex callouts and Named Credentials.
- Notification records generated for customer-facing status changes.
- Private sharing model for sensitive loan and credit data.
- Permission sets for loan officers and managers.
- Apex test coverage with HTTP callout mocking.

## Tech Stack

- Salesforce Platform
- Salesforce DX
- Apex
- SOQL
- Lightning Web Components
- Custom Objects and Fields
- Apex Triggers
- Validation Rules
- Permission Sets
- Named Credentials
- REST API Callouts
- Apex Test Classes
- Git and GitHub

## Architecture

```text
Customer
   |
   v
Lightning Web Component
   |
   v
LoanApplicationController
   |
   +--> LoanEligibilityService
   +--> LoanAssignmentService
   +--> CreditScoreService
   +--> LoanNotificationService
   |
   v
Loan_Application__c
```

## Main Salesforce Components

| Component | Purpose |
| --- | --- |
| `Loan_Application__c` | Stores customer loan application details and workflow status |
| `Loan_Document__c` | Stores application-related document metadata |
| `Credit_Score_Request__c` | Tracks external credit score API requests and responses |
| `Loan_Notification__c` | Stores generated customer notification records |
| `loanApplicationForm` | LWC for customer loan submission |
| `LoanApplicationController` | Apex controller used by the LWC |
| `LoanEligibilityService` | Applies business eligibility rules |
| `LoanAssignmentService` | Assigns applications to loan officers |
| `CreditScoreService` | Performs asynchronous credit score API callouts |
| `LoanNotificationService` | Creates notification records on status updates |
| `LoanApplicationTrigger` | Automates validation, assignment, and notifications |

## Business Rules Implemented

- Loan term must be between 6 and 360 months.
- Applications cannot be approved without a credit score.
- Rejected applications must include a rejection reason.
- Unemployed applicants are marked ineligible.
- High debt-to-income ratio applications are rejected.
- Requested amount is checked against annual income policy.

## Data Security

- Sensitive objects use private sharing.
- Loan officers receive limited operational access.
- Loan managers receive broader visibility and management access.
- Access is managed through permission sets:
  - `Loan_Officer`
  - `Loan_Manager`

## Setup

Install Salesforce CLI, then run:

```powershell
sf org login web --alias loan-dev
sf project deploy start --source-dir force-app --target-org loan-dev
sf apex run test --test-level RunLocalTests --target-org loan-dev --code-coverage
```

## Post Deployment Configuration

1. Update the `External_Credit_API` Named Credential with the real credit bureau endpoint and authentication method.
2. Assign `Loan_Officer` to users who should own and review loan applications.
3. Assign `Loan_Manager` to users who need full loan management visibility.
4. Add the `loanApplicationForm` component to a Lightning App Page, Home Page, or Experience Cloud page.
5. Configure a Salesforce Approval Process on `Loan_Application__c` for records with `Status__c = "Under Review"`.

## Testing

The project includes Apex tests for:

- Loan application submission.
- Eligibility validation.
- Officer assignment.
- Credit score callout handling with `HttpCalloutMock`.
- Notification record creation.

Run tests with:

```powershell
sf apex run test --test-level RunLocalTests --target-org loan-dev --code-coverage
```

## CV Highlights

- Built a Salesforce DX loan management application covering customer application intake, eligibility validation, officer assignment, approval workflow design, credit score API integration, and secure data access.
- Developed Apex services, triggers, test classes, and LWC UI components following Salesforce best practices.
- Implemented security controls using private sharing, validation rules, and permission sets.
