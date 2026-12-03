<#
.SYNOPSIS
    Turns the ISMS registers (CSV) into readable markdown pages.
.DESCRIPTION
    The CSV files in register\ are the source of truth: they open in Excel and are easy to update.
    This script renders them as markdown so they can be read on GitHub:
      docs\risk-register.md
      docs\statement-of-applicability.md
    Run it after every change to a register. A test fails if the pages are out of date.
.EXAMPLE
    .\scripts\Export-IsmsRegisters.ps1
#>
[CmdletBinding()]
param(
    [string]$RegisterFolder,
    [string]$OutputFolder
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $RegisterFolder) { $RegisterFolder = Join-Path $root 'register' }
if (-not $OutputFolder)   { $OutputFolder   = Join-Path $root 'docs' }
Import-Module (Join-Path $PSScriptRoot 'Isms.psm1') -Force

$risks = Import-Csv (Join-Path $RegisterFolder 'risk-register.csv') -Encoding UTF8
$soa   = Import-Csv (Join-Path $RegisterFolder 'statement-of-applicability.csv') -Encoding UTF8

Write-IsmsText (Join-Path $OutputFolder 'risk-register.md') (ConvertTo-IsmsRiskMarkdown $risks)
Write-IsmsText (Join-Path $OutputFolder 'statement-of-applicability.md') (ConvertTo-IsmsSoaMarkdown $soa)
Write-Host "Wrote risk-register.md ($($risks.Count) risks) and statement-of-applicability.md ($($soa.Count) controls) to $OutputFolder"
