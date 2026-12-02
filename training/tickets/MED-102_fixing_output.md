# MED-102 — Fix Output

**Ticket**: Add Follow-Up Appointment Summary & Cross-Tenant Validation
**Scope of this fix**: Only the **cross-tenant validation bug** (the QA audit finding). The summary bar and the `follow_up` filter are new features, so they are **not** included here. See §5.
**File changed**: `public/appointments.php` (only the `POST action=schedule` handler)
**Files reviewed, not changed**: `config/db.php`, `logs/app.log`, `docs/architecture.md`, `database/schema.sql`
**Code executed?** No. The fix has not been run and is left for manual verification.

---

## 1. Root cause analysis

### Trace
`POST /appointments.php` with `action=schedule` → `$patient_id` / `$doctor_id` are taken from `$_POST` and `(int)`-cast → one `INSERT INTO appointments` through `db_query()` in `config/db.php`.

### Bug — No tenant-ownership check on `patient_id` / `doctor_id`
The handler sets `tenant_id` from the session, but it trusts the `patient_id` and `doctor_id` sent by the client without checking them:

```php
// Note: Missing check that $patient_id and $doctor_id belong to $tenant_id!
$sql = "INSERT INTO appointments (tenant_id, patient_id, doctor_id, ...)
        VALUES ($tenant_id, $patient_id, $doctor_id, ...)";
```

The foreign keys (`fk_appt_patient`, `fk_appt_doctor` in `database/schema.sql`) only check that the IDs **exist**. They do not check that the IDs belong to the **same tenant**. So a logged-in user of Sunrise Family Clinic (`tenant_id = 1`) can post the `patient_id` of another clinic's patient (for example a `tenant_id = 2` patient), and the insert succeeds.

**Impact**
- It breaks **Multi-Tenant Isolation** (`docs/architecture.md`, Critical Boundary #1).
- It leaks PII: the listing query joins `patients p ON p.id = a.patient_id` and filters only on `a.tenant_id`. The other clinic's patient name and MRN then show up on tenant 1's Appointments screen.
- It corrupts data: tenant 1's appointment rows point to another clinic's patients or doctors.

This is the same kind of isolation failure as the one in `logs/app.log` line 4 (MED-101: a `tenant_id=2` row leaked into a `tenant_id=1` result).

---

## 2. The fix (diff)

```diff
-    // Note: Missing check that $patient_id and $doctor_id belong to $tenant_id!
-    $sql = "INSERT INTO appointments "
-         . "(tenant_id, patient_id, doctor_id, appointment_date, visit_type, status, chief_complaint, consultation_fee) "
-         . "VALUES ($tenant_id, $patient_id, $doctor_id, '$appt_date', '$visit_type', 'scheduled', '$complaint', $fee)";
-
-    if (db_query($sql)) {
-        $notice = 'Appointment scheduled.';
-    } else {
-        $notice = 'Could not schedule appointment.';
-    }
+    // MED-102 FIX: Verify that $patient_id and $doctor_id belong to $tenant_id before inserting.
+    // Both IDs are already (int)-cast, and $tenant_id comes from the session, so these queries are injection-safe.
+    $patient_ok = db_fetch_all(db_query(
+        "SELECT id FROM patients WHERE id = $patient_id AND tenant_id = $tenant_id LIMIT 1"
+    ));
+    $doctor_ok = db_fetch_all(db_query(
+        "SELECT id FROM users WHERE id = $doctor_id AND tenant_id = $tenant_id LIMIT 1"
+    ));
+
+    if (count($patient_ok) == 0 || count($doctor_ok) == 0) {
+        $notice = 'Could not schedule appointment.';
+    } else {
+        $sql = "INSERT INTO appointments "
+             . "(tenant_id, patient_id, doctor_id, appointment_date, visit_type, status, chief_complaint, consultation_fee) "
+             . "VALUES ($tenant_id, $patient_id, $doctor_id, '$appt_date', '$visit_type', 'scheduled', '$complaint', $fee)";
+
+        if (db_query($sql)) {
+            $notice = 'Appointment scheduled.';
+        } else {
+            $notice = 'Could not schedule appointment.';
+        }
+    }
```

### Design notes
- **Minimal change**: the `INSERT` statement is unchanged. It now runs only after both ownership checks pass.
- **Kept on `db.php`**: it uses the existing `db_query()` / `db_fetch_all()` wrapper, so it works on PHP 5.6. It is not moved to PDO; that is an open question for the migration.
- **Safe SQL**: `$patient_id` and `$doctor_id` are `(int)`-cast, and `$tenant_id` comes from `current_tenant_id()` (the session). Nothing from the user reaches the new queries as a string.
- **Generic error message**: a failed check shows the same `Could not schedule appointment.` as a failed insert. This way the response does not reveal whether an ID exists in another clinic (no ID enumeration across tenants).
- **No new logging**: nothing is written to `logs/app.log`, so no patient PII is logged (`docs/architecture.md`, Boundary #2).

---

## 3. What was deliberately NOT changed

| Item | Reason |
|---|---|
| Summary bar (total scheduled, projected fees) | New feature, not a bug. It also depends on open question #1 (exclude cancelled / no_show?). |
| `visit_type = 'follow_up'` quick filter | New feature, not a bug. |
| Doctor role check (`users.role = 'doctor'`) | Not part of the reported bug. A receptionist or admin user ID from the **same** tenant would still be accepted. Flagged for follow-up. |
| Listing query: `p.tenant_id` / `u.tenant_id` on the JOINs | Hardening only. With the insert fixed, new cross-tenant rows can no longer be created. Flagged for follow-up. |
| Existing bad rows already in `appointments` | Data clean-up is outside a code fix. See the audit query in §4. |
| PDO migration, CSRF, `$_POST['action']` undefined-index notice | Outside the ticket scope. |

---

## 4. Manual verification steps (not executed)

Run these as a `tenant_id = 1` user (Sunrise Family Clinic).

1. **Happy path**: schedule with a tenant 1 patient and a tenant 1 doctor. Expect `Appointment scheduled.` and the row appears in the list.
2. **Cross-tenant patient**: post a `patient_id` that belongs to `tenant_id = 2`. Expect `Could not schedule appointment.` and no new row in `appointments`.
3. **Cross-tenant doctor**: post a `doctor_id` that belongs to `tenant_id = 2`. Expect the same rejection.
4. **ID that does not exist / non-numeric** (`patient_id=99999` or `patient_id=abc` → `0`): expect the same rejection.
5. **Audit existing data** for rows that were created before the fix:
   ```sql
   SELECT a.id, a.tenant_id, p.tenant_id AS patient_tenant, u.tenant_id AS doctor_tenant
   FROM appointments a
   JOIN patients p ON p.id = a.patient_id
   JOIN users u    ON u.id = a.doctor_id
   WHERE p.tenant_id <> a.tenant_id OR u.tenant_id <> a.tenant_id;
   ```
   Expect 0 rows. Any rows returned need a data clean-up decision.

---

## 5. Open questions (still for the business, not decided by this fix)
- Should cancelled or `no_show` appointments be excluded from the projected fee summary?
- Should doctors see only their own appointments, or all clinic appointments?
- Should the change use PDO directly, or stay compatible with `db.php` until the migration? *This fix stays on `db.php`.*
- Should `doctor_id` also be required to have `role = 'doctor'` and `is_active = 1`?
