# Sprint Plan, Capacity & Refinement – Set 2 (Airline Web Check-in)

## 1. Team Capacity Calculation & Commitment
- **Team Size:** 6 members
- **Working Days in Sprint:** 8 working days
- **Focus Factor:** 70% (`0.70`)
- **Effective Capacity:** `6 × 8 × 0.70 = 33.6 ideal person-days` (at 6 productive hrs/day ≈ **201.6 hours**).
- **Historical Rate:** ~0.85 story points per ideal person-day → `33.6 × 0.85 ≈ 28.5` → **Commit 28 Story Points**.

---

## 2. Sprint Goal & Selected Stories with DoR Check
**Sprint Goal:** *"Allow passengers to check in online, select or upgrade seats, and download their digital boarding pass."*

| ID | User Story | Points | DoR Check |
|---|---|---|---|
| **AWC-01** | Retrieve booking using PNR and last name | 3 | **Ready:** Clear ACs, PNR API contract available, estimated. |
| **AWC-02** | Select free standard seat from interactive seat map | 5 | **Ready:** UI mockups approved, seat-map endpoint ready, estimated. |
| **AWC-03** | Pay for paid seat upgrade via payment gateway | 8 | **Ready at Planning:** Sandbox URL provided at Sprint start *(later blocked mid-sprint)*. |
| **AWC-04** | Generate mobile boarding pass (PDF & Apple/Google Wallet) | 5 | **Ready:** QR barcode spec and template verified. |
| **AWC-05** | Declare dangerous goods & confirm check-in | 3 | **Ready:** Compliance text approved by Legal/PO. |
| **AWC-06** | Email boarding pass copy to passenger | 4 *(or 3+1)* → **3** | **Ready:** SMTP template verified. *(Total: 27–28 pts)* |

*(Using Fibonacci: `3 + 5 + 8 + 5 + 3 + 3 = 27` Story Points committed, leaving 1 point buffer within the 28-point cap.)*

---

## 3. Backlog Refinement Session (Next Sprint's Top 5 Stories)

| ID | Candidate Story | Initial Estimate | Refinement Action |
|---|---|---|---|
| **AWC-07** | Multi-passenger group check-in | 5 | Ready as-is (5 pts). |
| **AWC-08** | **Manage extra baggage, lounge access, and priority boarding** | **13 (Oversized)** | **Split vertically into 2 smaller stories (see below).** |
| **AWC-09** | Passport & visa API verification for international flights | 8 | Ready; dependency on immigration test data noted. |
| **AWC-10** | SMS boarding gate change alert | 3 | Ready as-is (3 pts). |
| **AWC-11** | Self-service check-in cancellation | 5 | Ready as-is (5 pts). |

### Splitting the Oversized Story (`AWC-08`, 13 Points)
- **AWC-08A:** *As a passenger, I want to add and pay for extra checked baggage during web check-in, so that I avoid airport counter fees.* → **Re-estimated: 5 Points**
- **AWC-08B:** *As a passenger, I want to purchase lounge access or priority boarding during web check-in, so that I can upgrade my travel experience.* → **Re-estimated: 5 Points**
