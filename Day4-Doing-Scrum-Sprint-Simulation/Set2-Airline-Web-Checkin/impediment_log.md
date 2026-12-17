# Impediment Log & Removal Plan – Set 2 (Airline Web Check-in)

## Impediment Log Entry

| Field | Details |
|---|---|
| **Impediment ID** | `IMP-AWC-01` |
| **Description** | The third-party payment-gateway sandbox environment required for testing `AWC-03` (Paid Seat Upgrade) is returning `503 Service Unavailable`. |
| **Impact** | Blocks integration and end-to-end QA testing of `AWC-03` (8 story points, ~30% of Sprint commitment); risks missing part of the Sprint Goal. |
| **Owner** | Scrum Master (with Backend Lead supporting) |
| **Escalation Path** | 1. Payment Vendor Technical Support / Sandbox Ops → 2. Internal Platform Engineering Lead → 3. Product Owner (if scope swap is needed after 24 hours). |
| **Expected Resolution** | Vendor restores sandbox within 4–8 hours; if not restored within 24 hours, switch to a local mock payment stub for Sprint Review and defer live sandbox sign-off. |

---

## How the Scrum Master Removes the Impediment
1. **Immediate Triage (Hour 0–1):** Confirm with developers whether the issue is a local firewall/credential problem or a vendor-wide outage.
2. **External Escalation (Hour 1–2):** Open a Priority-1 ticket with the payment-gateway vendor and escalate through the airline's vendor account manager.
3. **Unblock the Team (Hour 2–4):** Pair with the Backend Lead to stand up a lightweight **mock payment-gateway stub** returning deterministic success/declined responses so frontend and QA can continue testing `AWC-03` flows without waiting idly.
4. **Protect the Sprint Goal:** Update the Product Owner daily; if the real sandbox remains down by Day 6, collaborate with the PO on whether `AWC-03` moves to the next sprint or ships behind a feature flag.
