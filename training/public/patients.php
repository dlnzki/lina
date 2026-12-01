<?php
/**
 * MedCare CRM - Patients Directory (Monolithic Legacy Page)
 * Used in:
 *  - Module 2: Request tracing from entry point -> business logic -> DB
 *  - Module 3 & 4: Ticket MED-101 (cross-tenant leak + status=='0' comparison bug)
 *  - Module 7: Extract business logic from a large PHP page into a testable service
 */

require_once dirname(__FILE__) . '/../includes/auth.php';
require_once dirname(__FILE__) . '/../classes/PatientManager.php';

require_login();

$tenant_id = current_tenant_id();
$manager   = new PatientManager($tenant_id);
$message   = '';

// Handle inline patient creation (mixed controller + validation + view)
if ($_SERVER['REQUEST_METHOD'] == 'POST' && $_POST['action'] == 'create_patient') {
    $res = $manager->createPatient($_POST);
    if (isset($res['error'])) {
        $message = 'Error: ' . $res['error'];
    } else {
        $message = 'Patient created with ID #' . $res['id'];
    }
}

// Legacy undefined index access (generates PHP 8.0 Warning)
$keyword = $_GET['q'];
$status  = $_GET['status'];

$patients = $manager->searchPatients($keyword, $status);

// Inline stats calculation (should be extracted to a service in Module 7)
$active_count  = 0;
$pending_count = 0;
foreach ($patients as $p) {
    if ($p['status'] == 'active') {
        $active_count++;
    } elseif ($p['status'] == 'pending') {
        $pending_count++;
    }
}
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Patients - <?php echo APP_NAME; ?></title>
</head>
<body>
    <h1>Patients Directory (Clinic Tenant #<?php echo $tenant_id; ?>)</h1>
    <p>
        <a href="index.php">Home</a> |
        <a href="appointments.php">Appointments</a> |
        <a href="billing.php">Billing</a> |
        <a href="reports.php">Reports</a>
    </p>

    <?php if ($message != ''): ?>
        <p><strong><?php echo htmlspecialchars($message); ?></strong></p>
    <?php endif; ?>

    <form method="get" action="patients.php">
        <input type="text" name="q" value="<?php echo htmlspecialchars($keyword); ?>" placeholder="Search name or MRN">
        <select name="status">
            <option value="">All Statuses</option>
            <option value="active" <?php if ($status == 'active') echo 'selected'; ?>>Active</option>
            <option value="pending" <?php if ($status == 'pending') echo 'selected'; ?>>Pending</option>
            <option value="inactive" <?php if ($status == 'inactive') echo 'selected'; ?>>Inactive</option>
        </select>
        <button type="submit">Search</button>
    </form>

    <p>Showing <?php echo count($patients); ?> patients (Active: <?php echo $active_count; ?>, Pending: <?php echo $pending_count; ?>)</p>

    <table border="1" cellpadding="6">
        <tr>
            <th>MRN</th>
            <th>Tenant</th>
            <th>Full Name</th>
            <th>DOB</th>
            <th>Phone</th>
            <th>Insurance</th>
            <th>Status</th>
        </tr>
        <?php foreach ($patients as $p): ?>
        <tr>
            <td><?php echo htmlspecialchars($p['mrn']); ?></td>
            <td><?php echo (int)$p['tenant_id']; ?></td>
            <td><?php echo htmlspecialchars($p['full_name']); ?></td>
            <td><?php echo htmlspecialchars($p['dob']); ?></td>
            <td><?php echo htmlspecialchars($p['phone']); ?></td>
            <td><?php echo htmlspecialchars($p['insurance_provider']); ?></td>
            <td><?php echo htmlspecialchars($p['status']); ?></td>
        </tr>
        <?php endforeach; ?>
    </table>
</body>
</html>
