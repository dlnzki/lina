<?php
/**
 * MedCare CRM - Entry Point & Login / Dashboard (PHP 5.6)
 */

require_once dirname(__FILE__) . '/../config/config.php';
require_once dirname(__FILE__) . '/../includes/auth.php';

$error = '';

if (isset($_GET['action']) && $_GET['action'] == 'logout') {
    session_destroy();
    header('Location: index.php');
    exit;
}

if ($_SERVER['REQUEST_METHOD'] == 'POST' && isset($_POST['username'])) {
    if (authenticate_user($_POST['username'], $_POST['password'])) {
        header('Location: patients.php');
        exit;
    } else {
        $error = 'Invalid clinic credentials.';
    }
}
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title><?php echo APP_NAME; ?> - Login</title>
</head>
<body>
    <h1><?php echo APP_NAME; ?> (v<?php echo APP_VERSION; ?>)</h1>
    <?php if ($error != ''): ?>
        <p style="color:red;"><?php echo htmlspecialchars($error); ?></p>
    <?php endif; ?>

    <?php if (current_user_id() > 0): ?>
        <p>Logged in as <strong><?php echo htmlspecialchars($_SESSION['full_name']); ?></strong> (Tenant #<?php echo current_tenant_id(); ?>)</p>
        <ul>
            <li><a href="patients.php">Patients Directory</a></li>
            <li><a href="appointments.php">Appointments</a></li>
            <li><a href="billing.php">Billing &amp; Invoices</a></li>
            <li><a href="reports.php">Clinic Reports</a></li>
            <li><a href="index.php?action=logout">Logout</a></li>
        </ul>
    <?php else: ?>
        <form method="post" action="index.php">
            <label>Username: <input type="text" name="username" value="admin_sunrise"></label><br>
            <label>Password: <input type="password" name="password" value="password123"></label><br>
            <button type="submit">Sign In</button>
        </form>
    <?php endif; ?>
</body>
</html>
