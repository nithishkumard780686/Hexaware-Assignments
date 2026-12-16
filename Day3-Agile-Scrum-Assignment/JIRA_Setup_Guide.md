# Step-by-Step JIRA Setup, CSV Import & Export Guide

You can use this guide to publish **Set 1**, **Set 2**, or **Set 3** to a free Jira Cloud board in ~5 minutes and capture the screenshots/exports needed for submission.

---

## Step 1: Create a Free Jira Cloud Site (If You Don't Have One)
1. Go to [https://www.atlassian.com/software/jira/free](https://www.atlassian.com/software/jira/free) and sign up with your email/Google account.
2. Create a site name (e.g., `hexaware-day3-assignment.atlassian.net`).

---

## Step 2: Create a Scrum Project
1. Click **Projects** → **Create project**.
2. Choose **Scrum** template → click **Use template**.
3. Choose **Team-managed** (simplest) or **Company-managed**.
   - *Tip:* If you want to use Jira's **External System Import** CSV tool directly, **Company-managed** projects support full Epic-to-Story linking and Story Points out of the box.
4. Name your project (e.g., `Online Grocery Delivery`, `Insurance Claims Portal`, or `Hospital Appointment Booking`).
5. **For Set 2 (Required States: `To Do`, `In Progress`, `In Review`, `Done`):**
   - Go to **Board** → click **`...`** (top right) → **Configure board** (or **Board settings**) → **Columns**.
   - Add a column named **`In Review`** between `In Progress` and `Done`.

---

## Step 3: Import the Ready-Made CSV File
1. In Jira, click the **Settings gear icon (⚙️)** (top right) → **System** → **External System Import** → **CSV** *(or in newer Jira UI: **Issues** → **Import issues from CSV**)*.
2. Upload the CSV for your set:
   - **Set 1:** `Set1-Online-Grocery-Delivery/Set1_jira_import.csv`
   - **Set 2:** `Set2-Insurance-Claims-Portal/Set2_jira_import.csv`
   - **Set 3:** `Set3-Hospital-Appointment-Booking/Set3_jira_import.csv`
3. Select your target **Project** and click **Next**.
4. Map the CSV columns to Jira fields:
   - `Issue Type` → **Issue Type**
   - `Summary` → **Summary**
   - `Description` → **Description**
   - `Priority` → **Priority**
   - `Story Points` → **Story Points** (or **Story point estimate**)
   - `Epic Name` → **Epic Name**
   - `Epic Link` → **Epic Link**
   - `Labels` → **Labels**
5. Click **Begin Import**. All Epics and User Stories will appear in your **Backlog** with their Story Points and Priorities!

---

## Step 4: Start a Sprint & Record DoR / DoD
1. Go to the **Backlog** tab in your project.
2. Drag the top-priority (**Must Have / P1**) stories into **Sprint 1** and click **Start Sprint** (duration: 2 weeks; add the **Sprint Goal**).
3. **Record DoR / DoD:**
   - Open **Project Settings** → **Details** (or create a pinned **Confluence / Project Page** or a **Task** titled `Team DoR & DoD`) and paste the **Definition of Ready** and **Definition of Done** from your set's solution `.md` file.

---

## Step 5: Capture Deliverables for Submission
1. **JIRA Board Screenshot:** Open **Active Sprints / Board** (showing columns `To Do`, `In Progress`, [`In Review` for Set 2], `Done` and Epics/Stories) and take a full screenshot.
2. **JIRA Backlog / Export:** Open **Issues** (or **List** view) → click **Export** → **Export Excel CSV (all fields)** to save your board export.
3. **Documents:** Submit the corresponding solution document (`Set1_Assignment_Solution.md`, `Set2_Assignment_Solution.md`, or `Set3_Assignment_Solution.md`) — you can also export it to PDF/Word if your portal requires `.pdf` or `.docx`.
