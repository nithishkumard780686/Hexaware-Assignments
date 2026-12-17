# Sprint Backlog & Mid-Sprint Re-Prioritisation – Set 1 (Digital Wallet)

## 1. Velocity Calculation & Sprint Commitment
- **Previous 3 Sprint Velocities:** `21`, `24`, `23` story points
- **Average Velocity:** `(21 + 24 + 23) / 3 = 22.67` → **23 Story Points** committed for the 10-day sprint.
- **Sprint Goal:** *"Enable wallet top-ups, peer-to-peer transfers, and real-time balance updates with full transaction history."*

### Selected Sprint Backlog (Initial Commitment: 23 Points)

| ID | User Story | Priority | Points | Status at Day 4 |
|---|---|---|---|---|
| **DW-01** | Add money to wallet via UPI / debit card | High | 5 | Done |
| **DW-02** | Send money to another wallet user by phone number | High | 5 | In Progress |
| **DW-03** | View real-time wallet balance and transaction history | High | 3 | Done |
| **DW-04** | Receive instant push/SMS alerts on debit/credit | Medium | 5 | In Progress |
| **DW-05** | Export monthly wallet statement as PDF | Low | 5 | Not Started (To Do) |
| **Total** | | | **23** | |

---

## 2. Task Breakdown with Hour Estimates (3 Selected Stories)

### DW-01: Add Money to Wallet (5 Points)
| Task | Owner | Estimate (hrs) | Board Status |
|---|---|---|---|
| Design wallet top-up UI screen | Dev 1 (Frontend) | 4 | Done |
| Build `/wallet/topup` API + validation | Dev 2 (Backend) | 6 | Done |
| Integrate payment gateway webhook | Dev 3 (Backend) | 6 | Done |
| Write unit & integration tests | Dev 4 (QA) | 4 | Done |

### DW-02: Peer-to-Peer Transfer (5 Points)
| Task | Owner | Estimate (hrs) | Board Status |
|---|---|---|---|
| Build recipient lookup & transfer form | Dev 1 (Frontend) | 5 | Done |
| Implement atomic ledger debit/credit | Dev 2 (Backend) | 8 | In Progress |
| Add concurrency & insufficient-funds tests | Dev 4 (QA) | 4 | To Do |

### DW-04: Instant Push/SMS Alerts (5 Points)
| Task | Owner | Estimate (hrs) | Board Status |
|---|---|---|---|
| Create notification event consumer | Dev 3 (Backend) | 5 | In Progress |
| Integrate SMS/push provider template | Dev 5 (Backend) | 5 | To Do |
| Verify alert delivery on staging | Dev 4 (QA) | 3 | To Do |

---

## 3. Mid-Sprint Re-Prioritisation (Day 4: Refund-to-Wallet Request)
On Day 4, the business requested a **Refund-to-Wallet (`DW-06`, 5 points)** feature.

- **Who Decides:** The **Product Owner** decides *what* enters or leaves the Sprint Backlog based on business value; the **Developers** confirm capacity and technical feasibility so total sprint scope stays within **23 points**.
- **What Is Added:** `DW-06: Credit merchant refunds directly to user wallet` (**5 points**).
- **What Is Removed:** `DW-05: Export monthly wallet statement as PDF` (**5 points**, still in `To Do`, lowest priority, and not part of the core top-up/transfer Sprint Goal) is moved back to the Product Backlog for the next sprint.
- **Result:** Net commitment remains **23 points**, keeping the sprint sustainable.
