[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$settings = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'settings.json'))
$keybindings = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'keybindings.json'))
$layout = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'layout.json') -Raw -Encoding UTF8 | ConvertFrom-Json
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

$output = Join-Path $PSScriptRoot 'Agent Workbench.code-profile'
$json = $profile | ConvertTo-Json -Depth 10
[IO.File]::WriteAllText($output, "$json`n", [Text.UTF8Encoding]::new($false))
Write-Host "Built $output"
