# Sprint Retrospective (Start–Stop–Continue) – Set 3 (E-Learning Platform)

## Start – Stop – Continue

- **Start:**
  - Publishing API JSON contracts before frontend implementation begins.
  - Using automated CI pipeline checks on every Pull Request.
- **Stop:**
  - Accepting mid-sprint scope requests without formally swapping out equal-sized work.
  - Leaving QA verification until the final two days of the sprint (which caused `EL-03` to stop at 80%).
- **Continue:**
  - Writing clear `Given / When / Then` acceptance criteria during refinement.
  - Daily stand-up focus on surfacing blockers early.

---

## Three SMART Action Items

| # | Action Item (Specific, Measurable, Achievable, Relevant, Time-bound) | Owner | Due |
|---|---|---|---|
| **1** | Publish OpenAPI/JSON schemas for all committed sprint stories in the repo before Day 2 of the sprint (100% of API-dependent stories). | Backend Lead | Sprint 2, Day 2 |
| **2** | Enforce a mid-sprint WIP/QA check on Day 5 so at least 50% of committed stories enter QA review before Day 6, preventing 80%-done carryovers. | Scrum Master & QA | Sprint 2, Day 5 |
| **3** | Configure GitHub Actions CI to run linting and unit tests on every PR with a >= 80% coverage gate before merge. | DevOps / Tech Lead | End of Sprint 2 Week 1 |
