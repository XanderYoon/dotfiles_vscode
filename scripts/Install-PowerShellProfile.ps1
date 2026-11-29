[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'powershell\Microsoft.PowerShell_profile.ps1'
if (-not (Test-Path -LiteralPath $source)) {
    throw "Missing profile source: $source"
}

# Windows PowerShell 5.1 has no $IsWindows. Its absence means Windows.
$onWindows = -not (Test-Path -Path variable:IsWindows) -or $IsWindows

if ($onWindows) {
    # VS Code terminals start with Restricted when every scope is Undefined.
    # CurrentUser RemoteSigned lets this profile load without an admin prompt.
    # A process-level Bypass (this installer, Grok, VS Code args) makes
    # Set-ExecutionPolicy throw ExecutionPolicyOverride after a successful write.
    try {
        Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
    } catch [System.Security.SecurityException] {
        if ((Get-ExecutionPolicy -Scope CurrentUser) -ne 'RemoteSigned') { throw }
    }

    if ((Get-ExecutionPolicy -Scope CurrentUser) -ne 'RemoteSigned') {
        throw "CurrentUser execution policy is $(Get-ExecutionPolicy -Scope CurrentUser), expected RemoteSigned."
    }

    $documents = [Environment]::GetFolderPath('MyDocuments')
    $destinations = @(
        (Join-Path $documents 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1'),
        (Join-Path $documents 'PowerShell\Microsoft.PowerShell_profile.ps1')
    )
} else {
    # pwsh on macOS and Linux. Honor XDG_CONFIG_HOME the same way PowerShell does.
    try {
        Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
    } catch {
        Write-Verbose $_.Exception.Message
    }

    $configHome = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $HOME '.config' }
    $destinations = @(
        (Join-Path $configHome 'powershell\Microsoft.PowerShell_profile.ps1')
    )
}

foreach ($destination in $destinations) {
    $dir = Split-Path -Parent $destination
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Copy-Item -LiteralPath $source -Destination $destination -Force
    if ($onWindows) {
        Unblock-File -LiteralPath $destination -ErrorAction SilentlyContinue
        cmd /c "attrib +P `"$destination`"" | Out-Null
    }
}

Write-Host "Installed PowerShell profile to:"
$destinations | ForEach-Object { Write-Host "  $_" }
