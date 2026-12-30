# Recipe 03: One-Click AI Call Wrap-Up

Human-in-the-loop call wrap-up with structured Prompt Builder drafts, diff-before-DML, polymorphic `RelatedRecordId` checks, and atomic `Savepoint` rollback across `VoiceCall` and `Case`.

## Included
- `classes/WrapUpDraft.cls` — editable 4-field DTO (`summary`, `issue`, `resolution`, `isResolved`).
- `classes/WrapUpSaveResult.cls` — save outcome DTO (`voiceCallUpdated`, `caseSynced`).
- `classes/WrapUpParser.cls` — defensive JSON parser that defaults `isResolved` to `false` on malformed output.
- `classes/CallWrapUpService.cls` — diffs before DML and wraps `VoiceCall` + `Case` updates in `Database.setSavepoint()` + `update as user`.
- `classes/CallWrapUpServiceTest.cls` — unit tests covering fenced/malformed JSON, polymorphic non-Case `RelatedRecordId`, and idempotent Case sync.
- `lwc/callWrapUpPanel/` — editable wrap-up form with rep-controlled Case-close toggle.

## Companion Article
[One-Click AI Call Wrap-Up That Support Reps Actually Trust](https://www.ashishcloud.com/2026/12/one-click-ai-call-wrap-up)
