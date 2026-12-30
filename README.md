# Salesforce Voice AI Patterns

Clean-room, production-ready reference implementations for **Service Cloud Voice**, **Agentforce**, **Prompt Builder**, and **Data 360** — written for a generic support desk with zero proprietary dependencies.

Companion repository for [www.ashishcloud.com](https://www.ashishcloud.com).

## Recipes

| Folder | Pattern | Key Concepts |
|---|---|---|
| [`01-live-sentiment`](./01-live-sentiment) | Two-Speed Live Call Sentiment | Instant negation-aware LWC scorer + 800ms debounced Prompt Builder refinement + 24-point SVG sparkline + `WITH USER_MODE` / `as user` DML |
| [`02-live-assist`](./02-live-assist) | Real-Time Live Agent Assist | 4 bounded context inputs (`300 / 1200 / 400 / 1500`), one-glance JSON contract, defensive parser, scannable LWC card |
| [`03-call-wrap-up`](./03-call-wrap-up) | One-Click AI Call Wrap-Up | Editable human-in-the-loop draft, diff-before-DML, polymorphic `RelatedRecordId` check, atomic `Savepoint` across `VoiceCall` + `Case` |
| [`04-qa-scoring`](./04-qa-scoring) | Unified Human + AI QA Rubric | Single Apex service routing `HUMAN` / `AI_AGENT` call legs, deterministic `overallScore` math, async `Queueable` |
| [`05-prompt-gateway`](./05-prompt-gateway) | Testable `PromptGateway` + `Parser` | 1-method gateway interface + `@TestVisible` registry + deterministic unit tests without `Test.isRunningTest()` |
| [`06-soft-and-search`](./06-soft-and-search) | Soft-AND Search & Ranking | `must` vs. `prefer` intent JSON schema + parameterized SQL `ORDER BY` soft-AND scoring + Node unit tests |

## Quick Start

```bash
# Run all local JS unit tests (Node 20+)
node --test 01-live-sentiment/lwc/liveCallSentiment/__tests__/scorer.test.mjs 06-soft-and-search/__tests__/softAndScorer.test.mjs

# Deploy shared gateway + any recipe to a Salesforce scratch org or sandbox
sf project deploy start --source-dir 05-prompt-gateway --source-dir 01-live-sentiment -o <your-org-alias>

# Run Apex unit tests
sf apex run test --class-names PromptGatewayTest LiveSentimentServiceTest LiveAssistServiceTest CallWrapUpServiceTest CallQaScoringServiceTest --result-format human -o <your-org-alias>
```

## License

MIT — use freely in your own Salesforce orgs and demos.
