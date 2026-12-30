# Recipe 02: Real-Time Live Agent Assist

Bounded 4-input context assembly + one-glance JSON contract + defensive parser for live Service Cloud Voice calls.

## Included
- `classes/AssistSuggestion.cls` — typed DTO with `empty()` and `isActionable()` guard.
- `classes/LiveAssistContextBuilder.cls` — enforces character caps (`300 / 1200 / 400 / 1500`) and `WITH USER_MODE` Case read.
- `classes/LiveAssistParser.cls` — strips markdown fences and degrades cleanly when confidence is `low` or JSON is truncated.
- `classes/LiveAssistService.cls` — invokes `Live_Agent_Assist` via `PromptGatewayRegistry`.
- `classes/LiveAssistServiceTest.cls` — deterministic Apex unit tests with zero callouts.
- `lwc/liveAgentAssist/` — scannable one-glance suggestion card with one-click copy and quiet low-confidence hiding.

## Companion Article
[Real-Time Live Agent Assist Without Awkward Dead Air](https://www.ashishcloud.com/2026/12/real-time-live-assist-without-dead-air)
