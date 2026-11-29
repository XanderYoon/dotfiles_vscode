# One setup path for Windows PowerShell 5.1 and PowerShell 7 on macOS and Linux.
# Rebuilds the profile, merges it into the default VS Code user directory,
# installs extensions there, and installs the PowerShell profile.

[CmdletBinding()]
param(
    [string]$CodeCommand = 'code',
    [switch]$SkipExtensions,
    [switch]$SkipShell
)

$ErrorActionPreference = 'Stop'

$scripts = $PSScriptRoot
$root = Split-Path -Parent $scripts
$profileDir = Join-Path $root 'profile'

# Windows PowerShell 5.1 has no $IsWindows. Its absence means Windows.
$onWindows = -not (Test-Path -Path variable:IsWindows) -or $IsWindows
$onMac = (Test-Path -Path variable:IsMacOS) -and $IsMacOS

function Get-CodeUserDir {
    if ($onWindows) {
        return (Join-Path $env:APPDATA 'Code\User')
    }
    if ($onMac) {
        return (Join-Path $HOME 'Library/Application Support/Code/User')
    }
    $configHome = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $HOME '.config' }
    return (Join-Path $configHome 'Code/User')
}

function Read-JsonFile([string]$Path) {
    $raw = [IO.File]::ReadAllText($Path)
    return ($raw | ConvertFrom-Json)
}

function Write-JsonFile([string]$Path, $Value) {
    $json = $Value | ConvertTo-Json -Depth 30
    [IO.File]::WriteAllText($Path, "$json`n", [Text.UTF8Encoding]::new($false))
}

function Merge-JsonObject($Base, $Overlay) {
    if (-not $Base) {
        $Base = [pscustomobject]@{}
    }
    foreach ($prop in @($Overlay.PSObject.Properties)) {
        $name = $prop.Name
        $existing = $Base.PSObject.Properties[$name]
        if ($existing) {
            $existing.Value = $prop.Value
        } else {
            $Base | Add-Member -NotePropertyName $name -NotePropertyValue $prop.Value
        }
    }
    return $Base
}

function Backup-Once([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return }
    $backup = "$Path.before-dotfiles"
    if (-not (Test-Path -LiteralPath $backup)) {
        Copy-Item -LiteralPath $Path -Destination $backup
        Write-Host "Backed up $Path"
    }
}

& (Join-Path $scripts 'Build-Profile.ps1')

$userDir = Get-CodeUserDir
if (-not (Test-Path -LiteralPath $userDir)) {
    throw "VS Code user directory not found: $userDir. Open VS Code once, then rerun this script."
}

$settingsPath = Join-Path $userDir 'settings.json'
$keybindingsPath = Join-Path $userDir 'keybindings.json'
Backup-Once $settingsPath
Backup-Once $keybindingsPath

$settings = $null
if (Test-Path -LiteralPath $settingsPath) {
    $settings = Read-JsonFile $settingsPath
}
$settings = Merge-JsonObject $settings (Read-JsonFile (Join-Path $profileDir 'settings.json'))
$settings = Merge-JsonObject $settings (Read-JsonFile (Join-Path $profileDir 'application-settings.json'))
Write-JsonFile $settingsPath $settings
Copy-Item -LiteralPath (Join-Path $profileDir 'keybindings.json') -Destination $keybindingsPath -Force
Write-Host "Wrote settings and keybindings to $userDir"

$stateDb = Join-Path $userDir 'globalStorage\state.vscdb'
$layoutPath = Join-Path $profileDir 'layout.json'
$python = $null
foreach ($name in @('python', 'python3')) {
    $cmd = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { $python = $cmd.Source; break }
}
if (-not $python) {
    $py = Get-Command py -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($py) { $python = $py.Source }
}

if ((Test-Path -LiteralPath $stateDb) -and $python) {
    $updater = Join-Path ([IO.Path]::GetTempPath()) 'vscode-dotfiles-layout.py'
    @'
import json, sqlite3, sys
db_path, layout_path = sys.argv[1], sys.argv[2]
with open(layout_path, encoding="utf-8") as handle:
    layout = json.load(handle)
payload = json.dumps(layout, separators=(",", ":"))
connection = sqlite3.connect(db_path, timeout=10)
try:
    connection.execute(
        "INSERT OR REPLACE INTO ItemTable(key, value) VALUES (?, ?)",
        ("views.customizations", payload),
    )
    connection.commit()
finally:
    connection.close()
'@ | Set-Content -LiteralPath $updater -Encoding ASCII
    $pyArgs = @($updater, $stateDb, $layoutPath)
    if ((Split-Path -Leaf $python) -eq 'py.exe' -or (Split-Path -Leaf $python) -eq 'py') {
        $pyArgs = @('-3') + $pyArgs
    }
    & $python @pyArgs
    if ($LASTEXITCODE -ne 0) { throw 'Could not write the VS Code layout.' }
    Remove-Item -LiteralPath $updater -Force
    Write-Host "Wrote layout to $stateDb"
} elseif (-not (Test-Path -LiteralPath $stateDb)) {
    Write-Warning "No VS Code state database at $stateDb. Layout stays in the profile until VS Code has been opened once."
} else {
    Write-Warning "Python was not found, so the sidebar layout was not written. Settings and keybindings were."
}

if (-not $SkipExtensions) {
    & (Join-Path $scripts 'Install-Extensions.ps1') -DefaultProfile -CodeCommand $CodeCommand
}

if (-not $SkipShell) {
    & (Join-Path $scripts 'Install-PowerShellProfile.ps1')
}

Write-Host "VS Code dotfiles are installed. Reload the window to pick up keybindings and layout."
