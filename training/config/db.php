<?php
/**
 * Legacy MySQL Database Abstraction (PHP 5.x mysql_* extension)
 * BLOCKING MIGRATION ISSUE: The mysql_* extension was deprecated in PHP 5.5
 * and completely removed in PHP 7.0.
 */

require_once dirname(__FILE__) . '/config.php';

$db_conn = null;

function db_connect() {
    global $db_conn;
    if ($db_conn) {
        return $db_conn;
    }

    $host = DB_HOST;
    if (defined('DB_PORT') && DB_PORT !== '' && DB_PORT !== '3306' && strpos($host, ':') === false) {
        $host .= ':' . DB_PORT;
    }

    $db_conn = @mysql_connect($host, DB_USER, DB_PASS);
    if (!$db_conn) {
        die('Database connection failed: ' . mysql_error());
    }

    if (!@mysql_select_db(DB_NAME, $db_conn)) {
        die('Could not select database: ' . mysql_error($db_conn));
    }

    mysql_query("SET NAMES 'utf8'", $db_conn);
    mysql_query("SET SESSION sql_mode = 'NO_ENGINE_SUBSTITUTION'", $db_conn);
    return $db_conn;
}

function db_query($sql) {
    $conn = db_connect();
    $result = mysql_query($sql, $conn);
    if (!$result) {
        error_log('[DB ERROR] ' . mysql_error($conn) . ' | SQL: ' . $sql);
    }
    return $result;
}

function db_fetch_all($result) {
    $rows = array();
    if (!$result) {
        return $rows;
    }
    while ($row = mysql_fetch_assoc($result)) {
        $rows[] = $row;
    }
    return $rows;
}

function db_escape($value) {
    $conn = db_connect();
    return mysql_real_escape_string($value, $conn);
}

function db_last_insert_id() {
    $conn = db_connect();
    return mysql_insert_id($conn);
}

function db_affected_rows() {
    $conn = db_connect();
    return mysql_affected_rows($conn);
}
