# Sprint Review Agenda & Demo Script – Set 2 (Airline Web Check-in)

## Sprint Review Agenda (45 Minutes)
1. **Welcome & Sprint Goal Recap (5 min) – Product Owner:** Review committed 27 points, Sprint Goal, and the mid-sprint payment sandbox impediment (`IMP-AWC-01`).
2. **Live Increment Demo (20 min) – Developers:** Walk through completed stories against Acceptance Criteria (see demo script below).
3. **Stakeholder Feedback & Q&A (10 min) – All:** Collect feedback from Airport Operations, Customer Support, and Airline Business Leads.
4. **Backlog & Next Sprint Preview (10 min) – Product Owner:** Preview refined stories (`AWC-07`, `AWC-08A`, `AWC-08B`, `AWC-09`).

---

## Demonstration Script Against Acceptance Criteria

1. **`AWC-01` (Retrieve Booking):**
   - *Demo:* Enter valid PNR `HX492A` and last name `Kumar` → show flight leg and passenger list.
   - *Negative AC:* Enter invalid PNR `INVALID` → show `"Booking not found. Please verify your PNR and last name."`
2. **`AWC-05` (Dangerous Goods Declaration):**
   - *Demo:* Attempt to proceed without checking the safety box → `"Continue"` button stays disabled; check box → proceeds.
3. **`AWC-02` (Seat Selection):**
   - *Demo:* Select available window seat `12A` on the seat map → seat highlights green and assigns to passenger; occupied seats are disabled.
4. **`AWC-04` & `AWC-06` (Boarding Pass & Email):**
   - *Demo:* Complete check-in → display QR boarding pass on screen, download PDF, and show confirmation email received in test inbox.
5. **`AWC-03` (Seat Upgrade – Status Note):**
   - *Demo:* Demonstrate UI + mock payment stub flow; note that live sandbox certification is pending vendor restoration.
