# MED-101 — Fix Output

**Ticket**: Patient Search Leaks Other Clinics' Patients & Ignores "Pending" Status Filter
**File changed**: `classes/PatientManager.php` (method `searchPatients()` only)
**Files reviewed, not changed**: `public/patients.php`, `config/db.php`, `logs/app.log`, `docs/architecture.md`
**Code executed?** No — the fix has not been run. It is left for manual verification.

---

## 1. Root cause analysis

### Trace
`public/patients.php` → `$manager->searchPatients($_GET['q'], $_GET['status'])` → `PatientManager::searchPatients()` builds a raw SQL string → `db_query()` in `config/db.php`.

### Bug 1 — Cross-tenant leak (operator precedence)
The keyword clause was appended without parentheses:

```sql
WHERE tenant_id = 1 AND first_name LIKE '%Chua%' OR last_name LIKE '%Chua%' OR mrn = 'Chua'
```

In SQL, `AND` binds tighter than `OR`, so MySQL evaluated it as:

```sql
WHERE (tenant_id = 1 AND first_name LIKE '%Chua%')
   OR  last_name LIKE '%Chua%'        -- no tenant check!
   OR  mrn = 'Chua'                   -- no tenant check!
```

Any patient with a matching last name or MRN came back, whatever their tenant. That is why `MRN-2001` Liam Chua (`tenant_id = 2`) showed up for Sunrise Family Clinic. `logs/app.log` line 4 confirms this:
`Search query returned 2 rows for tenant_id=1 keyword="Chua" (expected 1; tenant_id=2 row leaked)`.

This breaks the **Multi-Tenant Isolation** rule in `docs/architecture.md` §1.

### Bug 2 — Status filter ignored (loose comparison)
```php
if ($status != '' && $status != 0) {
```
On PHP 5.6, comparing a non-numeric string with an integer converts the string to `0`, so `'pending' != 0` is **FALSE**. The status clause was never added for `pending`, `active` or `inactive`, and every status was returned.
On PHP 8.x, `'pending' != 0` is **TRUE** (the int is compared as a string instead), so the same code behaves differently after the upgrade.

---

## 2. The fix (diff)

```diff
         if ($keyword != '') {
             $safe = db_escape($keyword);
-            // INTENTIONAL BUG: Missing parentheses around OR conditions -> cross-tenant leak!
-            $sql .= " AND first_name LIKE '%" . $safe . "%' OR last_name LIKE '%" . $safe . "%' OR mrn = '" . $safe . "'";
+            // MED-101 FIX: OR conditions grouped in parentheses so the tenant_id filter always applies.
+            $sql .= " AND (first_name LIKE '%" . $safe . "%' OR last_name LIKE '%" . $safe . "%' OR mrn = '" . $safe . "')";
         }

-        // INTENTIONAL PHP 8.0 COMPARISON TRAP:
-        // ...
-        if ($status != '' && $status != 0) {
+        // MED-101 FIX: Strict string comparison instead of loose ($status != 0).
+        // Legacy callers pass '' or '0' (or null when the param is missing) meaning "all statuses".
+        // Casting to string and comparing strictly behaves identically on PHP 5.6 and PHP 8.x.
+        if ((string)$status !== '' && (string)$status !== '0') {
             $sql .= " AND status = '" . db_escape($status) . "'";
         }
```

### Why `(string)$status` and not just `!==`
`public/patients.php` reads `$_GET['status']` without `isset()`, so `$status` is `null` when the param is missing. A plain `$status !== ''` would be TRUE for `null` and add `AND status = ''`, which returns zero rows. Casting first maps `null` → `''` and int `0` → `'0'`, so the legacy "all statuses" values still work.

### Resulting SQL (tenant 1, keyword "Chua", status "pending")
```sql
SELECT ... FROM patients
WHERE tenant_id = 1
  AND (first_name LIKE '%Chua%' OR last_name LIKE '%Chua%' OR mrn = 'Chua')
  AND status = 'pending'
ORDER BY last_name ASC, first_name ASC
```

---

## 3. Expected behaviour after the fix (to verify manually)

| Request (as `tenant_id = 1`) | Expected result | Covers |
|---|---|---|
| `?q=Chua` | Only `MRN-1001` Daniel Chua (1 row) | AC 1 |
| `?status=pending` | Only `MRN-1003` Raymond Koh | AC 2 |
| `?status=` | All statuses for tenant 1 | Expected #3 |
| `?status=0` | All statuses for tenant 1 | Expected #3 |
| no `status` param | All statuses for tenant 1 | Legacy behaviour kept |
| `?q=MRN-2001` | 0 rows (belongs to tenant 2) | Isolation |

Status-condition truth table (the same on PHP 5.6 and 8.3, AC 3):

| `$status` | `(string)$status` | Filter applied? |
|---|---|---|
| `null` | `''` | No |
| `''` | `''` | No |
| `'0'` | `'0'` | No |
| `0` (int) | `'0'` | No |
| `'pending'` | `'pending'` | Yes |
| `'active'` | `'active'` | Yes |

---

## 4. Scope notes (not changed on purpose)

As instructed, this is a bug fix only, with no new logic. The issues below were seen but are **outside MED-101** and were left as they are:

- **Regression tests (AC 4)**: no test files were added, because the instructions ruled out new code and running anything. Suggested cases are the rows in the table in §3.
- `public/patients.php` lines 30–31: undefined-index access on `$_GET['q']` / `$_GET['status']` (a warning on PHP 8). The fix above already handles the resulting `null`.
- PHP 8 migration blockers in `PatientManager.php`: PHP 4-style constructor, `var`, dynamic property `$this->last_query`, and `each()`. In `config/db.php`: the `mysql_*` extension.
- SQL is still built by string concatenation with `db_escape()`. Moving to prepared statements is recommended as a follow-up.
- `createPatient()` logs the full payload, including `national_id` (PII hazard; `logs/app.log` line 3). This breaks `docs/architecture.md` §2 and should get its own ticket.
