# Recipe 1: Two-Speed Live Call Sentiment (`01-live-sentiment`)

Instant client-side sentiment feedback in LWC (`0ms`) paired with debounced Prompt Builder refinement (`800ms`) and a capped 24-point SVG sparkline persisted on `VoiceCall`.

## Prerequisites
- Salesforce org with **Service Cloud Voice** enabled (provides the standard `VoiceCall` object) and **Einstein Prompt Builder** enabled.
- Salesforce CLI (`sf`) authenticated to your sandbox or scratch org.

---

## 1. One-Command Deploy

Deploy the shared `PromptGateway` (`05-prompt-gateway`) and this recipe (`01-live-sentiment`) together — includes Apex classes, LWC, the two `VoiceCall` custom fields (`Sentiment_Score__c`, `Sentiment_Timeline__c`), and the `Live_Call_Sentiment_User` Permission Set:

```bash
sf project deploy start \
  --source-dir 05-prompt-gateway \
  --source-dir 01-live-sentiment \
  -o <your-org-alias>
```

Assign the Permission Set to your user (required because Apex runs with `WITH USER_MODE` and `update as user`):

```bash
sf org assign permset --name Live_Call_Sentiment_User -o <your-org-alias>
```

Run the Apex unit tests (runs in milliseconds, zero LLM callouts):

```bash
sf apex run test \
  --class-names PromptGatewayTest LiveSentimentServiceTest \
  --result-format human \
  -o <your-org-alias>
```

Run the local JS unit tests for the LWC scorer (Node 20+):

```bash
node --test 01-live-sentiment/lwc/liveCallSentiment/__tests__/scorer.test.mjs
```

---

## 2. Create the Prompt Builder Template (`Live_Call_Sentiment`)

In **Setup → Prompt Builder → New Prompt Template**:
- **Type:** `Flex`
- **API Name:** `Live_Call_Sentiment` (or use any name and set it in Lightning App Builder)
- **Free Text Input:** `RecentTranscript` (referenced in Apex as `Input:RecentTranscript`)

Paste this prompt body and activate the template:

```text
You are a real-time support call sentiment analyst.
Analyze the recent call transcript below and return ONLY valid JSON with no markdown fences and no extra text.

Schema:
{
  "label": "Positive" | "Neutral" | "Negative",
  "score": <integer 0 to 100, where 0 is very negative, 50 is neutral, 100 is very positive>,
  "trend": "rising" | "steady" | "falling",
  "reason": "<1 short sentence explaining why>",
  "tip": "<1 short actionable coaching tip for the rep, or empty string if positive>"
}

Transcript:
{!$Input:RecentTranscript}
```

---

## 3. Drop the Component on Your `VoiceCall` Record Page

1. Open any `VoiceCall` record → **Setup (gear) → Edit Page** (Lightning App Builder).
2. Drag **`Live Call Sentiment`** from **Custom Components** onto the right-hand sidebar.
3. Configure the component properties on the right panel:
   - **Prompt Builder Template API Name:** `Live_Call_Sentiment` (default)
   - **Debounce Window (ms):** `800` (default)
   - **Enable Demo Utterance Simulator:** check `true` while testing so you can type sample customer lines right on the card without an active phone call (uncheck for production).
4. **Save & Activate.**

### Wiring to Live Service Cloud Voice Transcripts
In your console wrapper (or by adding `lightning-service-cloud-voice-toolkit-api` to `liveCallSentiment.html`), forward each incoming `transcript` event straight to the component's public API:

```js
// Inside your transcript listener:
this.template.querySelector('c-live-call-sentiment')
  ?.handleTranscriptChunk(event.detail.sender, event.detail.content);
```

---

## 4. How to Customize for Your Use Case

| What you want to change | Where to edit | Notes |
|---|---|---|
| **Industry-specific keywords** (e.g. billing, healthcare, SaaS outages) | `lwc/liveCallSentiment/scorer.js` (`POSITIVE`, `NEGATIVE`, `NEGATORS`) | Keep the sets small (15–30 high-signal words) and re-run `node --test` after edits. |
| **Different Prompt Template per queue/line of business** | Lightning App Builder → **Prompt Builder Template API Name** | No Apex edit needed — passed straight into `LiveSentimentController.evaluateSentiment`. |
| **Tighter or looser debounce** | Lightning App Builder → **Debounce Window (ms)** | `600–1000ms` works well for natural speech pauses. |
| **Different score thresholds** | `classes/SentimentParser.cls` (`deriveLabel`) & `scorer.js` | Default: `>= 62` Positive, `<= 38` Negative. |
| **Swap Prompt Builder for Models API** | Implement `PromptGateway` (`05-prompt-gateway`) | Zero changes needed in `LiveSentimentService` or LWC. |
| **Skip persisting on `VoiceCall`** | Pass `voiceCallId = null` or remove `persistSparklinePoint` call | Useful if you only want ephemeral in-call coaching. |
