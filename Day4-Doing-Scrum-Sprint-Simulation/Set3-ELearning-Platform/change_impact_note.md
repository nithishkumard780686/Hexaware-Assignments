# Scope Change Impact, Blocked Stand-Up & Automation Note – Set 3 (E-Learning Platform)

## 1. Mid-Sprint Scope Change Impact Analysis (Day 6: `Certificate Download`)
On Day 6 of a 10-day sprint, the Product Owner requests a **`Certificate Download` (`EL-06`, 5 points)** feature for an upcoming launch.

- **What Can Be Swapped Out:** `EL-05: Filter course catalog by difficulty and duration` (**4 points**, still in `To Do`, lowest priority, and not required for the core playback/quiz/progress Sprint Goal) can be moved back to the Product Backlog.
- **What Must Wait:** Since `EL-06` is **5 points** and only **4 days remain** in the sprint (plus `EL-03` and `EL-04` are still in progress), adding `EL-06` now risks breaking both the Sprint Goal and quality. Unless the PO accepts swapping `EL-05` **and** deferring `EL-04` (or scoping a 3-point MVP static PDF certificate), the full `Certificate Download` story should be prioritised at the top of **next sprint**.
- **How the Sprint Goal Is Protected:** Any swap keeps total remaining work within capacity, never compromises the Definition of Done, and ensures `EL-01`, `EL-02`, and `EL-03` (the core Sprint Goal) finish cleanly.

---

## 2. Stand-Up Statement (Blocked Developer) & Scrum Master Follow-Up

- **Developer Stand-Up Statement:**
  - *Yesterday:* Built the frontend progress bar UI for `EL-03` (Course Completion Percentage).
  - *Today:* Ready to integrate the `/progress/summary` endpoint, but **blocked** because the backend API contract (response JSON schema) has not been published yet.
  - *Impediment:* Missing API contract for `/progress/summary`.

- **Scrum Master Follow-Up Action:**
  1. Facilitate a 15-minute **contract-alignment huddle** immediately after stand-up between the Frontend Dev, Backend Dev, and PO.
  2. Have the Backend Dev publish a sample JSON contract in the repo within 1 hour so Frontend can mock the response and finish integration tests without waiting for the full backend logic.

---

## 3. How Automation Supports the Definition of Done
Automated quality gates turn the **Definition of Done (DoD)** from a manual checklist into a fast, repeatable safeguard:
- **Linting (`ruff` / `flake8`):** Enforces consistent code style and catches unused imports or syntax issues before code review.
- **Automated Unit & Integration Tests:** Verify business logic (e.g., quiz scoring, completion percentages) on every commit, preventing regressions when scope changes occur.
- **CI/CD Pipeline:** Automatically runs linting, tests, and coverage checks on every Pull Request, blocking merges that fail DoD criteria so only shippable code reaches `main`.
