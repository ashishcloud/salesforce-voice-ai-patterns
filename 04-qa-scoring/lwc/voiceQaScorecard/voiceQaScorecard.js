import { LightningElement, api } from 'lwc';

export default class VoiceQaScorecard extends LightningElement {
  @api scorecard = {
    empathyScore: 0,
    resolutionScore: 0,
    policyScore: 0,
    overallScore: 0,
    coachingNote: ''
  };

  get overallLabel() {
    return `${this.scorecard?.overallScore ?? 0}%`;
  }

  get empathyLabel() {
    return `${this.scorecard?.empathyScore ?? 0} / 5`;
  }

  get resolutionLabel() {
    return `${this.scorecard?.resolutionScore ?? 0} / 5`;
  }

  get policyLabel() {
    return `${this.scorecard?.policyScore ?? 0} / 5`;
  }

  get empathyStyle() {
    return `width: ${((this.scorecard?.empathyScore ?? 0) / 5) * 100}%`;
  }

  get resolutionStyle() {
    return `width: ${((this.scorecard?.resolutionScore ?? 0) / 5) * 100}%`;
  }

  get policyStyle() {
    return `width: ${((this.scorecard?.policyScore ?? 0) / 5) * 100}%`;
  }
}
