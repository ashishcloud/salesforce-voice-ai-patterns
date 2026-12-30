# Recipe 04: Unified Human + AI Voice QA Rubric

Score human-handled and AI-agent-handled `VoiceCall` legs on the exact same QA scorecard (`Empathy`, `Resolution`, `Policy Accuracy`, deterministic `Overall`, and coaching note).

## Included
- `classes/QaScorecard.cls` — unified scorecard DTO with `invalidFallback()`.
- `classes/QaScorecardParser.cls` — clamps subscores to `1–5` and computes `overallScore` deterministically in Apex (never trusting LLM arithmetic).
- `classes/CallQaScoringService.cls` — routes `HUMAN` vs. `AI_AGENT` via an exhaustive `switch` and persists via `WITH USER_MODE` + `update as user`.
- `classes/CallQaQueueable.cls` — async post-call `Queueable` (`Database.AllowsCallouts`).
- `classes/CallQaScoringServiceTest.cls` — unit tests covering template routing, deterministic math, clamping, null/malformed fallbacks, and Queueable execution.

## Companion Article
[Score Human Reps and AI Voice Agents on the Exact Same QA Rubric](https://www.ashishcloud.com/2026/12/unified-voice-qa-rubric)
