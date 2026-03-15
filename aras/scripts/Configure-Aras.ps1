# =============================================================================
# Post-Install Aras Innovator Configuration
# =============================================================================

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$InnovatorPath = "C:\Innovator"
$ServerConfigPath = "$InnovatorPath\Server\InnovatorServerConfig.xml"
$SetupConfigPath = "C:\Setup\InnovatorServerConfig.xml"

Write-Host "Configuring Aras Innovator..."

# Copy provided license/server config if it exists
if (Test-Path $SetupConfigPath) {
    if (Test-Path $ServerConfigPath) {
        Copy-Item -Path $SetupConfigPath -Destination $ServerConfigPath -Force
        Write-Host "  License config applied: $ServerConfigPath"
    } else {
        Write-Warning "  Aras not installed at expected path. Config not applied."
    }
}

# Set vault folder permissions
if (Test-Path "$InnovatorPath\Vault") {
    $acl = Get-Acl "$InnovatorPath\Vault"
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
        "IIS AppPool\DefaultAppPool", "FullControl", "ContainerInherit,ObjectInherit",
        "None", "Allow"
    )
    $acl.SetAccessRule($rule)
    Set-Acl "$InnovatorPath\Vault" $acl
    Write-Host "  Vault permissions set: OK"
}

# Set log folder permissions
if (Test-Path "$InnovatorPath\Logs") {
    $acl = Get-Acl "$InnovatorPath\Logs"
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
        "IIS AppPool\DefaultAppPool", "FullControl", "ContainerInherit,ObjectInherit",
        "None", "Allow"
    )
    $acl.SetAccessRule($rule)
    Set-Acl "$InnovatorPath\Logs" $acl
    Write-Host "  Logs permissions set: OK"
}

Write-Host "Aras Innovator configuration complete."
