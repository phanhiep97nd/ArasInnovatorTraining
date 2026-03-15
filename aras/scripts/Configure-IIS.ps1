# =============================================================================
# Configure IIS for Aras Innovator
# =============================================================================

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

Write-Host "Configuring IIS for Aras Innovator..."

Import-Module WebAdministration

# Ensure Default Web Site is running
try {
    $site = Get-Website -Name "Default Web Site"
    if ($site.State -ne "Started") {
        Start-Website -Name "Default Web Site"
    }
    Write-Host "  Default Web Site: OK"
} catch {
    Write-Warning "  Could not verify Default Web Site: $_"
}

# Set application pool to .NET v4.0
$appPoolName = "DefaultAppPool"
$appPool = Get-Item "IIS:\AppPools\$appPoolName" -ErrorAction SilentlyContinue
if ($appPool) {
    Set-ItemProperty "IIS:\AppPools\$appPoolName" -Name "managedRuntimeVersion" -Value "v4.0"
    Set-ItemProperty "IIS:\AppPools\$appPoolName" -Name "enable32BitAppOnWin64" -Value $false
    Set-ItemProperty "IIS:\AppPools\$appPoolName" -Name "processModel.identityType" -Value "ApplicationPoolIdentity"
    Write-Host "  Application Pool configured: OK"
}

# Enable Windows Authentication if needed
$authPath = "IIS:\Sites\Default Web Site\Innovator"
try {
    Set-WebConfigurationProperty -Filter "//security/authentication/windowsAuthentication" `
        -PSPath $authPath -Name enabled -Value $false
    Set-WebConfigurationProperty -Filter "//security/authentication/anonymousAuthentication" `
        -PSPath $authPath -Name enabled -Value $true
    Write-Host "  Authentication configured: OK"
} catch {
    Write-Warning "  Auth configuration skipped (app may not be installed yet): $_"
}

# Configure request limits for large file uploads (vault)
Set-WebConfigurationProperty -PSPath "MACHINE/WEBROOT/APPHOST" `
    -Filter "system.webServer/security/requestFiltering/requestLimits" `
    -Name "maxAllowedContentLength" -Value 2147483647

Write-Host "IIS configuration complete."
