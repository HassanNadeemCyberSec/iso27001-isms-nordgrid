#Requires -Version 5.1
<#
.SYNOPSIS
    Measures the ISMS objectives O1 to O8 against the Microsoft Entra ID tenant (read-only).

.DESCRIPTION
    Checks the identity controls behind the objectives in docs/05-objectives-and-metrics.md:
      O1 MFA coverage                       O5 Orphan accounts (no HR record)
      O2 Permanent Global Administrators    O6 App credentials longer than policy
      O3 Leavers still enabled              O7 Expired app credentials still registered
      O4 Access review decided on time      O8 Break-glass accounts ready
    Writes a run folder with control-check.md (evidence for the Statement of Applicability),
    results.csv and results.json. Nothing in the tenant is changed: only read permissions are requested.

.EXAMPLE
    .\scripts\Test-IsmsControls.ps1 -Simulate
    Runs against the sample tenant in data\ (no sign-in).
.EXAMPLE
    .\scripts\Test-IsmsControls.ps1 -TenantId <tenant-id> -AccessReviewPath ..\entra-id-access-review\reviews\AR-2026-12-03
    Runs against the real tenant and includes the decisions of an access review campaign.
#>
[CmdletBinding()]
param(
    [string]$TenantId,
    [switch]$Simulate,
    [string]$SamplePath,
    [string]$HrPath,
    [string]$AccessReviewPath,
    [string]$BreakGlassTestsPath,
    [string]$ConfigPath,
    [datetime]$AsOf,
    [string]$OutputFolder,
    [switch]$FailOnNotMet
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $PSScriptRoot 'IsmsControls.psm1') -Force

if (-not $ConfigPath)   { $ConfigPath = Join-Path $root 'config\control-checks.json' }
if (-not $SamplePath)   { $SamplePath = Join-Path $root 'data\sample-tenant.json' }
if (-not $HrPath)       { $HrPath = Join-Path $root 'data\hr.csv' }
if (-not $OutputFolder) { $OutputFolder = Join-Path $root 'reports' }
if (-not $BreakGlassTestsPath) {
    $BreakGlassTestsPath = Join-Path $root $(if ($Simulate) { 'data\sample-breakglass-tests.csv' } else { 'register\breakglass-tests.csv' })
}
if ($Simulate -and -not $AccessReviewPath) { $AccessReviewPath = Join-Path $root 'data\sample-access-review.csv' }

$config = Get-IcConfig $ConfigPath
$hr = @(Import-Csv -LiteralPath $HrPath -Encoding UTF8)
$tests = @(if (Test-Path -LiteralPath $BreakGlassTestsPath) { Import-Csv -LiteralPath $BreakGlassTestsPath -Encoding UTF8 })
$review = @()
if ($AccessReviewPath) {
    $files = if (Test-Path -LiteralPath $AccessReviewPath -PathType Container) { Get-ChildItem -LiteralPath $AccessReviewPath -Filter 'review-*.csv' } else { Get-Item -LiteralPath $AccessReviewPath }
    $review = @(foreach ($f in $files) { Import-Csv -LiteralPath $f.FullName -Encoding UTF8 })
}

if ($Simulate) {
    $snapshot = Get-Content -LiteralPath $SamplePath -Raw -Encoding UTF8 | ConvertFrom-Json
    $source = "Simulation ($(Split-Path -Leaf $SamplePath))"
    if (-not $PSBoundParameters.ContainsKey('AsOf')) { $AsOf = ConvertTo-IcDate $snapshot.snapshotDate }
}
else {
    if (-not $TenantId) { throw 'Use -TenantId <tenant-id> for the live tenant, or -Simulate for the sample tenant.' }
    Import-Module Microsoft.Graph.Authentication
    $scopes = 'User.Read.All', 'UserAuthenticationMethod.Read.All', 'RoleManagement.Read.Directory', 'Application.Read.All', 'Policy.Read.All', 'GroupMember.Read.All'
    Connect-MgGraph -TenantId $TenantId -Scopes $scopes -NoWelcome
    Write-Host "Connected to tenant $((Get-MgContext).TenantId) as $((Get-MgContext).Account) (read-only)" -ForegroundColor White
    $snapshot = Get-IcLiveSnapshot
    $source = 'Live tenant (Microsoft Graph)'
    if (-not $PSBoundParameters.ContainsKey('AsOf')) { $AsOf = (Get-Date).ToUniversalTime() }
}
$AsOf = $AsOf.ToUniversalTime()
$runId = 'IC-' + $AsOf.ToString('yyyy-MM-dd-HHmm') + $(if ($Simulate) { '-sample' } else { '' })

$results = @(Invoke-IcControlCheck -Snapshot $snapshot -Config $config -Hr $hr -AccessReview $review -BreakGlassTests $tests -AsOf $AsOf)

# Evidence files
$folder = Join-Path $OutputFolder $runId
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$md = ConvertTo-IcMarkdown -Results $results -RunId $runId -Source $source -AsOf $AsOf -TenantName $snapshot.tenantName
[IO.File]::WriteAllText((Join-Path $folder 'control-check.md'), ($md -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding $false))
$results | Select-Object Objective, Name, Status, Value, Target, Controls, Risks, Owner, Action, Details, @{ n = 'Items'; e = { $_.Items -join '; ' } } |
    Export-Csv -LiteralPath (Join-Path $folder 'results.csv') -NoTypeInformation -Encoding UTF8
[pscustomobject]@{ runId = $runId; asOf = $AsOf.ToString('o'); source = $source; results = $results } |
    ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $folder 'results.json') -Encoding UTF8

# Console summary
$colors = @{ 'Met' = 'Green'; 'Not met' = 'Red'; 'Not measured' = 'DarkGray' }
Write-Host ''
Write-Host "ISMS control check $runId | $($snapshot.tenantName) | $source" -ForegroundColor White
Write-Host ('-' * 92)
Write-Host ('{0,-4}{1,-42}{2,-10}{3,-10}{4}' -f '#', 'Objective', 'Result', 'Target', 'Status')
foreach ($r in $results) {
    Write-Host ('{0,-4}{1,-42}{2,-10}{3,-10}{4}' -f $r.Objective, $r.Name, $r.Value, $r.Target, $r.Status) -ForegroundColor $colors[$r.Status]
    foreach ($i in $r.Items) { Write-Host "      $i" -ForegroundColor DarkGray }
}
Write-Host ('-' * 92)
$met = @($results | Where-Object Status -eq 'Met').Count
$notMet = @($results | Where-Object Status -eq 'Not met').Count
Write-Host "$met met, $notMet not met, $(@($results).Count - $met - $notMet) not measured" -ForegroundColor White
Write-Host "Evidence: $folder" -ForegroundColor Green

if ($FailOnNotMet -and $notMet) { exit 1 }
