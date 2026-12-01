<#
.SYNOPSIS
    Provisions 20 trainee DB users, 20 legacy MedCare CRM databases (PHP 5.6 compatible),
    and 20 migrated MedCare CRM databases (PHP 8.x compatible) inside a MariaDB/MySQL Docker container.

.EXAMPLE
    .\database\provision_20_trainees.ps1 -Container 1088629632fe -RootPassword 'wordpressR0ck$'
#>

param(
    [string]$Container    = "1088629632fe",
    [string]$RootUser     = "root",
    [string]$RootPassword = "",
    [string]$DbClient     = "mariadb",
    [int]$Count           = 20
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

if ([string]::IsNullOrEmpty($RootPassword)) {
    $SecurePass = Read-Host "Enter MariaDB/MySQL root password for container '$Container'" -AsSecureString
    $RootPassword = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecurePass)
    )
}

function Invoke-DbFile {
    param([string]$SqlFile, [string]$Database = "")
    $content = Get-Content -Raw -Path $SqlFile
    $args = @("exec", "-i", "-e", "MYSQL_PWD=$RootPassword", $Container, $DbClient, "-u", $RootUser)
    if ($Database -ne "") {
        $args += $Database
    }
    $content | & docker @args
    if ($LASTEXITCODE -ne 0) {
        throw "Failed executing '$SqlFile' on database '$Database' (exit code $LASTEXITCODE)."
    }
}

Write-Host "[1/3] Creating 20 trainee users, 20 legacy DBs, and 20 PHP 8.x DBs in container '$Container'..." -ForegroundColor Cyan
Invoke-DbFile -SqlFile (Join-Path $ScriptDir "provision_20_users_and_dbs.sql")

$LegacySchema = Join-Path $ScriptDir "schema_legacy_tables.sql"
$LegacySeed   = Join-Path $ScriptDir "seed_tables.sql"
$Php8Schema   = Join-Path $ScriptDir "schema_php8_tables.sql"
$Php8Seed     = Join-Path $ScriptDir "seed_php8_tables.sql"
$CredsFile    = Join-Path $ScriptDir "trainees_credentials.csv"

$creds = @("username,password,legacy_db,php8_db")

Write-Host "[2/3] Loading schemas and seed data into all 40 databases..." -ForegroundColor Cyan
for ($i = 1; $i -le $Count; $i++) {
    $num      = $i.ToString("00")
    $user     = "trainee$num"
    $pass     = "Trainee${num}#Med"
    $legacyDb = "medcare_legacy_$num"
    $php8Db   = "medcare_php8_$num"

    Write-Host "  -> Provisioning $user : $legacyDb (PHP 5.6) & $php8Db (PHP 8.x)"
    Invoke-DbFile -SqlFile $LegacySchema -Database $legacyDb
    Invoke-DbFile -SqlFile $LegacySeed   -Database $legacyDb
    Invoke-DbFile -SqlFile $Php8Schema   -Database $php8Db
    Invoke-DbFile -SqlFile $Php8Seed     -Database $php8Db

    $creds += "$user,$pass,$legacyDb,$php8Db"
}

Write-Host "[3/3] Writing trainee credentials sheet to $CredsFile" -ForegroundColor Cyan
$creds | Set-Content -Path $CredsFile -Encoding UTF8

Write-Host "`nDone! Created $Count users and $($Count * 2) databases." -ForegroundColor Green
Write-Host "Note: For PHP 5.6 mysql_connect() compatibility across container restarts, ensure MariaDB runs with:" -ForegroundColor Yellow
Write-Host "  --character-set-server=utf8mb4 --collation-server=utf8mb4_general_ci" -ForegroundColor Yellow
