<?php
/**
 * Legacy Authentication & Multi-Tenant Session Helpers (PHP 5.6)
 */

if (!isset($_SESSION)) {
    session_start();
}

require_once dirname(__FILE__) . '/../config/db.php';

function authenticate_user($username, $password) {
    // Legacy vulnerability: MD5 without salt + string concatenation
    $escaped_user = db_escape($username);
    $password_md5 = md5($password);

    $sql = "SELECT id, tenant_id, username, full_name, role, email "
         . "FROM users "
         . "WHERE username = '" . $escaped_user . "' "
         . "AND password_hash = '" . $password_md5 . "' "
         . "AND is_active = 1 LIMIT 1";

    $res = db_query($sql);
    if ($res && mysql_num_rows($res) == 1) {
        $user = mysql_fetch_assoc($res);
        $_SESSION['user_id']   = $user['id'];
        $_SESSION['tenant_id'] = $user['tenant_id'];
        $_SESSION['username']  = $user['username'];
        $_SESSION['full_name'] = $user['full_name'];
        $_SESSION['role']      = $user['role'];

        db_query("UPDATE users SET last_login = NOW() WHERE id = " . (int)$user['id']);
        return true;
    }
    return false;
}

function require_login() {
    if (!isset($_SESSION['user_id']) || !isset($_SESSION['tenant_id'])) {
        header('Location: index.php');
        exit;
    }
}

function current_tenant_id() {
    return isset($_SESSION['tenant_id']) ? (int)$_SESSION['tenant_id'] : 0;
}

function current_user_id() {
    return isset($_SESSION['user_id']) ? (int)$_SESSION['user_id'] : 0;
}

function current_user_role() {
    return isset($_SESSION['role']) ? $_SESSION['role'] : '';
}
