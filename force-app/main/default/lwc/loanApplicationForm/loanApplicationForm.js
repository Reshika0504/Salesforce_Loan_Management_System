import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import submitApplication from '@salesforce/apex/LoanApplicationController.submitApplication';

export default class LoanApplicationForm extends LightningElement {
    applicantName = '';
    applicantEmail = '';
    employmentStatus = 'Salaried';
    annualIncome;
    requestedAmount;
    loanTermMonths = 60;
    debtToIncomeRatio = 0;
    isSubmitting = false;
    result;

    employmentOptions = [
        { label: 'Salaried', value: 'Salaried' },
        { label: 'Self Employed', value: 'Self Employed' },
        { label: 'Unemployed', value: 'Unemployed' },
        { label: 'Retired', value: 'Retired' }
    ];

    handleChange(event) {
        const field = event.target.dataset.field;
        this[field] = event.detail.value;
    }

    async submit() {
        const inputs = [...this.template.querySelectorAll('lightning-input, lightning-combobox')];
        const valid = inputs.reduce((isValid, input) => input.reportValidity() && isValid, true);
        if (!valid) {
            return;
        }

        this.isSubmitting = true;
        this.result = undefined;
        try {
            this.result = await submitApplication({
                request: {
                    applicantName: this.applicantName,
                    applicantEmail: this.applicantEmail,
                    employmentStatus: this.employmentStatus,
                    annualIncome: Number(this.annualIncome),
                    requestedAmount: Number(this.requestedAmount),
                    loanTermMonths: Number(this.loanTermMonths),
                    debtToIncomeRatio: Number(this.debtToIncomeRatio || 0)
                }
            });
            this.dispatchEvent(new ShowToastEvent({
                title: 'Application submitted',
                message: this.result.message,
                variant: 'success'
            }));
        } catch (error) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Submission failed',
                message: error?.body?.message || error.message,
                variant: 'error'
            }));
        } finally {
            this.isSubmitting = false;
        }
    }
}
