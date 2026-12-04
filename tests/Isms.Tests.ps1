BeforeAll {
    $root = Split-Path -Parent $PSScriptRoot
    Import-Module (Join-Path $root 'scripts\Isms.psm1') -Force
    $script:risks  = @(Import-Csv (Join-Path $root 'register\risk-register.csv') -Encoding UTF8)
    $script:soa    = @(Import-Csv (Join-Path $root 'register\statement-of-applicability.csv') -Encoding UTF8)
    $script:assets = @(Import-Csv (Join-Path $root 'register\asset-inventory.csv') -Encoding UTF8)
    $script:root = $root
    function Copy-Row($row) { $o = [ordered]@{}; foreach ($p in $row.PSObject.Properties) { $o[$p.Name] = $p.Value }; [pscustomobject]$o }
}

Describe 'Risk levels' {
    It 'maps <Score> to <Level>' -TestCases @(
        @{ Score = 1; Level = 'Low' }, @{ Score = 4; Level = 'Low' }, @{ Score = 5; Level = 'Medium' }, @{ Score = 9; Level = 'Medium' },
        @{ Score = 10; Level = 'High' }, @{ Score = 16; Level = 'High' }, @{ Score = 20; Level = 'Critical' }, @{ Score = 25; Level = 'Critical' }
    ) { Get-IsmsRiskLevel $Score | Should -Be $Level }
}

Describe 'Risk register' {
    It 'has no problems' { Test-IsmsRiskRegister $risks | Should -BeNullOrEmpty }
    It 'has unique risk IDs' { @($risks | Group-Object RiskId | Where-Object Count -gt 1) | Should -BeNullOrEmpty }
    It 'refers only to assets in the inventory' {
        $ids = $assets.AssetId
        foreach ($r in $risks) { foreach ($a in ($r.Assets -split '\s+')) { $ids | Should -Contain $a -Because "$($r.RiskId) uses $a" } }
    }
    It 'detects a wrong score' {
        $bad = Copy-Row $risks[0]; $bad.Score = '3'
        (Test-IsmsRiskRegister @($bad)) -join ' ' | Should -Match 'Score should be'
    }
    It 'detects a High risk that is only retained' {
        $bad = Copy-Row ($risks | Where-Object { [int]$_.Score -ge 10 } | Select-Object -First 1); $bad.Treatment = 'Retain'
        (Test-IsmsRiskRegister @($bad)) -join ' ' | Should -Match 'cannot be retained'
    }
    It 'detects residual risk higher than inherent risk' {
        $bad = Copy-Row $risks[0]; $bad.ResidualLikelihood = '5'; $bad.ResidualImpact = '5'; $bad.ResidualScore = '25'; $bad.ResidualLevel = 'Critical'
        $bad.Likelihood = '2'; $bad.Impact = '2'; $bad.Score = '4'; $bad.Level = 'Low'
        (Test-IsmsRiskRegister @($bad)) -join ' ' | Should -Match 'higher than the inherent'
    }
    It 'detects an out-of-range likelihood' {
        $bad = Copy-Row $risks[0]; $bad.Likelihood = '7'
        (Test-IsmsRiskRegister @($bad)) -join ' ' | Should -Match 'Likelihood must be 1 to 5'
    }
}

Describe 'Statement of Applicability' {
    It 'has exactly 93 controls' { $soa.Count | Should -Be 93 }
    It 'has no problems' { Test-IsmsSoa $soa $risks | Should -BeNullOrEmpty }
    It 'detects a missing control' {
        (Test-IsmsSoa @($soa | Select-Object -Skip 1) $risks) -join ' ' | Should -Match 'Clause 5 should have 37'
    }
    It 'detects a control that a risk needs but the SoA excludes' {
        $copy = @($soa | ForEach-Object { Copy-Row $_ })
        ($copy | Where-Object Control -eq '8.5').Applicable = 'No'
        (Test-IsmsSoa $copy $risks) -join ' ' | Should -Match 'control 8.5 is excluded'
    }
    It 'detects a reference to an unknown risk' {
        $copy = @($soa | ForEach-Object { Copy-Row $_ }); $copy[0].Reason = 'R99'
        (Test-IsmsSoa $copy $risks) -join ' ' | Should -Match 'unknown risk R99'
    }
    It 'detects Lab evidence without a link' {
        $copy = @($soa | ForEach-Object { Copy-Row $_ })
        ($copy | Where-Object Control -eq '5.16').Evidence = ''
        (Test-IsmsSoa $copy $risks) -join ' ' | Should -Match '5.16: Lab evidence needs a link'
    }
    It 'marks every identity control from the IAM projects as Lab evidence' {
        foreach ($c in '5.16', '5.18', '8.2', '8.5', '6.5') { ($soa | Where-Object Control -eq $c).EvidenceType | Should -Be 'Lab' }
    }
}

Describe 'Generated pages' {
    It '<Page> is up to date (run Export-IsmsRegisters.ps1)' -TestCases @(
        @{ Page = 'risk-register.md'; Kind = 'Risk' }, @{ Page = 'statement-of-applicability.md'; Kind = 'Soa' }
    ) {
        $expected = if ($Kind -eq 'Risk') { ConvertTo-IsmsRiskMarkdown $risks } else { ConvertTo-IsmsSoaMarkdown $soa }
        $actual = [IO.File]::ReadAllText((Join-Path $root "docs\$Page"))
        ($actual -replace "`r`n", "`n").TrimEnd() | Should -Be (($expected -replace "`r`n", "`n").TrimEnd())
    }
}

Describe 'Documents' {
    It 'has no broken relative links' {
        $broken = foreach ($f in Get-ChildItem $root -Recurse -Filter *.md | Where-Object FullName -notmatch '\\\.git\\') {
            $text = [IO.File]::ReadAllText($f.FullName)
            foreach ($m in [regex]::Matches($text, '\]\(([^)#]+?)(#[^)]*)?\)')) {
                $target = $m.Groups[1].Value
                if ($target -match '^(https?|mailto):') { continue }
                if (-not (Test-Path (Join-Path $f.DirectoryName $target))) { "$($f.Name) -> $target" }
            }
        }
        $broken | Should -BeNullOrEmpty
    }
    It 'contains no private tenant data' {
        $hits = Get-ChildItem $root -Recurse -File | Where-Object FullName -notmatch '\\(\.git|tests|reports)\\' |
            Select-String -Pattern 'bd5cc062', 'haxan', 'gmail', 'onmicrosoft', 'hassan ahmed' -SimpleMatch
        $hits | Should -BeNullOrEmpty
    }
}
