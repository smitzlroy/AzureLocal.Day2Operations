# AzureLocal.Day2Operations
#
# Loader only. No business logic in this file. See ADR-0003.
# Dot-sources every .ps1 under Private/ then Public/, then exports only the
# public function names. The manifest's FunctionsToExport must match the names
# of files under Public/ — CI enforces this in M1.

$ErrorActionPreference = 'Stop'

$privateRoot = Join-Path $PSScriptRoot 'Private'
$publicRoot  = Join-Path $PSScriptRoot 'Public'

if (Test-Path $privateRoot) {
    Get-ChildItem -Path $privateRoot -Recurse -Filter '*.ps1' -File | ForEach-Object {
        . $_.FullName
    }
}

$publicFunctions = @()
if (Test-Path $publicRoot) {
    Get-ChildItem -Path $publicRoot -Recurse -Filter '*.ps1' -File | ForEach-Object {
        . $_.FullName
        $publicFunctions += [System.IO.Path]::GetFileNameWithoutExtension($_.Name)
    }
}

if ($publicFunctions.Count -gt 0) {
    Export-ModuleMember -Function $publicFunctions
}
