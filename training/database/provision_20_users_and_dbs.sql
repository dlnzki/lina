-- MedCare CRM: Provision 20 Trainee Users + 20 Legacy DBs + 20 PHP 8.x Migration DBs
-- Target Engine: MariaDB 12.x (compatible with PHP 5.6 mysql_connect() and PHP 8.x PDO)
--
-- IMPORTANT FOR PHP 5.6 + MARIADB 12.0.2 COMPATIBILITY:
--   1. MariaDB 11.4+/12.0 defaults to utf8mb4_uca1400_ai_ci (collation ID > 254), which causes
--      PHP 5.6 mysqlnd to fail with "Server sent charset (0) unknown to the client".
--      Setting collation_server = utf8mb4_general_ci (ID 45) fixes the PHP 5.6 handshake.
--      (For persistence across container restarts, pass --collation-server=utf8mb4_general_ci.)
--   2. Users are created with mysql_native_password so PHP 5.6 mysql_connect() works.

SET GLOBAL character_set_server = 'utf8mb4';
SET GLOBAL collation_server = 'utf8mb4_general_ci';

-- ============================================================================
-- 1. Create 20 Non-Root Trainee Users (mysql_native_password for PHP 5.6 & 8.x)
-- ============================================================================
CREATE USER IF NOT EXISTS 'trainee01'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee01#Med');
CREATE USER IF NOT EXISTS 'trainee02'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee02#Med');
CREATE USER IF NOT EXISTS 'trainee03'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee03#Med');
CREATE USER IF NOT EXISTS 'trainee04'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee04#Med');
CREATE USER IF NOT EXISTS 'trainee05'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee05#Med');
CREATE USER IF NOT EXISTS 'trainee06'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee06#Med');
CREATE USER IF NOT EXISTS 'trainee07'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee07#Med');
CREATE USER IF NOT EXISTS 'trainee08'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee08#Med');
CREATE USER IF NOT EXISTS 'trainee09'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee09#Med');
CREATE USER IF NOT EXISTS 'trainee10'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee10#Med');
CREATE USER IF NOT EXISTS 'trainee11'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee11#Med');
CREATE USER IF NOT EXISTS 'trainee12'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee12#Med');
CREATE USER IF NOT EXISTS 'trainee13'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee13#Med');
CREATE USER IF NOT EXISTS 'trainee14'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee14#Med');
CREATE USER IF NOT EXISTS 'trainee15'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee15#Med');
CREATE USER IF NOT EXISTS 'trainee16'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee16#Med');
CREATE USER IF NOT EXISTS 'trainee17'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee17#Med');
CREATE USER IF NOT EXISTS 'trainee18'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee18#Med');
CREATE USER IF NOT EXISTS 'trainee19'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee19#Med');
CREATE USER IF NOT EXISTS 'trainee20'@'%' IDENTIFIED VIA mysql_native_password USING PASSWORD('Trainee20#Med');

-- ============================================================================
-- 2. Create 20 Legacy Databases (PHP 5.6 Code Compatible: utf8 / utf8_general_ci)
-- ============================================================================
CREATE DATABASE IF NOT EXISTS medcare_legacy_01 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_02 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_03 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_04 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_05 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_06 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_07 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_08 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_09 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_10 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_11 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_12 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_13 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_14 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_15 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_16 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_17 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_18 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_19 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS medcare_legacy_20 DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;

-- ============================================================================
-- 3. Create 20 Migration Target Databases (PHP 8.x Compatible: utf8mb4 / InnoDB)
-- ============================================================================
CREATE DATABASE IF NOT EXISTS medcare_php8_01 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_02 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_03 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_04 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_05 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_06 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_07 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_08 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_09 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_10 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_11 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_12 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_13 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_14 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_15 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_16 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_17 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_18 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_19 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS medcare_php8_20 DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_unicode_ci;

-- ============================================================================
-- 4. Grant Scoped Privileges (Each Trainee Owns Only Their Legacy + PHP 8 DB)
-- ============================================================================
GRANT ALL PRIVILEGES ON medcare_legacy_01.* TO 'trainee01'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_01.*   TO 'trainee01'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_02.* TO 'trainee02'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_02.*   TO 'trainee02'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_03.* TO 'trainee03'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_03.*   TO 'trainee03'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_04.* TO 'trainee04'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_04.*   TO 'trainee04'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_05.* TO 'trainee05'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_05.*   TO 'trainee05'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_06.* TO 'trainee06'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_06.*   TO 'trainee06'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_07.* TO 'trainee07'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_07.*   TO 'trainee07'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_08.* TO 'trainee08'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_08.*   TO 'trainee08'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_09.* TO 'trainee09'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_09.*   TO 'trainee09'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_10.* TO 'trainee10'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_10.*   TO 'trainee10'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_11.* TO 'trainee11'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_11.*   TO 'trainee11'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_12.* TO 'trainee12'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_12.*   TO 'trainee12'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_13.* TO 'trainee13'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_13.*   TO 'trainee13'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_14.* TO 'trainee14'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_14.*   TO 'trainee14'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_15.* TO 'trainee15'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_15.*   TO 'trainee15'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_16.* TO 'trainee16'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_16.*   TO 'trainee16'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_17.* TO 'trainee17'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_17.*   TO 'trainee17'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_18.* TO 'trainee18'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_18.*   TO 'trainee18'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_19.* TO 'trainee19'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_19.*   TO 'trainee19'@'%';

GRANT ALL PRIVILEGES ON medcare_legacy_20.* TO 'trainee20'@'%';
GRANT ALL PRIVILEGES ON medcare_php8_20.*   TO 'trainee20'@'%';

FLUSH PRIVILEGES;
