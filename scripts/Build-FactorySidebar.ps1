[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
# ZipFileExtensions lives in this facade on Windows PowerShell 5.1.
# PowerShell 7 already exposes it from System.IO.Compression.
if ($PSVersionTable.PSEdition -eq 'Desktop') {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
}
$root = Split-Path -Parent $PSScriptRoot
$extensionDir = Join-Path $root 'extensions\factory-sidebar'
$output = Join-Path $root 'extensions\factory-sidebar.vsix'
$stream = [IO.File]::Open($output, [IO.FileMode]::Create)
$archive = [IO.Compression.ZipArchive]::new($stream, [IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($name in @('package.json', 'extension.js')) {
        $source = Join-Path $extensionDir $name
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $source, "extension/$name") | Out-Null
    }
    $files = @{
        '[Content_Types].xml' = '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="json" ContentType="application/json"/><Default Extension="js" ContentType="application/javascript"/><Default Extension="vsixmanifest" ContentType="text/xml"/></Types>'
        'extension.vsixmanifest' = @'
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
  <Metadata>
    <Identity Language="en-US" Id="factory-sidebar" Version="0.1.0" Publisher="local-dotfiles"/>
    <DisplayName>Factory Sidebar</DisplayName>
    <Description xml:space="preserve">Launch Factory Droid from the left sidebar.</Description>
    <Properties><Property Id="Microsoft.VisualStudio.Code.Engine" Value="^1.148.0"/><Property Id="Microsoft.VisualStudio.Code.ExtensionDependencies" Value="Factory.factory-vscode-extension"/></Properties>
  </Metadata>
  <Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation>
  <Dependencies/>
  <Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/></Assets>
</PackageManifest>
'@
    }
    foreach ($name in $files.Keys) {
        $entry = $archive.CreateEntry($name)
        $writer = [IO.StreamWriter]::new($entry.Open())
        try { $writer.Write($files[$name]) } finally { $writer.Dispose() }
    }
} finally {
    $archive.Dispose()
    $stream.Dispose()
}
Write-Host "Built $output"
