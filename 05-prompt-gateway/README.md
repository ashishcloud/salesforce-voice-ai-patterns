# Recipe 5: Testable `PromptGateway` Foundation (`05-prompt-gateway`)

A 1-method interface + `@TestVisible` registry that decouples your Apex services from `ConnectApi.EinsteinLLM` so every AI service can be unit-tested deterministically without `Test.isRunningTest()` branches.

## Files
- `classes/PromptGateway.cls` — 1-method interface: `String invoke(String templateName, Map<String, Object> inputs)`
- `classes/EinsteinPromptGateway.cls` — Production implementation backed by `ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate`
- `classes/PromptGatewayRegistry.cls` — Service locator with `@TestVisible overrideGateway` and `reset()`
- `classes/PromptGatewayTest.cls` — Unit tests verifying override, reset, and input validation

## How to Swap to Another LLM Runtime (e.g. Salesforce Models API)
Create a new class implementing `PromptGateway` and return it from `PromptGatewayRegistry.current()`. Every service built on top (`01-live-sentiment` through `04-qa-scoring`) continues working unchanged.

## Companion Article
[Stop Hardcoding ConnectApi.EinsteinLLM in Your Apex Controllers](https://www.ashishcloud.com/2026/12/stop-hardcoding-einstein-llm-in-apex)
