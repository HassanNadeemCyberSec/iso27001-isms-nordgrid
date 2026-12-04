BeforeAll {
    $root = Split-Path -Parent $PSScriptRoot
    Import-Module (Join-Path $root 'scripts\IsmsControls.psm1') -Force
    $script:root   = $root
    $script:config = Get-IcConfig (Join-Path $root 'config\control-checks.json')
    $script:hr     = @(Import-Csv (Join-Path $root 'data\hr.csv') -Encoding UTF8)
    $script:review = @(Import-Csv (Join-Path $root 'data\sample-access-review.csv') -Encoding UTF8)
    $script:tests  = @(Import-Csv (Join-Path $root 'data\sample-breakglass-tests.csv') -Encoding UTF8)
    $script:json   = Get-Content (Join-Path $root 'data\sample-tenant.json') -Raw -Encoding UTF8
    $script:asOf   = ConvertTo-IcDate '2026-12-03T09:00:00Z'
    # A fresh copy of the sample tenant for every test, so changes do not leak between tests
    function New-Tenant { $script:json | ConvertFrom-Json }
    function Get-User($t, $name) { $t.users | Where-Object displayName -eq $name }
}

Describe 'Sample tenant (matches the first measurement in docs/05)' {
    BeforeAll {
        $script:results = @(Invoke-IcControlCheck -Snapshot (New-Tenant) -Config $config -Hr $hr -AccessReview $review -BreakGlassTests $tests -AsOf $asOf)
        function Get-R($id) { $script:results | Where-Object Objective -eq $id }
    }
    It 'returns one result per objective O1 to O8' { ($results | ForEach-Object Objective) -join ' ' | Should -Be 'O1 O2 O3 O4 O5 O6 O7 O8' }
    It '<Id> is <Status> with result <Value>' -TestCases @(
        @{ Id = 'O1'; Status = 'Not met'; Value = '44%' }, @{ Id = 'O2'; Status = 'Met'; Value = '1' },
        @{ Id = 'O3'; Status = 'Met'; Value = '0' }, @{ Id = 'O4'; Status = 'Met'; Value = '100%' },
        @{ Id = 'O5'; Status = 'Met'; Value = '0' }, @{ Id = 'O6'; Status = 'Not met'; Value = '1' },
        @{ Id = 'O7'; Status = 'Met'; Value = '0' }, @{ Id = 'O8'; Status = 'Not met'; Value = '1' }
    ) {
        (Get-R $Id).Status | Should -Be $Status
        (Get-R $Id).Value | Should -Be $Value
    }
    It 'lists the 5 users without MFA' { @((Get-R 'O1').Items).Count | Should -Be 5 }
    It 'names the long-lived HR-Sync secret' { (Get-R 'O6').Items -join ' ' | Should -Match 'NordGrid-HR-Sync: secret valid 731 days' }
    It 'warns about the Legacy-Reporting secret that expires soon' { (Get-R 'O7').Items -join ' ' | Should -Match 'Legacy-Reporting.*2026-12-13 \(warning\)' }
}

Describe 'O1 MFA' {
    It 'counts a password alone as no MFA' {
        $t = New-Tenant; (Get-User $t 'Megan Bowen').mfaMethods = @('password')
        (Measure-IcMfa $t $config).Items | Should -Contain 'Megan Bowen'
    }
    It 'does not count a phone number while SMS and voice are disabled by policy' {
        $t = New-Tenant; (Get-User $t 'Megan Bowen').mfaMethods = @('password', 'phone')
        (Measure-IcMfa $t $config).Items | Should -Contain 'Megan Bowen (only methods disabled by policy)'
    }
    It 'counts a phone number when the policy allows it' {
        $t = New-Tenant; $t.disabledMethodTypes = @(); (Get-User $t 'Megan Bowen').mfaMethods = @('password', 'phone')
        (Measure-IcMfa $t $config).Items -join ' ' | Should -Not -Match 'Megan'
    }
    It 'ignores disabled accounts' {
        (Measure-IcMfa (New-Tenant) $config).Items | Should -Not -Contain 'Adele Vance'
    }
    It 'is Met when every enabled account has a method' {
        $t = New-Tenant; foreach ($u in $t.users) { $u.mfaMethods = @('microsoftAuthenticator') }
        (Measure-IcMfa $t $config).Status | Should -Be 'Met'
    }
    It 'is Not measured when no methods could be read' {
        $t = New-Tenant; foreach ($u in $t.users) { $u.mfaMethods = $null }
        (Measure-IcMfa $t $config).Status | Should -Be 'Not measured'
    }
}

Describe 'O2 Global Administrators' {
    It 'does not count break-glass accounts' { (Measure-IcGlobalAdmins (New-Tenant) $config).Items | Should -Not -Contain 'Emergency Access 01' }
    It 'is Not met with three permanent Global Administrators' {
        $t = New-Tenant
        foreach ($n in 'Megan Bowen', 'Alex Wilber') { (Get-User $t $n).roles = @('Global Administrator') }
        $r = Measure-IcGlobalAdmins $t $config
        $r.Status | Should -Be 'Not met'; $r.Value | Should -Be '3'
    }
    It 'is Not met when a group or app holds Global Administrator' {
        $t = New-Tenant; $t.nonUserGlobalAdmins = @('some-group-id')
        (Measure-IcGlobalAdmins $t $config).Status | Should -Be 'Not met'
    }
}

Describe 'O3 Leavers' {
    It 'finds a leaver whose account is still enabled' {
        $t = New-Tenant; (Get-User $t 'Adele Vance').accountEnabled = $true
        $r = Measure-IcLeavers $t $hr $config $asOf
        $r.Status | Should -Be 'Not met'; $r.Items -join ' ' | Should -Match 'Adele Vance'
    }
    It 'treats HR status Terminated as a leaver' {
        $t = New-Tenant; (Get-User $t 'Nestor Wilke').accountEnabled = $true
        (Measure-IcLeavers $t $hr $config $asOf).Items -join ' ' | Should -Match 'Nestor Wilke'
    }
    It 'does not flag a future end date' {
        $t = New-Tenant; (Get-User $t 'Adele Vance').accountEnabled = $true
        (Measure-IcLeavers $t $hr $config (ConvertTo-IcDate '2026-11-27')).Status | Should -Be 'Met'
    }
    It 'is Not measured without an HR file' { (Measure-IcLeavers (New-Tenant) @() $config $asOf).Status | Should -Be 'Not measured' }
}

Describe 'O4 Access review' {
    BeforeAll { function Copy-Review { @($script:review | ForEach-Object { $_ | Select-Object * }) } }
    It 'is Not met when an item has no decision' {
        $r = Copy-Review; $r[0].Decision = ''
        $m = Measure-IcAccessReview $r $config
        $m.Status | Should -Be 'Not met'; $m.Items -join ' ' | Should -Match 'no decision'
    }
    It 'is Not met when a decision came after the deadline' {
        $r = Copy-Review; $r[0].ReviewedOn = '2026-12-20'
        (Measure-IcAccessReview $r $config).Items -join ' ' | Should -Match 'decided after 2026-12-15'
    }
    It 'is Not measured without review data' { (Measure-IcAccessReview @() $config).Status | Should -Be 'Not measured' }
}

Describe 'O5 Orphan accounts' {
    It 'finds an enabled account with no HR record' {
        $t = New-Tenant
        $t.users += [pscustomobject]@{ id = 'u-x'; displayName = 'Old Contractor'; userPrincipalName = 'contractor@nordgrid.example'; userType = 'Member'; accountEnabled = $true; employeeId = $null; mfaMethods = @(); roles = @() }
        $r = Measure-IcOrphans $t $hr $config
        $r.Status | Should -Be 'Not met'; $r.Items | Should -Contain 'Old Contractor'
    }
    It 'accepts approved exceptions such as break-glass and admin accounts' {
        (Measure-IcOrphans (New-Tenant) $hr $config).Details | Should -Match '2 approved exception'
    }
}

Describe 'O6 and O7 App credentials' {
    It 'flags a certificate valid longer than 12 months' {
        $t = New-Tenant; ($t.applications | Where-Object displayName -eq 'NordGrid-Invoice-Bot').credentials[0].endDateTime = '2028-01-15T10:00:00Z'
        (Measure-IcCredentialLifetime $t $config $asOf).Items -join ' ' | Should -Match 'Invoice-Bot: certificate'
    }
    It 'accepts a certificate valid 12 months' {
        (Measure-IcCredentialLifetime (New-Tenant) $config $asOf).Items -join ' ' | Should -Not -Match 'Invoice-Bot'
    }
    It 'finds an expired secret that is still registered' {
        $r = Measure-IcExpiredCredentials (New-Tenant) $config (ConvertTo-IcDate '2026-12-20')
        $r.Status | Should -Be 'Not met'; $r.Items -join ' ' | Should -Match 'Legacy-Reporting: secret expired 2026-12-13'
    }
    It 'does not count expired credentials as long-lived' {
        $t = New-Tenant
        (Measure-IcCredentialLifetime $t $config (ConvertTo-IcDate '2029-01-01')).Status | Should -Be 'Met'
    }
}

Describe 'O8 Break-glass' {
    It 'is Met with two tested and excluded break-glass accounts' {
        $t = New-Tenant
        $t.users += [pscustomobject]@{ id = 'u-bg2'; displayName = 'Emergency Access 02'; userPrincipalName = 'breakglass02@nordgrid.example'; userType = 'Member'; accountEnabled = $true; employeeId = $null; mfaMethods = @('fido2'); roles = @('Global Administrator') }
        foreach ($p in $t.conditionalAccess.policies) { $p.excludedUserIds = @($p.excludedUserIds) + 'u-bg2' }
        $tst = @($tests) + [pscustomobject]@{ Account = 'breakglass02@*'; TestedOn = '2026-11-20' }
        $r = Measure-IcBreakGlass $t $tst $config $asOf
        $r.Status | Should -Be 'Met'; $r.Value | Should -Be '2'
    }
    It 'is not ready when an enforced policy does not exclude it' {
        $t = New-Tenant; $t.conditionalAccess.policies[0].excludedUserIds = @()
        (Measure-IcBreakGlass $t $tests $config $asOf).Items -join ' ' | Should -Match "not excluded from 'CA001"
    }
    It 'ignores report-only policies' {
        (Measure-IcBreakGlass (New-Tenant) $tests $config $asOf).Items -join ' ' | Should -Not -Match 'CA004'
    }
    It 'is not ready when the last test is older than 6 months' {
        $old = @([pscustomobject]@{ Account = 'breakglass01@*'; TestedOn = '2026-01-10' })
        (Measure-IcBreakGlass (New-Tenant) $old $config $asOf).Items -join ' ' | Should -Match 'too old'
    }
    It 'is not ready without a test record' {
        (Measure-IcBreakGlass (New-Tenant) @() $config $asOf).Items -join ' ' | Should -Match 'no test record'
    }
    It 'does not claim the exclusion when policies cannot be read' {
        $t = New-Tenant; $t.conditionalAccess.readable = $false
        (Measure-IcBreakGlass $t $tests $config $asOf).Items -join ' ' | Should -Match 'not verified'
    }
}

Describe 'Configuration' {
    BeforeAll {
        $script:soa   = @(Import-Csv (Join-Path $root 'register\statement-of-applicability.csv') -Encoding UTF8)
        $script:risks = @(Import-Csv (Join-Path $root 'register\risk-register.csv') -Encoding UTF8)
    }
    It 'maps every objective to applicable Annex A controls' {
        foreach ($o in $config.objectives) {
            foreach ($c in ($o.controls -split '\s+')) { ($soa | Where-Object Control -eq $c).Applicable | Should -Be 'Yes' -Because "$($o.id) uses $c" }
        }
    }
    It 'maps every objective to risks in the register' {
        foreach ($o in $config.objectives) {
            foreach ($r in ($o.risks -split '\s+')) { $risks.RiskId | Should -Contain $r -Because "$($o.id) uses $r" }
        }
    }
}

Describe 'Test-IsmsControls.ps1 -Simulate' {
    It 'writes the evidence files' {
        $out = Join-Path ([IO.Path]::GetTempPath()) ("ic-" + [guid]::NewGuid())
        & (Join-Path $root 'scripts\Test-IsmsControls.ps1') -Simulate -OutputFolder $out 6>$null | Out-Null
        $run = Join-Path $out 'IC-2026-12-03-0900-sample'
        foreach ($f in 'control-check.md', 'results.csv', 'results.json') { Join-Path $run $f | Should -Exist }
        Get-Content (Join-Path $run 'control-check.md') -Raw | Should -Match '5 of 8 measured objectives met'
        Remove-Item $out -Recurse -Force
    }
}
