# Recipe 06: Soft-AND Search & Ranking (`06-soft-and-search`)

Prevent conversational RAG and Agentforce retrievers from returning *"no results"* when good options exist by splitting `must` (hard `WHERE` eligibility) from `prefer` (weighted `ORDER BY` Soft-AND scoring).

## Included
- `intent-schema.json` — JSON Schema enforcing the `must` vs. `prefer` intent split.
- `soft-and-query.sql` — parameterized Soft-AND SQL query (`ORDER BY soft_score DESC, hybrid_score DESC`) ready for Data 360 Custom SQL Retrievers.
- `softAndScorer.mjs` — zero-dependency Node ESM reference implementation + honest borderline-option fallback.
- `__tests__/softAndScorer.test.mjs` — `node --test` unit tests verifying the exact scoring math (`5.0` vs. `3.0` strict, `6.8` vs. `5.0` flexible, `7.0` exact match).

## Run Tests
```bash
node --test 06-soft-and-search/__tests__/softAndScorer.test.mjs
```

## Companion Article
[Stop Letting Your AI Agent Turn Preferences Into Hard WHERE Filters](https://www.ashishcloud.com/2026/12/soft-and-search)
