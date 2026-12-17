# Written Asynchronous Stand-Up – Set 2 (Airline Web Check-in)

**Context:** Distributed team across **IST (UTC+5:30)** and **GMT (UTC+0)** posting updates in the `#awc-standup` Slack/Teams channel before 10:00 AM local time.

## Async Stand-Up Posts

- **Aarav (Backend, IST – posted 09:30 IST):**
  - *Yesterday:* Completed `AWC-01` booking lookup API and unit tests.
  - *Today:* Building the mock payment-gateway stub to unblock `AWC-03` UI testing.
  - *Impediment:* `IMP-AWC-01` (vendor sandbox 503).

- **Priya (QA, IST – posted 09:45 IST):**
  - *Yesterday:* Verified `AWC-02` seat map and `AWC-05` dangerous goods validation on staging.
  - *Today:* Testing `AWC-04` PDF boarding pass QR code readability on mobile.
  - *Impediment:* None on `AWC-04`; waiting on Aarav's stub for `AWC-03`.

- **Liam (Frontend, GMT – posted 09:15 GMT):**
  - *Yesterday:* Integrated `AWC-02` interactive seat map with live seat-availability API.
  - *Today:* Wiring `AWC-06` email confirmation screen and preparing Sprint Review demo flow.
  - *Impediment:* Need Aarav's mock stub URL once deployed so I can test the upgrade error banner.

---

## Comparison: Written Async Stand-Up vs. Live Stand-Up

| Aspect | Written Async Stand-Up | Live Synchronous Stand-Up |
|---|---|---|
| **Time-Zone Fit** | Ideal across IST/GMT; nobody joins outside working hours. | Hard to schedule without early-morning or late-evening calls. |
| **Traceability** | Creates a searchable written record of blockers and handoffs. | Verbal updates are easily forgotten unless someone takes notes. |
| **Collaboration Speed** | Slower back-and-forth when clarifying a complex blocker. | Immediate 2-minute discussion can resolve dependencies on the spot. |
| **Engagement Risk** | Can become a passive status report if teammates don't read replies. | Higher energy and shared team accountability in real time. |
