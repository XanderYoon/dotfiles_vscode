[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$profileDir = Join-Path $root 'profile'
$settings = [IO.File]::ReadAllText((Join-Path $profileDir 'settings.json'))
$keybindings = [IO.File]::ReadAllText((Join-Path $profileDir 'keybindings.json'))
$layout = Get-Content -LiteralPath (Join-Path $profileDir 'layout.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$settings | ConvertFrom-Json | Out-Null
$keybindings | ConvertFrom-Json | Out-Null

$globalState = @{
    storage = @{
        'views.customizations' = $layout | ConvertTo-Json -Depth 10 -Compress
    }
}

$profile = [ordered]@{
    name = 'Agent Workbench'
    settings = @{ settings = $settings } | ConvertTo-Json -Compress
    keybindings = @{ keybindings = $keybindings } | ConvertTo-Json -Compress
    globalState = $globalState | ConvertTo-Json -Depth 10 -Compress
}

$output = Join-Path $profileDir 'Agent Workbench.code-profile'
$json = $profile | ConvertTo-Json -Depth 10
[IO.File]::WriteAllText($output, "$json`n", [Text.UTF8Encoding]::new($false))
Write-Host "Built $output"
