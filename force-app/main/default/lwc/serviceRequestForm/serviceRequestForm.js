/**
 * @description JS controller for serviceRequestForm LWC.
 * @author      Praveena Ayyappan
 * @date        2024
 */
import { LightningElement, track } from 'lwc';
import { ShowToastEvent }          from 'lightning/platformShowToastEvent';
import createServiceRequest        from '@salesforce/apex/ServiceRequestController.createServiceRequest';

export default class ServiceRequestForm extends LightningElement {

    @track step          = 1;
    @track category      = '';
    @track priority      = '';
    @track description   = '';
    @track isSubmitting  = false;
    @track submittedId   = '';

    // ─── Options ─────────────────────────────────────────────────────────────
    get categoryOptions() {
        return [
            { label: 'IT Support',        value: 'IT Support'       },
            { label: 'HR',                value: 'HR'               },
            { label: 'Facilities',        value: 'Facilities'       },
            { label: 'Finance',           value: 'Finance'          },
            { label: 'Procurement',       value: 'Procurement'      },
            { label: 'Other',             value: 'Other'            },
        ];
    }

    get priorityOptions() {
        return [
            { label: '🔴 High',   value: 'High'   },
            { label: '🟡 Medium', value: 'Medium' },
            { label: '🟢 Low',    value: 'Low'    },
        ];
    }

    // ─── Step Visibility ─────────────────────────────────────────────────────
    get isStep1() { return this.step === 1; }
    get isStep2() { return this.step === 2; }
    get isStep3() { return this.step === 3; }

    get step1Class() { return `step ${this.step >= 1 ? 'active' : ''}`; }
    get step2Class() { return `step ${this.step >= 2 ? 'active' : ''}`; }
    get step3Class() { return `step ${this.step >= 3 ? 'active' : ''}`; }

    get priorityClass() {
        const map = { High: 'priority-high', Medium: 'priority-medium', Low: 'priority-low' };
        return map[this.priority] || '';
    }

    // ─── Handlers ────────────────────────────────────────────────────────────
    handleCategoryChange(event)    { this.category    = event.detail.value; }
    handlePriorityChange(event)    { this.priority    = event.detail.value; }
    handleDescriptionChange(event) { this.description = event.detail.value; }

    goToStep1() { this.step = 1; }

    goToStep2() {
        if (!this.validateStep1()) return;
        this.step = 2;
    }

    async handleSubmit() {
        this.isSubmitting = true;
        try {
            const id = await createServiceRequest({
                category:    this.category,
                priority:    this.priority,
                description: this.description
            });
            this.submittedId = id;
            this.step = 3;
            this.dispatchEvent(new ShowToastEvent({
                title:   'Success',
                message: 'Service request created: ' + id,
                variant: 'success'
            }));
        } catch (error) {
            this.dispatchEvent(new ShowToastEvent({
                title:   'Error',
                message: error.body?.message ?? 'An unexpected error occurred.',
                variant: 'error'
            }));
        } finally {
            this.isSubmitting = false;
        }
    }

    resetForm() {
        this.step        = 1;
        this.category    = '';
        this.priority    = '';
        this.description = '';
        this.submittedId = '';
    }

    // ─── Validation ──────────────────────────────────────────────────────────
    validateStep1() {
        const allValid = [...this.template.querySelectorAll('lightning-combobox, lightning-textarea')]
            .reduce((valid, field) => {
                field.reportValidity();
                return field.checkValidity() && valid;
            }, true);
        return allValid;
    }
}
