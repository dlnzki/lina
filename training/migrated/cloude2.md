# PCI DSS / PII Audit — Sensitive Data Write Points

> **Documentation only.** No source files were changed by this review.
> Audit date: 2026-12-01
> Scope: `includes/helpers.php`, `classes/PatientManager.php`, `classes/BillingManager.php`, `logs/app.log`
> (with supporting references to `config/config.php` and `config/db.php` where they feed the log)

All values quoted below from `app.log` are **masked** in this document on purpose (see Rule 1).

---

## 1. Summary

| # | Severity | Location | What leaks | Destination |
|---|----------|----------|-----------|-------------|
| 1 | 🔴 Critical | `helpers.php:88-92` `log_crm_event()` | Any context array, unfiltered | `logs/app.log` (plain text) |
| 2 | 🔴 Critical | `BillingManager.php:88-94` `recordPayment()` | Raw `card_number` (PAN) as `card_input` | `logs/app.log` |
| 3 | 🔴 Critical | `PatientManager.php:104-105` `createPatient()` | Full `$data` payload: `national_id`, DOB, phone, email, address, insurance policy no. | `logs/app.log` |
| 4 | 🔴 Critical | `logs/app.log:1` | Card value logged (`TEST-4111-****-****-****`) | On disk, already written |
| 5 | 🔴 Critical | `logs/app.log:3` | `national_id` (`S70*****C`), name, MRN, phone | On disk, already written |
| 6 | 🟠 High | `helpers.php:74-81` `encrypt_note_legacy()` | Clinical notes "encrypted" with a hard-coded key + static IV, or **base64 only** if mcrypt is missing (always on PHP ≥ 7.2) | Database (`patient notes`) |
| 7 | 🟠 High | `config/db.php:41` `db_query()` → `error_log()` | Full SQL text on failure, which includes interpolated patient / payment values | PHP error log; seen in `app.log:5` |
| 8 | 🟠 High | `PatientManager.php:31-39` `searchPatients()` | Cross-tenant leak (MED-101) — other clinics' patient rows returned | HTTP response / UI |
| 9 | 🟡 Medium | `logs/app.log:4` | Search keyword (a patient surname) + tenant IDs | On disk |
| 10 | 🟡 Medium | `BillingManager.php:72-73` | `payments` table has no masked-card column; card data is only kept in the log, i.e. the log becomes the de facto card store | Log |
| 11 | 🟡 Medium | `config/config.php:8, 22` | `display_errors=1` (SQL/PII can echo to the browser); static `LEGACY_CRYPTO_KEY` in source | Browser / Git repo |

---

## 2. Detailed findings

### 2.1 `includes/helpers.php`

#### 🔴 F1 — `log_crm_event()` writes raw context (lines 88-92)
```php
function log_crm_event($level, $message, $context = array()) {
    $line = sprintf("[%s] [%s] %s %s\n", $timestamp, strtoupper($level), $message, json_encode($context));
    @file_put_contents(LOG_FILE, $line, FILE_APPEND);   // ⚠ no redaction, no allow-list
}
```
- **Root cause of every log leak.** Whatever the caller passes is `json_encode`d verbatim.
- No redaction of `national_id`, `card_number` / `card_input`, `dob`, `address`, `email`, `phone`, `insurance_policy_no`, `notes`.
- `@` suppresses write errors, so failures are silent.
- `LOG_FILE` = `training/logs/app.log` (inside the project tree → easily committed, zipped, or pasted).
- **PCI DSS 3.3 / 3.4** (PAN must not be stored unmasked) and **PDPA / HIPAA-style** minimum-necessary violations.

#### 🟠 F6 — `encrypt_note_legacy()` (lines 74-81)
```php
$iv = substr(md5(LEGACY_CRYPTO_KEY), 0, 16);        // ⚠ static, predictable IV
mcrypt_encrypt(..., LEGACY_CRYPTO_KEY, ...)          // ⚠ hard-coded key from config.php:22
return base64_encode($plaintext);                    // ⚠ fallback = NO encryption
```
- `mcrypt` does not exist on PHP ≥ 7.2, so in the target runtime **every clinical note is stored as plain base64** (trivially reversible).
- Key `LEGACY_CRYPTO_KEY` is committed in `config/config.php:22`.

#### ℹ `sanitize_input()` (lines 12-17)
- Not a write point, but note: it only trims; it is **not** a security control. Don't treat values that passed through it as safe to log.

---

### 2.2 `classes/PatientManager.php`

#### 🔴 F3 — `createPatient()` logs the entire input payload (line 105)
```php
log_crm_event('info', 'Patient created', array('patient_id' => $new_id, 'payload' => $data));
```
`$data` is the raw form submission and contains:

| Field | Classification |
|-------|----------------|
| `national_id` | **Government ID — highly sensitive PII** |
| `first_name`, `last_name` | PII |
| `dob` | PII |
| `phone`, `email`, `address` | PII / contact |
| `insurance_provider`, `insurance_policy_no` | PHI / financial |
| `mrn` | PHI identifier |

Should log only `patient_id`, `tenant_id`, and the acting user.

#### 🟠 F8 — `searchPatients()` cross-tenant disclosure (lines 35-39, MED-101)
```php
$sql .= " AND first_name LIKE '%..%' OR last_name LIKE '%..%' OR mrn = '..'";  // ⚠ missing ( )
```
- `OR` binds looser than `AND`, so rows from **any tenant** matching `last_name` or `mrn` are returned.
- Result is a PII disclosure to the wrong clinic (confirmed by `app.log:4`).
- Also: `$this->last_query` (line 52) keeps the full SQL — including the search keyword — on the object; harmless today but a risk if the object is ever dumped/serialized/logged.

#### ℹ Data at rest (line 98-100)
- `national_id` and `insurance_policy_no` are inserted into `patients` in plain text. Not a log issue, but flag for column-level encryption/tokenisation during migration.

---

### 2.3 `classes/BillingManager.php`

#### 🔴 F2 — `recordPayment()` logs the raw card number (lines 88-94)
```php
log_crm_event('info', 'Payment recorded', array(
    'invoice_id' => $invoice_id,
    'amount'     => $amount,
    'method'     => $payment_method,
    'card_input' => $card_number          // ⚠ PAN written to disk in clear text
));
```
- Direct **PCI DSS Req. 3.3/3.4** violation: a PAN must never be written to logs; at most first-6/last-4 masked.
- `$card_number` is accepted as a method argument but never validated, tokenised, or masked.
- The log line is written **even if the invoice UPDATE (line 86) failed**, because there is no transaction and the result of `db_query($update_sql)` is ignored.

#### 🟠 F7 — Failed SQL is logged with values (via `config/db.php:41`)
- `recordPayment()` builds SQL with interpolated amounts/IDs; on failure `db_query()` writes the full statement to the error log.
- For `createPatient()` the failing INSERT would contain **national_id, address, phone, email** in clear text.
- Evidence: `app.log:5` contains a full `UPDATE invoices ...` statement.

---

### 2.4 `logs/app.log` (data already on disk)

| Line | Event | Sensitive content (masked here) | Issue |
|------|-------|-------------------------------|-------|
| 1 | Payment recorded | `card_input: "TEST-4111-****-****-****"` | Card value stored; even test PANs must not appear in shared logs |
| 2 | Payment recorded | `card_input: ""` | Field exists for cash payments → proves card field is always logged |
| 3 | Patient created | `national_id: "S70*****C"`, full name, MRN, phone `+65-****-**03` | Government ID + contact PII in clear text |
| 4 | WARN search | keyword = patient surname, tenant IDs 1 & 2 | Records a confirmed cross-tenant leak and a patient name |
| 5 | DB ERROR | Full SQL with invoice id, amount, tenant | SQL echoed to log; would include PII for patient queries |

**Action:** treat `app.log` as contaminated. It must be purged/rotated after code is fixed, and must not be committed, attached to tickets, or pasted into AI tools as-is. Add `logs/*.log` to `.gitignore`.

---

## 3. Rules the team must follow before sharing logs or fixtures

### Rule 1 — Redact before it leaves your machine
Never share a raw log, DB dump, or fixture (with teammates, tickets, chat, or AI assistants such as Claude). First mask or remove every sensitive field:
- **Card data (PAN):** never share; at most `first6****last4`. CVV / expiry: always remove.
- **national_id / NRIC / passport:** replace with `S*******X` or a synthetic placeholder.
- **Names, DOB, phone, email, address, MRN, insurance policy no., clinical notes:** replace with synthetic values or `[REDACTED]`.
- **SQL statements in error logs:** strip literal values (`... WHERE id = ? AND tenant_id = ?`).

This applies even to "test" data — reviewers cannot tell test values from real ones.

### Rule 2 — Fixtures must be 100 % synthetic and clearly marked
- Seed files, unit-test fixtures and sample logs must be generated, never copied from production or staging.
- Use obviously fake identifiers (e.g. `MRN-TEST-0001`, `S0000000Z`, official test PANs only such as `4111 1111 1111 1111`, emails on `@example.com`, phone `+65-0000-0000`).
- Every fixture file starts with a header comment: `SYNTHETIC DATA — NO REAL PII`.
- Fixtures must cover **at least two tenants** so cross-tenant leaks (MED-101) are detectable, but contain no real clinic names.

### Rule 3 — Log by allow-list, and verify before sharing
- Code may log only approved, non-sensitive fields: IDs (`patient_id`, `invoice_id`, `tenant_id`, `user_id`), event name, amount, payment method, reference no., timestamps. Never `$data`, `$_POST`, `$_REQUEST`, or full SQL.
- `log_crm_event()` must apply a central redaction/allow-list filter before writing (fix to be tracked separately; not changed in this documentation task).
- Before sharing any log or fixture, run a quick scan and confirm **zero hits**:
  ```bash
  grep -nEi 'national_id|card|pan|cvv|nric|dob|address|policy_no|[0-9]{13,19}|[STFG][0-9]{7}[A-Z]' <file>
  ```
  Any hit = do not share until redacted. Log files (`logs/*.log`) are never committed to Git.

---

## 4. Recommended follow-ups (out of scope for this document)
1. Refactor `log_crm_event()` with a redaction allow-list (Module 2).
2. Remove `card_number` parameter from `recordPayment()` / log only masked last-4 or a gateway token (MED-103).
3. Log only `patient_id` in `createPatient()`.
4. Change `db_query()` error logging to omit SQL literal values; disable `display_errors` outside dev.
5. Replace `encrypt_note_legacy()` with `openssl_encrypt` (AES-256-GCM, random IV, key from env/secret store).
6. Fix MED-101 parentheses in `searchPatients()`.
7. Purge existing `logs/app.log` and add `logs/` to `.gitignore`.
