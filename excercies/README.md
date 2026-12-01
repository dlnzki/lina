# MedCare CRM — Trainee Hands-On Practice Workbook

Welcome to the **PHP 8 Migration & Software Modernisation with Claude AI** practical labs.  
Each exercise below is designed for **self-paced practice right after your instructor teaches the corresponding module**.

---

## Your Assigned Lab Environment (Do Not Use `root`)

Check `../training/database/trainees_credentials.csv` (or ask your instructor) for your seat number **`01`–`20`**:

| Setting | Legacy Runtime (PHP 5.6) | Target Runtime (PHP 8.3) |
| --- | --- | --- |
| **Workspace Folder** | `../training/` *(read-only reference)* | `../../migrated/` *(your migration workspace)* |
| **DB User** | `traineeXX` | `traineeXX` |
| **DB Password** | `TraineeXX#Med` | `TraineeXX#Med` |
| **Database Name** | `medcare_legacy_XX` | `medcare_php8_XX` |

> **Demo App Logins** (`password123`):
> - Clinic 1 (*Sunrise Family Clinic*, `tenant_id = 1`): `admin_sunrise`, `dr_lim`, `rec_maya`
> - Clinic 2 (*Harborview Medical Centre*, `tenant_id = 2`): `admin_harbor`, `dr_patel`

---

## Non-Negotiable Ground Rules
1. **PCI DSS & PII Safety:** Never paste raw credit card numbers, real national IDs, or unredacted production data into AI prompts, chat logs, or application logs.
2. **Evidence First:** Always cite exact `file:line` references, separate confirmed findings from guesses, and **never** claim tests passed without running them and inspecting the real CLI output.
3. **Keep Fixes Focused:** Separate PHP 8.3 compatibility fixes from structural refactoring.

---

## Exercise Index

### Day 1 — Legacy Products & Claude Fundamentals
1. [Exercise 01: Product Discovery & Migration Readiness](day-1/exercise-01-discovery-inventory.md)
2. [Exercise 02: Claude for PHP Code Understanding](day-1/exercise-02-claude-code-understanding.md)
3. [Exercise 03: AI-Assisted Ticket Analysis](day-1/exercise-03-ticket-analysis.md)
4. [Exercise 04: Establishing a Reliable Baseline & First Migration](day-1/exercise-04-baseline-and-first-migration.md)

### Day 2 — PHP Migration & Targeted Modernisation
5. [Exercise 05: Compatibility Changes & Migration Strategy](day-2/exercise-05-compatibility-checklist.md)
6. [Exercise 06: AI-Assisted Migration Workshop](day-2/exercise-06-ai-migration-workshop.md)
7. [Exercise 07: Modernising Application Structure](day-2/exercise-07-modernising-structure.md)
8. [Exercise 08: Database Access & Behaviour Preservation](day-2/exercise-08-database-transactions.md)

### Day 3 — Ticket Workflow, Quality & Migration Planning
9. [Exercise 09: Building an AI-Assisted Ticket Workflow](day-3/exercise-09-ticket-workflow.md)
10. [Exercise 10: Testing & Reviewing AI-Generated Changes](day-3/exercise-10-review-flawed-ai-patch.md)
11. [Exercise 11: Capstone — Modernise a Ticket-Driven Feature (90 Mins)](day-3/exercise-11-capstone-challenge.md)
12. [Exercise 12: Demonstration & Product Migration Roadmaps](day-3/exercise-12-demo-and-roadmaps.md)
