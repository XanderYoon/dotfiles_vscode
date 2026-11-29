[CmdletBinding()]
param(
    [string]$Profile = 'Agent Workbench',
    [switch]$DefaultProfile,
    [string]$CodeCommand = 'code',
    [string]$UserDataDir,
    [string]$ExtensionsDir
)

$ErrorActionPreference = 'Stop'
$cli = Get-Command $CodeCommand -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $cli) {
    throw "VS Code CLI '$CodeCommand' was not found. Add VS Code to PATH or pass -CodeCommand."
}

$root = Split-Path -Parent $PSScriptRoot
$extensions = @(Get-Content -LiteralPath (Join-Path $root 'extensions\extensions.txt') |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith('#') })

$profileArgs = @()
$profileLabel = 'the default profile'
if (-not $DefaultProfile) {
    if ([string]::IsNullOrWhiteSpace($Profile)) {
        throw 'Pass -Profile or -DefaultProfile.'
    }
    $profileArgs = @('--profile', $Profile)
    $profileLabel = $Profile
}
if ($UserDataDir) { $profileArgs += @('--user-data-dir', $UserDataDir) }
if ($ExtensionsDir) { $profileArgs += @('--extensions-dir', $ExtensionsDir) }

$installArgs = foreach ($extension in $extensions) {
    '--install-extension'
    $extension
}

& $cli.Source @profileArgs @installArgs
$installExitCode = $LASTEXITCODE
$installed = & $cli.Source @profileArgs --list-extensions
if ($LASTEXITCODE -ne 0) {
    throw "VS Code could not list extensions for $profileLabel."
}

$missing = @($extensions | Where-Object { $_ -notin $installed })
if ($missing.Count -gt 0) {
    throw "Missing extensions in ${profileLabel}: $($missing -join ', '). Rerun the script to retry."
}
if ($installExitCode -ne 0) {
    throw "VS Code returned exit code $installExitCode while installing into ${profileLabel}. All listed extensions are present."
}

Write-Host "Verified all $($extensions.Count) extensions in $profileLabel."

& (Join-Path $PSScriptRoot 'Build-FactorySidebar.ps1')
& $cli.Source @profileArgs --install-extension (Join-Path $root 'extensions\factory-sidebar.vsix')
if ($LASTEXITCODE -ne 0) { throw 'Factory Sidebar installation failed.' }
