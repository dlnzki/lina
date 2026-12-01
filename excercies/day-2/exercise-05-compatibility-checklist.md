# Exercise 05 — Compatibility Changes and Migration Strategy (Module 5)

**Estimated Time:** 55 minutes  
**Target Legacy Files:** `legacy-project/training/public/reports.php`, `includes/helpers.php`, `composer.json`

---

## Goal
Build a complete, categorised **PHP 8.3 Migration Checklist** from `public/reports.php` (and its dependencies), clearly separating **mandatory PHP 8.3 compatibility fixes**, **behaviour-preservation traps**, and **optional structural redesign**.

---

## Tasks

### Task 1: Manual Pre-Scan of `public/reports.php`
Read `legacy-project/training/public/reports.php` from top to bottom *before* prompting Claude.  
Note every construct you suspect will fail, warn, or change behaviour on PHP 8.3 — pay special attention to:
* Loop constructs and sorting callbacks
* `switch` control flow
* Function parameter order (including anything called from `includes/helpers.php`)
* Superglobal array access
* Database queries

---

### Task 2: Prompt Claude AI for a 3-Category Migration Checklist
Run this prompt against `legacy-project/training/`:

> **Prompt (Read-Only Audit):**
> Inspect `legacy-project/training/public/reports.php`, `legacy-project/training/includes/helpers.php`, and `legacy-project/training/composer.json`.
>
> Build a **PHP 8.3 Migration Checklist** split into 3 sections:
> 1. **Mandatory Compatibility Fixes** (fatal errors, `TypeError`s, warnings, and deprecations on PHP 8.3).
> 2. **Behaviour-Preservation Checks** (control-flow, sorting, or comparison nuances that could silently change outputs between PHP 5.6 and PHP 8.3).
> 3. **Optional Modernisation Backlog** (structural improvements deferred until Module 7).
>
> Also list every dependency/extension constraint in `composer.json` that must change for PHP 8.3. Cite exact `file:line` for every entry. Do not edit files.

---

### Task 3: Cross-Check Claude's Audit
Compare your manual notes from Task 1 against Claude's list:
1. Did Claude catch **every** PHP 7.x and 8.x issue inside `public/reports.php` (including helper functions it calls)?
2. Did Claude spot any subtle control-flow or numeric-comparison issues that won't throw a fatal error but could corrupt report totals or sort order?
3. Did Claude cleanly separate **compatibility fixes** from **service-class refactoring**?

---

## Migration Checklist Worksheet (Complete & Save)

| Item # | `file:line` | Legacy Code Pattern | PHP 7/8 Impact (Fatal / Warning / Behaviour) | Category (Mandatory / Guard / Optional) | Planned Fix |
| --- | --- | --- | --- | --- | --- |
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |
| 6 | | | | | |
| 7 | | | | | |
| 8 | | | | | |

---

## Bonus Challenge (Expert Track)
Extend your checklist to cover `public/appointments.php`, `public/billing.php`, `public/index.php`, and `includes/auth.php`. Propose a **Migration Sequencing Order** explaining which files must migrate first and why.
