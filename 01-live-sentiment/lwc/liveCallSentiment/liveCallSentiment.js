import { LightningElement, api, track } from 'lwc';
import evaluateSentiment from '@salesforce/apex/LiveSentimentController.evaluateSentiment';
import { scoreLocally, buildSparklinePoints } from './scorer';

const MAX_TURNS = 8;
const MAX_POINTS = 24;

export default class LiveCallSentiment extends LightningElement {
  @api recordId;
  @api templateName = 'Live_Call_Sentiment';
  @api debounceMs = 800;
  @api enableDemoControls = false;

  @track label = 'Neutral';
  @track score = 50;
  @track trend = 'steady';
  @track reason = 'Listening to live transcript...';
  @track tip = '';
  @track source = 'local';
  @track timeline = [50];
  @track demoText = '';

  _recentTurns = [];
  _debounceTimer = null;
  _requestSeq = 0;
  _toolkitBound = false;
  _onTranscript = (event) => {
    const detail = event?.detail || {};
    const text = detail.content?.text || detail.content || '';
    const speaker = detail.sender?.role || detail.sender || 'END_USER';
    this.handleTranscriptChunk(speaker, text);
  };
  _onCallEnded = () => {
    window.clearTimeout(this._debounceTimer);
  };

  renderedCallback() {
    if (this._toolkitBound) return;
    const toolkit = this.template.querySelector('lightning-service-cloud-voice-toolkit-api');
    if (toolkit) {
      toolkit.addEventListener('transcript', this._onTranscript);
      toolkit.addEventListener('callended', this._onCallEnded);
      this._toolkitBound = true;
    }
  }

  disconnectedCallback() {
    window.clearTimeout(this._debounceTimer);
    const toolkit = this.template.querySelector('lightning-service-cloud-voice-toolkit-api');
    if (toolkit && this._toolkitBound) {
      toolkit.removeEventListener('transcript', this._onTranscript);
      toolkit.removeEventListener('callended', this._onCallEnded);
      this._toolkitBound = false;
    }
  }

  @api
  handleTranscriptChunk(speaker, text) {
    if (!text || !text.trim()) return;

    // Speed 1: instant local update (0ms)
    const local = scoreLocally(text);
    this.score = local.score;
    this.label = local.label;
    this.source = 'local';
    this.timeline = [...this.timeline, local.score].slice(-MAX_POINTS);

    this._recentTurns = [...this._recentTurns, `${speaker}: ${text}`].slice(-MAX_TURNS);

    // Speed 2: debounced Prompt Builder refinement
    const waitMs = Number(this.debounceMs) > 0 ? Number(this.debounceMs) : 800;
    window.clearTimeout(this._debounceTimer);
    this._debounceTimer = window.setTimeout(() => {
      this._refineWithLlm();
    }, waitMs);
  }

  handleDemoInput(event) {
    this.demoText = event.target.value;
  }

  handleDemoSubmit() {
    if (!this.demoText || !this.demoText.trim()) return;
    this.handleTranscriptChunk('Customer', this.demoText.trim());
    this.demoText = '';
  }

  async _refineWithLlm() {
    const seq = ++this._requestSeq;
    try {
      const res = await evaluateSentiment({
        voiceCallId: this.recordId,
        recentTranscript: this._recentTurns.join('\n'),
        templateName: this.templateName
      });
      // Ignore stale responses arriving out of order
      if (seq !== this._requestSeq || !res) return;

      this.label = res.label;
      this.score = res.score;
      this.trend = res.trend;
      this.reason = res.reason || this.reason;
      this.tip = res.tip || '';
      this.source = res.source || 'llm';
      if (Array.isArray(res.timeline) && res.timeline.length > 0) {
        this.timeline = res.timeline;
      }
    } catch {
      // Keep local score visible instead of flashing an error toast mid-call
    }
  }

  get sparklinePoints() {
    return buildSparklinePoints(this.timeline);
  }

  get badgeClass() {
    if (this.label === 'Positive') return 'badge badge--positive';
    if (this.label === 'Negative') return 'badge badge--negative';
    return 'badge badge--neutral';
  }
}
