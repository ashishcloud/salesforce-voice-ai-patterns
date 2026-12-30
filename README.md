# Salesforce Voice AI Patterns

Clean-room, production-ready reference implementations for **Service Cloud Voice**, **Agentforce**, **Prompt Builder**, and **Data 360** — written for a generic support desk with zero proprietary dependencies.

Companion repository for [ashishcloud.com](https://ashishcloud.pages.dev).

## Recipes

| Folder | Pattern | Key Concepts |
|---|---|---|
| [`01-live-sentiment`](./01-live-sentiment) | Two-Speed Live Call Sentiment | Instant negation-aware LWC scorer + 800ms debounced Prompt Builder refinement + 24-point SVG sparkline + `WITH USER_MODE` / `as user` DML |
| [`02-live-assist`](./02-live-assist) | Real-Time Live Agent Assist | 4 bounded context inputs, one-glance JSON contract, defensive parser *(coming next)* |
| [`03-call-wrap-up`](./03-call-wrap-up) | One-Click AI Call Wrap-Up | Editable human-in-the-loop draft, diff-before-DML, atomic `VoiceCall` + `Case` sync *(coming next)* |
| [`04-qa-scoring`](./04-qa-scoring) | Unified Human + AI QA Rubric | Single Apex service routing `HUMAN` / `AI_AGENT` call legs to one `VoiceCall` scorecard *(coming next)* |
| [`05-prompt-gateway`](./05-prompt-gateway) | Testable `PromptGateway` + `Parser` | 1-method gateway interface + `@TestVisible` registry + deterministic unit tests without `Test.isRunningTest()` |
| [`06-soft-and-search`](./06-soft-and-search) | Soft-AND Search & Ranking | `must` vs. `prefer` intent JSON + parameterized SQL `ORDER BY` soft-AND scoring *(coming next)* |

## Quick Start

```bash
# Run local JS unit tests for the LWC local scorer (Node 20+)
node --test 01-live-sentiment/lwc/liveCallSentiment/__tests__/scorer.test.mjs

# Deploy shared gateway + Recipe 1 to a Salesforce scratch org or sandbox
sf project deploy start --source-dir 05-prompt-gateway --source-dir 01-live-sentiment -o <your-org-alias>

# Run Apex unit tests
sf apex run test --class-names PromptGatewayTest LiveSentimentServiceTest --result-format human -o <your-org-alias>
```

## License

MIT — use freely in your own Salesforce orgs and demos.
