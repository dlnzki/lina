# Exercise 08 — Database Access and Behaviour Preservation (Module 8)

**Estimated Time:** 50 minutes  
**Target Ticket:** `tickets/MED-103_bug_billing_discount_calculation.md`  
**Target Files:** `migrated/classes/BillingManager.php`, `migrated/public/billing.php`  
**Target DB:** `medcare_php8_XX` (`traineeXX`)

---

## Goal
Refactor `BillingManager` into a strict-typed, transactional **PDO** service (`MedCare\Service\BillingService`) that fixes the `MED-103` payment deadlock/orphan bug, blocks invalid/overpayment inputs, eliminates raw card logging (PCI DSS), and preserves expected database behaviour.

---

## Tasks

### Task 1: Build `MedCare\Database\ConnectionFactory`
Create `migrated/src/Database/ConnectionFactory.php` returning a configured `PDO` instance from `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASS`, `DB_NAME`:
* `PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION`
* `PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC`
* `PDO::ATTR_EMULATE_PREPARES => false`
* DSN charset `utf8mb4`

---

### Task 2: Refactor `BillingManager::recordPayment()` into `MedCare\Service\BillingService`
Read `tickets/MED-103_bug_billing_discount_calculation.md` and `classes/BillingManager.php`, then prompt Claude Code to create `migrated/src/Service/BillingService.php` (injected with `PDO`):
1. **`listInvoices(int $tenantId, ?string $status = null): array`** — PDO prepared statements scoped to `tenant_id`, replacing `create_function()` with a PHP 8.3 `<=>` closure.
2. **`recordPayment(int $tenantId, int $invoiceId, float $amount, string $paymentMethod, int $recordedBy, string $cardLast4 = ''): array`**:
   * Reject `$amount <= 0` (`InvalidArgumentException`).
   * Wrap `SELECT ... FOR UPDATE` + `INSERT INTO payments` + `UPDATE invoices` + `INSERT INTO audit_logs` inside `$pdo->beginTransaction()` / `commit()` / `rollBack()`.
   * Reject missing, `'void'`, or already-`'paid'` invoices, and reject overpayments (`$amount > remaining balance`).
   * **PCI DSS:** Sanitise `$cardLast4` to at most 4 digits and **never** log raw card numbers.
3. **Preserve Ambiguous Tax Math:** Do **not** alter `calculate_invoice_total()` tax order in `helpers.php` silently — document the open Finance question in your notes.
4. Update `migrated/public/billing.php` to use `ConnectionFactory` + `BillingService` with zero PHP 8.3 warnings.

---

### Task 3: Verify Transactions & Rollbacks with Integration Tests
Create `migrated/tests/Integration/BillingServiceTest.php` running against `medcare_php8_XX` (`traineeXX`):
1. Paying the remaining balance on a `'partial'` invoice updates `invoices.status` to `'paid'` and inserts a `payments` row.
2. Submitting `0.00`, `-25.00`, or an amount exceeding `total_due - amount_paid` throws an exception and writes **0** rows.
3. **Rollback Test:** Trigger a failure mid-transaction (e.g., an invalid foreign key on step 2/3) and verify that `payments`, `invoices`, **and** `audit_logs` all roll back cleanly (note why `medcare_php8_XX` uses `InnoDB` on `audit_logs` instead of `MyISAM`).
4. Verify no raw 16-digit card number appears in `logs/app.log`.

Run PHPUnit:
```powershell
$env:DB_HOST = "127.0.0.1"
$env:DB_USER = "trainee01"
$env:DB_PASS = "Trainee01#Med"
$env:DB_NAME = "medcare_php8_01"
.\migrated\vendor\bin\phpunit --testdox .\migrated\tests\Integration\BillingServiceTest.php
```

---

## Bonus Challenge (Expert Track)
Test what happens to PHP variable types (`is_int($row['tenant_id'])` vs `is_string(...)`) when `PDO::ATTR_EMULATE_PREPARES` is `false` vs `true`, and test `PDOStatement::rowCount()` when updating an invoice to its identical existing status.
