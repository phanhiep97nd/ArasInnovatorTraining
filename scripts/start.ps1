# =============================================================================
# Aras Innovator - Start Script (Windows PowerShell)
# =============================================================================

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Aras Innovator - Docker Environment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check .env file
if (-not (Test-Path ".env")) {
    Write-Host "[WARN] .env not found. Copying from .env.example..." -ForegroundColor Yellow
    Copy-Item ".env.example" ".env"
    Write-Host "[ACTION] Please edit .env and set your values, then re-run this script." -ForegroundColor Red
    exit 1
}

# Check MSI installer
if (-not (Test-Path "aras\setup\InnovatorSetup.msi")) {
    Write-Host "[ERROR] InnovatorSetup.msi not found!" -ForegroundColor Red
    Write-Host "  Download Aras Innovator from https://www.aras.com/community"
    Write-Host "  Place the installer at: aras\setup\InnovatorSetup.msi"
    exit 1
}

# Check license config
if (-not (Test-Path "aras\config\InnovatorServerConfig.xml")) {
    Write-Host "[ERROR] InnovatorServerConfig.xml not found!" -ForegroundColor Red
    Write-Host "  Copy the template and fill in your license:"
    Write-Host "  Copy-Item 'aras\config\InnovatorServerConfig.xml.template' 'aras\config\InnovatorServerConfig.xml'"
    exit 1
}

Write-Host "[OK] All prerequisites found." -ForegroundColor Green
Write-Host ""

# Check Docker
try {
    docker info > $null 2>&1
} catch {
    Write-Host "[ERROR] Docker is not running. Please start Docker Desktop." -ForegroundColor Red
    exit 1
}

Write-Host "[INFO] Checking Docker container mode..." -ForegroundColor Yellow
$dockerInfo = docker info 2>&1 | Out-String

if ($dockerInfo -match "OSType: windows") {
    Write-Host "[OK] Windows Containers mode detected." -ForegroundColor Green
    Write-Host ""
    Write-Host "Starting Aras Innovator full stack..."
    docker-compose up -d --build
    Write-Host ""
    Write-Host "[SUCCESS] Started! Access Aras Innovator at: http://localhost/Innovator" -ForegroundColor Green
    Write-Host "  Username: admin"
    Write-Host "  Password: innovator"
} else {
    Write-Host "[INFO] Linux Containers mode detected." -ForegroundColor Yellow
    Write-Host "  Starting SQL Server only..."
    Write-Host "  To run Aras Innovator, switch Docker Desktop to Windows Containers mode."
    Write-Host ""
    docker-compose -f docker-compose.sqlonly.yml up -d --build
    Write-Host ""
    Write-Host "[SUCCESS] SQL Server started on port 1433" -ForegroundColor Green
    Write-Host "  Server: localhost,1433"
    Write-Host "  SA Password: (see .env file)"
}
