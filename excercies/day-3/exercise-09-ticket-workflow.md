# Exercise 09 — Building an AI-Assisted Ticket Workflow (Module 9)

**Estimated Time:** 55 minutes  
**Target Ticket:** `legacy-project/training/tickets/MED-104_maintenance_reports_export.md`  
**Supporting Files:** `logs/php_errors.log`, `public/reports.php`, `includes/helpers.php`

---

## Goal
Design a repeatable, team-wide AI ticket-analysis workflow starting from sanitised ticket exports, and apply it to produce an **evidence-based technical recommendation** for `MED-104`.

---

## Tasks

### Task 1: Define Context & Human-Gate Rules
Create `migrated/docs/ai-ticket-workflow.md` containing:
1. A **Stage Context Matrix** specifying what Claude receives (and what is **forbidden**) at each stage:
   * Triage
   * Technical Analysis
   * Implementation
   * Review & PR
2. A **Reusable Prompt Template** enforcing:
   * Sanitised ticket/log inputs (no PII, PAN, or secrets)
   * `file:line` citations for every claim
   * Separation of **Confirmed Evidence**, **Hypotheses**, and **Missing Information**
   * Explicit **Human Decision Required** section (who approves priority, open questions, and option choice)
3. A short note explaining how an **approved issue-tracker integration** (e.g., Jira or GitHub Issues) could extend this workflow later while keeping humans in charge of acceptance and merges.

---

### Task 2: Produce an Evidence-Based Recommendation for `MED-104`
Using your new template in `migrated/docs/ai-ticket-workflow.md`, run Claude against `tickets/MED-104_maintenance_reports_export.md`, `logs/php_errors.log`, `public/reports.php`, and `includes/helpers.php` (read-only).

Your recommendation must include:
* **Ticket Summary & Business Impact**
* **Confirmed Evidence** (`file:line` + log line citations)
* **Missing Information / Clarification Questions** (e.g., date validation rules, CSV formula-injection policy)
* **Option A (Minimal Compatibility Fix)** vs. **Option B (Service Extraction)**
* **Impact & Regression Assessment**
* **Acceptance Test Plan**
* **Human Decision Required**

---

## Bonus Challenge (Expert Track)
Write a reusable log-sanitisation checklist (or small regex scrubber script) that strips national IDs, emails, and 16-digit card numbers from log exports before feeding them to any AI assistant.
