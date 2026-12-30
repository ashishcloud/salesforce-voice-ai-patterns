import { LightningElement, api, track } from 'lwc';
import draftWrapUp from '@salesforce/apex/CallWrapUpService.draftWrapUp';
import saveAndSync from '@salesforce/apex/CallWrapUpService.saveAndSync';

export default class CallWrapUpPanel extends LightningElement {
  @api recordId;
  @track draft = { summary: '', issue: '', resolution: '', isResolved: false };
  isSaving = false;
  statusMessage = '';

  @api
  async generateDraft(transcript) {
    this.statusMessage = '';
    this.draft = await draftWrapUp({ transcript });
  }

  handleFieldChange(event) {
    const field = event.target.dataset.field;
    this.draft = { ...this.draft, [field]: event.target.value };
  }

  handleToggleChange(event) {
    this.draft = { ...this.draft, isResolved: event.target.checked };
  }

  async handleSave() {
    this.isSaving = true;
    this.statusMessage = '';
    try {
      const res = await saveAndSync({ voiceCallId: this.recordId, draft: this.draft });
      if (!res.voiceCallUpdated && !res.caseSynced) {
        this.statusMessage = 'No changes to save.';
      } else {
        this.statusMessage = res.caseSynced
          ? 'Wrap-up saved and linked Case status synced.'
          : 'Wrap-up saved.';
      }
    } catch (err) {
      this.statusMessage = err?.body?.message || 'Unable to save wrap-up.';
    } finally {
      this.isSaving = false;
    }
  }
}
