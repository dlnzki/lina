<?php
/**
 * MedCare CRM - Appointments Page (PHP 5.6)
 * Used in Module 3 Change Request (MED-102): Follow-up scheduling & consultation fee summary.
 */

require_once dirname(__FILE__) . '/../includes/auth.php';
require_once dirname(__FILE__) . '/../config/db.php';
require_once dirname(__FILE__) . '/../includes/helpers.php';

require_login();
$tenant_id = current_tenant_id();
$notice    = '';

if ($_SERVER['REQUEST_METHOD'] == 'POST' && $_POST['action'] == 'schedule') {
    $patient_id  = (int)$_POST['patient_id'];
    $doctor_id   = (int)$_POST['doctor_id'];
    $appt_date   = db_escape($_POST['appointment_date']);
    $visit_type  = db_escape($_POST['visit_type']);
    $complaint   = db_escape(sanitize_input($_POST['chief_complaint']));
    $fee         = (float)$_POST['consultation_fee'];

    // MED-102 FIX: Verify that $patient_id and $doctor_id belong to $tenant_id before inserting.
    // Both IDs are already (int)-cast, and $tenant_id comes from the session, so these queries are injection-safe.
    $patient_ok = db_fetch_all(db_query(
        "SELECT id FROM patients WHERE id = $patient_id AND tenant_id = $tenant_id LIMIT 1"
    ));
    $doctor_ok = db_fetch_all(db_query(
        "SELECT id FROM users WHERE id = $doctor_id AND tenant_id = $tenant_id LIMIT 1"
    ));

    if (count($patient_ok) == 0 || count($doctor_ok) == 0) {
        $notice = 'Could not schedule appointment.';
    } else {
        $sql = "INSERT INTO appointments "
             . "(tenant_id, patient_id, doctor_id, appointment_date, visit_type, status, chief_complaint, consultation_fee) "
             . "VALUES ($tenant_id, $patient_id, $doctor_id, '$appt_date', '$visit_type', 'scheduled', '$complaint', $fee)";

        if (db_query($sql)) {
            $notice = 'Appointment scheduled.';
        } else {
            $notice = 'Could not schedule appointment.';
        }
    }
}

$filter_status = isset($_GET['status']) ? db_escape($_GET['status']) : '';
$sql = "SELECT a.*, p.mrn, p.first_name, p.last_name, u.full_name AS doctor_name "
     . "FROM appointments a "
     . "JOIN patients p ON p.id = a.patient_id "
     . "JOIN users u ON u.id = a.doctor_id "
     . "WHERE a.tenant_id = $tenant_id";

if ($filter_status != '') {
    $sql .= " AND a.status = '$filter_status'";
}
$sql .= " ORDER BY a.appointment_date DESC";

$appointments = db_fetch_all(db_query($sql));
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Appointments - <?php echo APP_NAME; ?></title>
</head>
<body>
    <h1>Appointments (Clinic Tenant #<?php echo $tenant_id; ?>)</h1>
    <p><a href="index.php">Home</a> | <a href="patients.php">Patients</a> | <a href="billing.php">Billing</a> | <a href="reports.php">Reports</a></p>

    <?php if ($notice != ''): ?>
        <p><strong><?php echo htmlspecialchars($notice); ?></strong></p>
    <?php endif; ?>

    <table border="1" cellpadding="6">
        <tr>
            <th>Date</th>
            <th>MRN</th>
            <th>Patient</th>
            <th>Doctor</th>
            <th>Type</th>
            <th>Fee</th>
            <th>Status</th>
        </tr>
        <?php foreach ($appointments as $a): ?>
        <tr>
            <td><?php echo htmlspecialchars($a['appointment_date']); ?></td>
            <td><?php echo htmlspecialchars($a['mrn']); ?></td>
            <td><?php echo htmlspecialchars($a['first_name'] . ' ' . $a['last_name']); ?></td>
            <td><?php echo htmlspecialchars($a['doctor_name']); ?></td>
            <td><?php echo htmlspecialchars($a['visit_type']); ?></td>
            <td>$<?php echo number_format($a['consultation_fee'], 2); ?></td>
            <td><?php echo htmlspecialchars($a['status']); ?></td>
        </tr>
        <?php endforeach; ?>
    </table>
</body>
</html>
