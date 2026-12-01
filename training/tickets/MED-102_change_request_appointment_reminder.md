# Ticket MED-102: Add Follow-Up Appointment Summary & Cross-Tenant Validation

- **Type**: Change Request (Medium Priority)
- **Reported By**: Operations Lead, Sunrise Family Clinic (`tenant_id = 1`)
- **Environment**: Production (`PHP 5.6`, `MySQL 5.7`)
- **Related Files**: `public/appointments.php`

## Business Requirement
Receptionists need to see a summary bar at the top of the Appointments screen showing:
1. Total scheduled appointments for the current clinic.
2. Total projected consultation fees for scheduled appointments.
3. A quick filter for `visit_type = 'follow_up'`.

Additionally, during a recent audit, QA noted that `POST /appointments.php?action=schedule` does not verify whether the submitted `patient_id` and `doctor_id` actually belong to the logged-in `tenant_id`.

## Missing / Open Questions (For Trainee Analysis in Module 3)
- Should cancelled or `no_show` appointments be excluded from the projected fee summary?
- Should doctors only be able to view their own appointments, or all clinic appointments?
- Should this change be implemented using PDO directly or kept compatible with `db.php` until migration?
