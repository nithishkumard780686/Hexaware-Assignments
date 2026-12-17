# Sprint Retrospective & Action Items – Set 1 (Digital Wallet)

## What Went Well
- Fast, disciplined mid-sprint scope swap on Day 4 (`DW-05` out, `DW-06` in) kept total points at 23 without burning out the team.
- Clear API contracts and unit tests allowed `DW-01` and `DW-02` to pass QA with zero critical defects.

## What Needs Improvement
- Expired sandbox credentials (`IMP-01`) delayed `DW-04` testing on Day 3.
- Frontend waited on backend error codes because API error schemas were not finalised during Sprint Planning.

## Action Items

| # | Action Item | Owner | Target |
|---|---|---|---|
| **1** | Add a "Sandbox credentials & third-party keys verified" check to the Definition of Ready before Sprint Planning. | Scrum Master | Next Sprint Planning |
| **2** | Publish OpenAPI/Swagger error-code schemas in the repository before frontend task work begins on any story. | Backend Lead (Dev 2) | Starting Sprint 2 |
