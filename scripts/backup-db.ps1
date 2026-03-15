# =============================================================================
# Aras Innovator - Database Backup Script
# =============================================================================

param(
    [string]$BackupPath = ".\sql\backup",
    [string]$DbName = "InnovatorSolution"
)

$ErrorActionPreference = "Stop"

# Load .env
if (Test-Path ".env") {
    Get-Content ".env" | ForEach-Object {
        if ($_ -match "^SQL_SA_PASSWORD=(.+)$") {
            $saPassword = $Matches[1]
        }
    }
}

if (-not $saPassword) {
    Write-Host "[ERROR] SQL_SA_PASSWORD not found in .env" -ForegroundColor Red
    exit 1
}

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = "$BackupPath\${DbName}_${timestamp}.bak"

Write-Host "Backing up $DbName to $backupFile..."

docker exec aras-sqlserver /opt/mssql-tools18/bin/sqlcmd `
    -S localhost -U SA -P "$saPassword" -C `
    -Q "BACKUP DATABASE [$DbName] TO DISK = '/var/opt/mssql/backup/${DbName}_${timestamp}.bak' WITH FORMAT, COMPRESSION"

# Copy backup from container to host
New-Item -ItemType Directory -Force -Path $BackupPath | Out-Null
docker cp "aras-sqlserver:/var/opt/mssql/backup/${DbName}_${timestamp}.bak" $backupFile

Write-Host "[OK] Backup saved to: $backupFile" -ForegroundColor Green
