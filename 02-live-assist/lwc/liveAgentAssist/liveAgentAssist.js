import { LightningElement, api, track } from 'lwc';
import suggest from '@salesforce/apex/LiveAssistService.suggest';

export default class LiveAgentAssist extends LightningElement {
  @api caseId;
  @track suggestion = null;
  copied = false;
  _requestSeq = 0;

  get hasSuggestion() {
    return Boolean(
      this.suggestion &&
        this.suggestion.suggestedReply &&
        this.suggestion.confidence !== 'low'
    );
  }

  get copyLabel() {
    return this.copied ? 'Copied' : 'Copy Reply';
  }

  @api
  async refreshSuggestion(latestLine, recentTurns = [], knowledgeSnippets = '') {
    const seq = ++this._requestSeq;
    this.copied = false;
    try {
      const result = await suggest({
        caseId: this.caseId,
        latestLine,
        recentTurns,
        knowledgeSnippets
      });
      if (seq !== this._requestSeq) return;
      this.suggestion = result;
    } catch {
      if (seq === this._requestSeq) {
        this.suggestion = null;
      }
    }
  }

  async handleCopyReply() {
    if (!this.suggestion?.suggestedReply) return;
    if (navigator?.clipboard?.writeText) {
      await navigator.clipboard.writeText(this.suggestion.suggestedReply);
      this.copied = true;
    }
  }
}
