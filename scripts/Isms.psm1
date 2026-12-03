# Helpers for the NordGrid ISMS registers. Windows PowerShell 5.1 compatible.

function Get-IsmsRiskLevel {
    param([int]$Score)
    if ($Score -ge 20) { 'Critical' } elseif ($Score -ge 10) { 'High' } elseif ($Score -ge 5) { 'Medium' } else { 'Low' }
}

function Test-IsmsRiskRegister {
    <# Returns a list of problems in the risk register (empty = valid). #>
    param([object[]]$Risks)
    $problems = New-Object System.Collections.Generic.List[string]
    foreach ($r in $Risks) {
        $id = $r.RiskId
        foreach ($f in 'Likelihood', 'Impact', 'ResidualLikelihood', 'ResidualImpact') {
            $v = 0
            if (-not [int]::TryParse("$($r.$f)", [ref]$v) -or $v -lt 1 -or $v -gt 5) { $problems.Add("${id}: $f must be 1 to 5") }
        }
        if ($problems.Count) { continue }
        $score = [int]$r.Likelihood * [int]$r.Impact
        $res   = [int]$r.ResidualLikelihood * [int]$r.ResidualImpact
        if ([int]$r.Score -ne $score) { $problems.Add("${id}: Score should be $score") }
        if ([int]$r.ResidualScore -ne $res) { $problems.Add("${id}: ResidualScore should be $res") }
        if ($r.Level -ne (Get-IsmsRiskLevel $score)) { $problems.Add("${id}: Level should be $(Get-IsmsRiskLevel $score)") }
        if ($r.ResidualLevel -ne (Get-IsmsRiskLevel $res)) { $problems.Add("${id}: ResidualLevel should be $(Get-IsmsRiskLevel $res)") }
        if ($res -gt $score) { $problems.Add("${id}: residual risk is higher than the inherent risk") }
        if (-not "$($r.Owner)".Trim()) { $problems.Add("${id}: no owner") }
        if ($score -ge 10 -and $r.Treatment -eq 'Retain') { $problems.Add("${id}: High or Critical risks cannot be retained without treatment") }
        if (-not "$($r.Controls)".Trim()) { $problems.Add("${id}: no Annex A controls") }
    }
    , $problems.ToArray()
}

function Test-IsmsSoa {
    <# Returns a list of problems in the Statement of Applicability (empty = valid). #>
    param([object[]]$Soa, [object[]]$Risks)
    $problems = New-Object System.Collections.Generic.List[string]
    $expected = @{ '5' = 37; '6' = 8; '7' = 14; '8' = 34 }
    foreach ($t in $expected.Keys) {
        $n = @($Soa | Where-Object { $_.Control -like "$t.*" }).Count
        if ($n -ne $expected[$t]) { $problems.Add("Clause $t should have $($expected[$t]) controls, found $n") }
    }
    $dupes = @($Soa | Group-Object Control | Where-Object Count -gt 1)
    foreach ($d in $dupes) { $problems.Add("Control $($d.Name) is listed twice") }
    $riskIds = @($Risks | ForEach-Object RiskId)
    $statuses = 'Implemented', 'Partial', 'Documented', 'Not in lab'
    foreach ($c in $Soa) {
        if ($c.Applicable -notin 'Yes', 'No') { $problems.Add("$($c.Control): Applicable must be Yes or No") }
        if (-not "$($c.Reason)".Trim()) { $problems.Add("$($c.Control): no reason for inclusion or exclusion") }
        if ($c.Applicable -eq 'Yes' -and $c.Status -notin $statuses) { $problems.Add("$($c.Control): unknown status '$($c.Status)'") }
        if ($c.EvidenceType -eq 'Lab' -and -not "$($c.Evidence)".Trim()) { $problems.Add("$($c.Control): Lab evidence needs a link") }
        foreach ($rid in [regex]::Matches("$($c.Reason)", 'R\d{2}') | ForEach-Object Value) {
            if ($riskIds -notcontains $rid) { $problems.Add("$($c.Control): refers to unknown risk $rid") }
        }
    }
    # Every control named in a risk treatment must be applicable
    foreach ($r in $Risks) {
        foreach ($ctl in ("$($r.Controls)" -split '\s+' | Where-Object { $_ })) {
            $row = $Soa | Where-Object Control -eq $ctl
            if (-not $row) { $problems.Add("$($r.RiskId): control $ctl is not in the SoA") }
            elseif ($row.Applicable -ne 'Yes') { $problems.Add("$($r.RiskId): control $ctl is excluded in the SoA") }
        }
    }
    , $problems.ToArray()
}

function ConvertTo-IsmsCell {
    param([string]$Text)
    $t = ($Text -replace '\|', '\|') -replace '\r?\n', ' '
    # Show links as short markdown links
    [regex]::Replace($t, 'https://github\.com/HassanNadeemCyberSec/([\w-]+)', { param($m) "[$($m.Groups[1].Value)]($($m.Value))" })
}

function ConvertTo-IsmsRiskMarkdown {
    param([object[]]$Risks)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('# Risk register')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('Generated from [register/risk-register.csv](../register/risk-register.csv) by `scripts/Export-IsmsRegisters.ps1`. Method: [03 Risk method](03-risk-method.md).')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('| Level | Before treatment | After treatment |')
    [void]$sb.AppendLine('|---|---|---|')
    foreach ($lv in 'Critical', 'High', 'Medium', 'Low') {
        $b = @($Risks | Where-Object Level -eq $lv).Count
        $a = @($Risks | Where-Object ResidualLevel -eq $lv).Count
        [void]$sb.AppendLine("| $lv | $b | $a |")
    }
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('| ID | Risk | Score | Treatment and controls | Residual | Owner | Status |')
    [void]$sb.AppendLine('|---|---|---|---|---|---|---|')
    foreach ($r in ($Risks | Sort-Object { [int]$_.Score } -Descending)) {
        $line = '| {0} | **{1}**<br>Threat: {2}<br>Weakness: {3} | {4} x {5} = **{6}** {7} | {8}<br>Annex A: {9} | {10} x {11} = **{12}** {13} | {14} | {15} |' -f `
            $r.RiskId, (ConvertTo-IsmsCell $r.Risk), (ConvertTo-IsmsCell $r.Threat), (ConvertTo-IsmsCell $r.Vulnerability),
            $r.Likelihood, $r.Impact, $r.Score, $r.Level, (ConvertTo-IsmsCell $r.Actions), $r.Controls,
            $r.ResidualLikelihood, $r.ResidualImpact, $r.ResidualScore, $r.ResidualLevel, $r.Owner, $r.Status
        [void]$sb.AppendLine($line)
    }
    $sb.ToString()
}

function ConvertTo-IsmsSoaMarkdown {
    param([object[]]$Soa)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('# Statement of Applicability')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('ISO/IEC 27001:2022 Annex A, 93 controls. Generated from [register/statement-of-applicability.csv](../register/statement-of-applicability.csv) by `scripts/Export-IsmsRegisters.ps1`.')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('**Status:** Implemented / Partial = operated in the NordGrid lab tenant; Documented = written policy or design in this repository; Not in lab = applies to NordGrid, described but not simulated in the lab.')
    [void]$sb.AppendLine('Control titles are short references only; the full control text is in the ISO standard.')
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('| Theme | Controls | Implemented | Partial | Documented | Not in lab |')
    [void]$sb.AppendLine('|---|---|---|---|---|---|')
    foreach ($g in ($Soa | Group-Object Theme)) {
        $c = { param($s) @($g.Group | Where-Object Status -eq $s).Count }
        [void]$sb.AppendLine("| $($g.Name) | $($g.Count) | $(& $c 'Implemented') | $(& $c 'Partial') | $(& $c 'Documented') | $(& $c 'Not in lab') |")
    }
    $t = { param($s) @($Soa | Where-Object Status -eq $s).Count }
    [void]$sb.AppendLine("| **Total** | **$($Soa.Count)** | **$(& $t 'Implemented')** | **$(& $t 'Partial')** | **$(& $t 'Documented')** | **$(& $t 'Not in lab')** |")
    foreach ($g in ($Soa | Group-Object Theme)) {
        [void]$sb.AppendLine()
        [void]$sb.AppendLine("## $($g.Name) controls")
        [void]$sb.AppendLine()
        [void]$sb.AppendLine('| Control | Applies | Why (risks / requirement) | Status | How NordGrid does it | Evidence |')
        [void]$sb.AppendLine('|---|---|---|---|---|---|')
        foreach ($c in $g.Group) {
            [void]$sb.AppendLine(('| {0} {1} | {2} | {3} | {4} | {5} | {6} |' -f $c.Control, $c.Title, $c.Applicable, $c.Reason, $c.Status, (ConvertTo-IsmsCell $c.Implementation), (ConvertTo-IsmsCell $c.Evidence)))
        }
    }
    $sb.ToString()
}

function Write-IsmsText {
    <# Writes UTF-8 (no BOM) with LF line endings, so the output is identical on every machine. #>
    param([string]$Path, [string]$Text)
    $full = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
    [IO.File]::WriteAllText($full, ($Text -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding $false))
}

Export-ModuleMember -Function Get-IsmsRiskLevel, Test-IsmsRiskRegister, Test-IsmsSoa, ConvertTo-IsmsRiskMarkdown, ConvertTo-IsmsSoaMarkdown, Write-IsmsText
