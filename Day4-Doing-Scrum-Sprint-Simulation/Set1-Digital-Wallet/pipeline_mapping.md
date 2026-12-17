# Definition of Done to Build Pipeline Mapping – Set 1 (Digital Wallet)

To ensure every story meets the **Definition of Done (DoD)** automatically and consistently, each DoD criterion maps directly to a stage in the CI/CD build pipeline:

| Pipeline Stage | Automated / Manual Gate | DoD Criterion Satisfied |
|---|---|---|
| **1. Build** | Compile/package code, run linter (`flake8`/`ruff`), static security scan (`bandit`), and dependency vulnerability check. | Code builds cleanly with zero syntax, lint, or high-severity security warnings. |
| **2. Test** | Run automated unit tests, API integration tests against wallet ledger, and enforce minimum 80% code coverage gate. | All unit and integration tests pass with >= 80% coverage on new business logic. |
| **3. Review** | Pull Request requires at least 1 peer code review approval, passing CI status checks, and QA verification of `Given/When/Then` acceptance criteria on staging. | Code is peer-reviewed and all acceptance criteria are verified without open Severity-1/2 defects. |
| **4. Merge** | Squash-and-merge to `main` triggers automated staging deployment and smoke tests for Product Owner sign-off. | Increment is integrated into `main`, deployable, and ready for Sprint Review acceptance. |
