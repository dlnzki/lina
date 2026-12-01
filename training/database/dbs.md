# MedCare CRM — Provisioned Trainee Databases & Credentials

Provisioned in Docker container `1088629632fe` (`mariadb`, MariaDB `12.0.2-MariaDB-ubu2404`) without modifying any existing databases or users.

## Remote Connection Settings

| Setting | Value |
| --- | --- |
| **Remote Host (Public IP)** | `13.126.57.110` |
| **Private / VPC IP** | `172.31.16.46` |
| **Port** | `3306` |
| **Allowed Client Host** | `%` (any remote PC) |
| **Auth Plugin** | `mysql_native_password` (PHP 5.6 `mysql_connect()` & PHP 8.x PDO compatible) |
| **Legacy DB Charset / Collation** | `utf8` / `utf8_general_ci` (`MyISAM` on `audit_logs`, `'0000-00-00'` default DOB, MD5 seed passwords) |
| **PHP 8.x DB Charset / Collation** | `utf8mb4` / `utf8mb4_unicode_ci` (`InnoDB` on all tables, `NULL` default DOB, bcrypt seed passwords) |
| **Server Handshake Collation** | `utf8mb4_general_ci` (ID `45`, set dynamically via `SET GLOBAL collation_server = 'utf8mb4_general_ci'` so PHP 5.6 `mysqlnd` can connect) |

> **Notes for Remote PC Access & Persistence:**
> - Container port `0.0.0.0:3306->3306/tcp` is published and local `ufw` is inactive. Ensure the cloud/AWS Security Group allows inbound TCP port `3306` from the trainee PCs' IPs.
> - `SET GLOBAL collation_server = 'utf8mb4_general_ci'` is applied in the running container without restarting it. If the `mariadb` container is recreated or restarted later, re-run `SET GLOBAL collation_server = 'utf8mb4_general_ci';` (or add `--collation-server=utf8mb4_general_ci`) for PHP 5.6 compatibility.

## Trainee Users, Passwords & Databases (20 Users, 40 Databases)

Each user has `ALL PRIVILEGES` **only** on their assigned `medcare_legacy_XX` and `medcare_php8_XX` databases and cannot access other trainees' databases or pre-existing databases on the server.

| # | Username | Password | Legacy DB (PHP 5.6) | PHP 8.x DB |
| --- | --- | --- | --- | --- |
| 01 | `trainee01` | `Trainee01#Med` | `medcare_legacy_01` | `medcare_php8_01` |
| 02 | `trainee02` | `Trainee02#Med` | `medcare_legacy_02` | `medcare_php8_02` |
| 03 | `trainee03` | `Trainee03#Med` | `medcare_legacy_03` | `medcare_php8_03` |
| 04 | `trainee04` | `Trainee04#Med` | `medcare_legacy_04` | `medcare_php8_04` |
| 05 | `trainee05` | `Trainee05#Med` | `medcare_legacy_05` | `medcare_php8_05` |
| 06 | `trainee06` | `Trainee06#Med` | `medcare_legacy_06` | `medcare_php8_06` |
| 07 | `trainee07` | `Trainee07#Med` | `medcare_legacy_07` | `medcare_php8_07` |
| 08 | `trainee08` | `Trainee08#Med` | `medcare_legacy_08` | `medcare_php8_08` |
| 09 | `trainee09` | `Trainee09#Med` | `medcare_legacy_09` | `medcare_php8_09` |
| 10 | `trainee10` | `Trainee10#Med` | `medcare_legacy_10` | `medcare_php8_10` |
| 11 | `trainee11` | `Trainee11#Med` | `medcare_legacy_11` | `medcare_php8_11` |
| 12 | `trainee12` | `Trainee12#Med` | `medcare_legacy_12` | `medcare_php8_12` |
| 13 | `trainee13` | `Trainee13#Med` | `medcare_legacy_13` | `medcare_php8_13` |
| 14 | `trainee14` | `Trainee14#Med` | `medcare_legacy_14` | `medcare_php8_14` |
| 15 | `trainee15` | `Trainee15#Med` | `medcare_legacy_15` | `medcare_php8_15` |
| 16 | `trainee16` | `Trainee16#Med` | `medcare_legacy_16` | `medcare_php8_16` |
| 17 | `trainee17` | `Trainee17#Med` | `medcare_legacy_17` | `medcare_php8_17` |
| 18 | `trainee18` | `Trainee18#Med` | `medcare_legacy_18` | `medcare_php8_18` |
| 19 | `trainee19` | `Trainee19#Med` | `medcare_legacy_19` | `medcare_php8_19` |
| 20 | `trainee20` | `Trainee20#Med` | `medcare_legacy_20` | `medcare_php8_20` |

## Example Environment Configuration (Remote PC)

### Legacy PHP 5.6 App
```env
DB_HOST=13.126.57.110
DB_PORT=3306
DB_USER=trainee01
DB_PASS=Trainee01#Med
DB_NAME=medcare_legacy_01
```

### Target PHP 8.x App
```env
DB_HOST=13.126.57.110
DB_PORT=3306
DB_USER=trainee01
DB_PASS=Trainee01#Med
DB_NAME=medcare_php8_01
```
