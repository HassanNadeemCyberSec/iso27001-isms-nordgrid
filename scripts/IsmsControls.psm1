# Automated control checks for the NordGrid ISMS (objectives O1 to O8). Windows PowerShell 5.1 compatible.
# The Measure-* functions only look at data that is passed in, so they can be tested without a tenant.
# Get-IcLiveSnapshot is the only function that talks to Microsoft Graph, and it only reads.

#region Helpers ---------------------------------------------------------------------------------

function ConvertTo-IcDate {
    <# Accepts a DateTime or an ISO 8601 string and returns UTC. Returns $null for empty values. #>
    param($Value)
    if ($null -eq $Value -or "$Value" -eq '') { return $null }
    if ($Value -is [datetime]) { return $Value.ToUniversalTime() }
    [datetime]::Parse("$Value", [Globalization.CultureInfo]::InvariantCulture,
        [Globalization.DateTimeStyles]::AssumeUniversal -bor [Globalization.DateTimeStyles]::AdjustToUniversal)
}

function Get-IcConfig {
    param([Parameter(Mandatory)][string]$Path)
    Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
}

function Test-IcAccountMatch {
    <# True if the UPN matches one of the wildcard patterns (for example breakglass0*@*). #>
    param([string]$Upn, [string[]]$Patterns)
    foreach ($p in $Patterns) { if ($p -and $Upn -like $p) { return $true } }
    $false
}

function New-IcResult {
    param($Objective, [string]$Status, [string]$Value, [string]$Target, [string]$Details, [string[]]$Items = @())
    [pscustomobject]@{
        Objective = $Objective.id
        Name      = $Objective.name
        Status    = $Status
        Value     = $Value
        Target    = $Target
        Controls  = $Objective.controls
        Risks     = $Objective.risks
        Owner     = $Objective.owner
        Action    = $Objective.action
        Details   = $Details
        Items     = @($Items)
    }
}

function Get-IcObjective {
    param($Config, [string]$Id)
    $o = @($Config.objectives | Where-Object id -eq $Id)[0]
    if (-not $o) { throw "Objective $Id is missing from the configuration" }
    $o
}

function Get-IcEnabledUsers {
    param($Snapshot)
    @($Snapshot.users | Where-Object { $_.accountEnabled -and "$($_.userType)" -ne 'Guest' })
}

#endregion

#region Checks ----------------------------------------------------------------------------------

function Measure-IcMfa {
    <#
        O1: share of enabled member accounts with at least one usable MFA method.
        A method only counts if the tenant's authentication methods policy allows it
        (a phone number registered while SMS is disabled is not usable).
    #>
    param($Snapshot, $Config)
    $o = Get-IcObjective $Config 'O1'
    $disabled = @($Snapshot.disabledMethodTypes)
    $usable = @($Config.mfaMethodTypes | Where-Object { $disabled -notcontains $_ })
    $users = Get-IcEnabledUsers $Snapshot
    if (-not $users.Count) { return New-IcResult $o 'Not measured' '' "$($Config.mfaTargetPercent)%" 'No enabled accounts found' }
    $unknown = @($users | Where-Object { $null -eq $_.mfaMethods })
    $without = @($users | Where-Object { $null -ne $_.mfaMethods -and -not @($_.mfaMethods | Where-Object { $usable -contains $_ }).Count })
    $blocked = @($without | Where-Object { @($_.mfaMethods | Where-Object { $disabled -contains $_ }).Count })
    $measured = $users.Count - $unknown.Count
    if (-not $measured) { return New-IcResult $o 'Not measured' '' "$($Config.mfaTargetPercent)%" 'Authentication methods could not be read (needs UserAuthenticationMethod.Read.All)' }
    $pct = [math]::Floor(100 * ($measured - $without.Count) / $measured)
    $status = if ($pct -ge $Config.mfaTargetPercent) { 'Met' } else { 'Not met' }
    $details = "$($measured - $without.Count) of $measured enabled accounts have an MFA method"
    if ($unknown.Count) { $details += "; $($unknown.Count) could not be read" }
    if ($disabled.Count) { $details += "; methods disabled by policy: $($disabled -join ', ')" }
    $items = @($without | ForEach-Object {
            if ($blocked -contains $_) { "$($_.displayName) (only methods disabled by policy)" } else { $_.displayName } })
    New-IcResult $o $status "$pct%" "$($Config.mfaTargetPercent)%" $details $items
}

function Measure-IcGlobalAdmins {
    <# O2: permanent Global Administrators, not counting break-glass accounts. #>
    param($Snapshot, $Config)
    $o = Get-IcObjective $Config 'O2'
    $target = "$($Config.globalAdminMin) to $($Config.globalAdminMax)"
    $admins = @($Snapshot.users | Where-Object {
            @($_.roles) -contains 'Global Administrator' -and -not (Test-IcAccountMatch $_.userPrincipalName $Config.breakGlassAccounts) })
    $n = $admins.Count
    $status = if ($n -ge $Config.globalAdminMin -and $n -le $Config.globalAdminMax) { 'Met' } else { 'Not met' }
    $other = @($Snapshot.nonUserGlobalAdmins).Count
    $details = "$n permanent Global Administrator(s) without break-glass"
    if ($other) { $details += "; $other assignment(s) to groups or apps"; $status = 'Not met' }
    New-IcResult $o $status "$n" $target $details @($admins | ForEach-Object displayName)
}

function Measure-IcLeavers {
    <# O3: leavers (HR status Terminated, or end date passed) whose account is still enabled. #>
    param($Snapshot, $Hr, $Config, [datetime]$AsOf)
    $o = Get-IcObjective $Config 'O3'
    if (-not @($Hr).Count) { return New-IcResult $o 'Not measured' '' '0' 'No HR file' }
    $today = $AsOf.ToUniversalTime().Date
    $leavers = @($Hr | Where-Object {
            $end = ConvertTo-IcDate $_.EndDate
            $_.Status -eq 'Terminated' -or ($end -and $end.Date -lt $today) })
    $enabled = @(foreach ($l in $leavers) {
            $u = @($Snapshot.users | Where-Object { "$($_.employeeId)" -eq "$($l.EmployeeId)" -and $_.accountEnabled })
            foreach ($x in $u) { "$($x.displayName) (employee $($l.EmployeeId), left $($l.EndDate))" }
        })
    $status = if ($enabled.Count) { 'Not met' } else { 'Met' }
    New-IcResult $o $status "$($enabled.Count)" '0' "$($leavers.Count) leaver(s) in HR, $($enabled.Count) still enabled" $enabled
}

function Measure-IcAccessReview {
    <# O4: access review items decided by the deadline (campaign date + accessReviewDeadlineDays). #>
    param([object[]]$Items, $Config)
    $o = Get-IcObjective $Config 'O4'
    if (-not @($Items).Count) { return New-IcResult $o 'Not measured' '' '100%' 'No access review file given (-AccessReviewPath)' }
    $late = New-Object System.Collections.Generic.List[string]
    $campaigns = @($Items | ForEach-Object CampaignId | Sort-Object -Unique)
    foreach ($i in $Items) {
        $m = [regex]::Match("$($i.CampaignId)", '\d{4}-\d{2}-\d{2}')
        if (-not $m.Success) { $late.Add("$($i.ItemId) (campaign has no date)"); continue }
        $deadline = (ConvertTo-IcDate $m.Value).AddDays($Config.accessReviewDeadlineDays)
        $on = ConvertTo-IcDate $i.ReviewedOn
        if (-not "$($i.Decision)".Trim()) { $late.Add("$($i.ItemId) (no decision)") }
        elseif (-not $on -or $on.Date -gt $deadline.Date) { $late.Add("$($i.ItemId) (decided after $($deadline.ToString('yyyy-MM-dd')))") }
    }
    $done = $Items.Count - $late.Count
    $pct = [math]::Floor(100 * $done / $Items.Count)
    $status = if ($pct -eq 100) { 'Met' } else { 'Not met' }
    New-IcResult $o $status "$pct%" '100%' "$done of $($Items.Count) items decided on time (campaign $($campaigns -join ', '))" $late.ToArray()
}

function Measure-IcOrphans {
    <# O5: enabled member accounts with no HR record, except approved exceptions. #>
    param($Snapshot, $Hr, $Config)
    $o = Get-IcObjective $Config 'O5'
    if (-not @($Hr).Count) { return New-IcResult $o 'Not measured' '' '0' 'No HR file' }
    $ids = @($Hr | ForEach-Object { "$($_.EmployeeId)" })
    $patterns = @($Config.hrExceptions | ForEach-Object account)
    $orphans = @(Get-IcEnabledUsers $Snapshot | Where-Object {
            -not (Test-IcAccountMatch $_.userPrincipalName $patterns) -and ($ids -notcontains "$($_.employeeId)" -or -not $_.employeeId) })
    $excepted = @(Get-IcEnabledUsers $Snapshot | Where-Object { Test-IcAccountMatch $_.userPrincipalName $patterns }).Count
    $status = if ($orphans.Count) { 'Not met' } else { 'Met' }
    New-IcResult $o $status "$($orphans.Count)" '0' "$($orphans.Count) account(s) without HR record; $excepted approved exception(s)" @($orphans | ForEach-Object displayName)
}

function Get-IcCredentials {
    param($Snapshot)
    foreach ($a in @($Snapshot.applications)) {
        foreach ($c in @($a.credentials)) {
            if (-not $c) { continue }
            [pscustomobject]@{
                App = "$($a.displayName)"; Type = "$($c.type)"; Name = "$($c.displayName)"
                Start = ConvertTo-IcDate $c.startDateTime; End = ConvertTo-IcDate $c.endDateTime
            }
        }
    }
}

function Measure-IcCredentialLifetime {
    <# O6: app secrets valid longer than maxSecretLifetimeDays, certificates longer than maxCertificateLifetimeDays. #>
    param($Snapshot, $Config, [datetime]$AsOf)
    $o = Get-IcObjective $Config 'O6'
    $now = $AsOf.ToUniversalTime()
    $creds = @(Get-IcCredentials $Snapshot | Where-Object { $_.End -and $_.End -ge $now })
    $long = @(foreach ($c in $creds) {
            $max = if ($c.Type -eq 'Certificate') { $Config.maxCertificateLifetimeDays } else { $Config.maxSecretLifetimeDays }
            if (-not $c.Start) { continue }
            $days = [math]::Round(($c.End - $c.Start).TotalDays)
            if ($days -gt $max) { "$($c.App): $($c.Type.ToLower()) valid $days days (limit $max)" }
        })
    $status = if ($long.Count) { 'Not met' } else { 'Met' }
    New-IcResult $o $status "$($long.Count)" '0' "$($creds.Count) active credential(s) checked; $($long.Count) longer than policy" $long
}

function Measure-IcExpiredCredentials {
    <# O7: expired app secrets or certificates still registered. Also lists credentials that expire soon. #>
    param($Snapshot, $Config, [datetime]$AsOf)
    $o = Get-IcObjective $Config 'O7'
    $now = $AsOf.ToUniversalTime()
    $all = @(Get-IcCredentials $Snapshot | Where-Object End)
    $expired = @($all | Where-Object { $_.End -lt $now } | ForEach-Object { "$($_.App): $($_.Type.ToLower()) expired $($_.End.ToString('yyyy-MM-dd'))" })
    $soon = @($all | Where-Object { $_.End -ge $now -and $_.End -le $now.AddDays($Config.credentialExpiryWarningDays) } |
            ForEach-Object { "$($_.App): $($_.Type.ToLower()) expires $($_.End.ToString('yyyy-MM-dd')) (warning)" })
    $status = if ($expired.Count) { 'Not met' } else { 'Met' }
    $details = "$($expired.Count) expired; $($soon.Count) expire within $($Config.credentialExpiryWarningDays) days"
    New-IcResult $o $status "$($expired.Count)" '0' $details @($expired + $soon)
}

function Measure-IcBreakGlass {
    <#
        O8: break-glass accounts that are enabled, excluded from every enforced Conditional Access policy
        and were tested within breakGlassTestMaxAgeDays (test record from a CSV: Account, TestedOn).
    #>
    param($Snapshot, [object[]]$Tests, $Config, [datetime]$AsOf)
    $o = Get-IcObjective $Config 'O8'
    $now = $AsOf.ToUniversalTime()
    $accounts = @($Snapshot.users | Where-Object { Test-IcAccountMatch $_.userPrincipalName $Config.breakGlassAccounts })
    $ca = $Snapshot.conditionalAccess
    $enforced = @(if ($ca -and $ca.readable) { $ca.policies | Where-Object { $_.state -eq 'enabled' } })
    $ready = 0
    $items = foreach ($a in $accounts) {
        $problems = New-Object System.Collections.Generic.List[string]
        if (-not $a.accountEnabled) { $problems.Add('disabled') }
        if (-not ($ca -and $ca.readable)) { $problems.Add('Conditional Access exclusion not verified (policies not readable)') }
        else {
            foreach ($p in $enforced) { if (@($p.excludedUserIds) -notcontains $a.id) { $problems.Add("not excluded from '$($p.displayName)'") } }
        }
        $last = @($Tests | Where-Object { Test-IcAccountMatch $a.userPrincipalName @("$($_.Account)") } |
                ForEach-Object { ConvertTo-IcDate $_.TestedOn } | Where-Object { $_ } | Sort-Object -Descending)[0]
        if (-not $last) { $problems.Add('no test record') }
        elseif (($now - $last).TotalDays -gt $Config.breakGlassTestMaxAgeDays) { $problems.Add("last test $($last.ToString('yyyy-MM-dd')) is too old") }
        if ($problems.Count) { "$($a.displayName): $($problems -join '; ')" } else { $ready++; "$($a.displayName): ready" }
    }
    $status = if ($ready -ge $Config.breakGlassTarget) { 'Met' } else { 'Not met' }
    $details = "$($accounts.Count) break-glass account(s) found, $ready ready"
    if ($ca -and $ca.readable) { $details += "; $($enforced.Count) enforced Conditional Access policy(ies)" }
    New-IcResult $o $status "$ready" "$($Config.breakGlassTarget)" $details @($items)
}

function Invoke-IcControlCheck {
    <# Runs all eight checks and returns one result per objective. #>
    param(
        [Parameter(Mandatory)]$Snapshot,
        [Parameter(Mandatory)]$Config,
        [object[]]$Hr = @(),
        [object[]]$AccessReview = @(),
        [object[]]$BreakGlassTests = @(),
        [Parameter(Mandatory)][datetime]$AsOf
    )
    @(
        Measure-IcMfa -Snapshot $Snapshot -Config $Config
        Measure-IcGlobalAdmins -Snapshot $Snapshot -Config $Config
        Measure-IcLeavers -Snapshot $Snapshot -Hr $Hr -Config $Config -AsOf $AsOf
        Measure-IcAccessReview -Items $AccessReview -Config $Config
        Measure-IcOrphans -Snapshot $Snapshot -Hr $Hr -Config $Config
        Measure-IcCredentialLifetime -Snapshot $Snapshot -Config $Config -AsOf $AsOf
        Measure-IcExpiredCredentials -Snapshot $Snapshot -Config $Config -AsOf $AsOf
        Measure-IcBreakGlass -Snapshot $Snapshot -Tests $BreakGlassTests -Config $Config -AsOf $AsOf
    )
}

#endregion

#region Report ----------------------------------------------------------------------------------

function ConvertTo-IcMarkdown {
    param([object[]]$Results, [string]$RunId, [string]$Source, [datetime]$AsOf, [string]$TenantName)
    $sb = New-Object System.Text.StringBuilder
    $met = @($Results | Where-Object Status -eq 'Met').Count
    $measured = @($Results | Where-Object Status -ne 'Not measured').Count
    [void]$sb.AppendLine("# ISMS control check $RunId")
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("$TenantName | as of $($AsOf.ToUniversalTime().ToString('yyyy-MM-dd HH:mm')) UTC | $Source | read-only")
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("**$met of $measured measured objectives met.** Objectives and targets: docs/05-objectives-and-metrics.md.")
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('| # | Objective | Result | Target | Status | Annex A | Risks | Action |')
    [void]$sb.AppendLine('|---|---|---|---|---|---|---|---|')
    foreach ($r in $Results) {
        $s = switch ($r.Status) { 'Met' { 'Met' } 'Not met' { '**Not met**' } default { $r.Status } }
        [void]$sb.AppendLine("| $($r.Objective) | $($r.Name) | $($r.Value) | $($r.Target) | $s | $($r.Controls) | $($r.Risks) | $($r.Action) |")
    }
    [void]$sb.AppendLine()
    [void]$sb.AppendLine('## Details')
    foreach ($r in $Results) {
        [void]$sb.AppendLine()
        [void]$sb.AppendLine("**$($r.Objective) $($r.Name):** $($r.Details)")
        foreach ($i in $r.Items) { [void]$sb.AppendLine("- $($i -replace '\|', '\|')") }
    }
    $sb.ToString()
}

#endregion

#region Live collector (Microsoft Graph, read-only) ----------------------------------------------

function Get-IcGraphAll {
    param([string]$Uri)
    $items = New-Object System.Collections.Generic.List[object]
    while ($Uri) {
        $r = Invoke-MgGraphRequest -Method GET -Uri $Uri
        foreach ($v in $r.value) { if ($v) { $items.Add($v) } }
        $Uri = $r['@odata.nextLink']
    }
    $items.ToArray()
}

function Get-IcLiveSnapshot {
    <# Reads users, MFA methods, Global Administrator assignments, app credentials and Conditional Access policies. #>
    $org = @(Get-IcGraphAll 'v1.0/organization?$select=displayName')[0]
    $raw = @(Get-IcGraphAll 'v1.0/users?$select=id,displayName,userPrincipalName,userType,accountEnabled,employeeId&$top=999')

    $gaUsers = New-Object System.Collections.Generic.List[string]
    $gaOther = New-Object System.Collections.Generic.List[string]
    $gaId = '62e90394-69f5-4237-9190-012177145e10'   # Global Administrator role template ID
    foreach ($ra in @(Get-IcGraphAll "v1.0/roleManagement/directory/roleAssignments?`$filter=roleDefinitionId eq '$gaId'&`$expand=principal")) {
        if ("$($ra.principal['@odata.type'])" -eq '#microsoft.graph.user') { $gaUsers.Add("$($ra.principalId)") } else { $gaOther.Add("$($ra.principalId)") }
    }

    $users = foreach ($u in $raw) {
        $mfa = $null
        if ("$($u.userType)" -ne 'Guest') {
            try { $mfa = @(Get-IcGraphAll "v1.0/users/$($u.id)/authentication/methods" | ForEach-Object { ("$($_['@odata.type'])" -replace '^#microsoft\.graph\.', '') -replace 'AuthenticationMethod$', '' }) }
            catch { Write-Verbose "Could not read methods for $($u.userPrincipalName): $($_.Exception.Message)" }
        }
        [pscustomobject]@{
            id = "$($u.id)"; displayName = "$($u.displayName)"; userPrincipalName = "$($u.userPrincipalName)"
            userType = "$($u.userType)"; accountEnabled = [bool]$u.accountEnabled
            employeeId = if ($u.employeeId) { "$($u.employeeId)" } else { $null }
            mfaMethods = $mfa
            roles = @(if ($gaUsers -contains "$($u.id)") { 'Global Administrator' })
        }
    }

    $apps = foreach ($a in @(Get-IcGraphAll 'v1.0/applications?$select=displayName,appId,passwordCredentials,keyCredentials')) {
        $creds = @(
            foreach ($p in @($a.passwordCredentials)) { if ($p) { [pscustomobject]@{ type = 'Secret'; displayName = "$($p.displayName)"; startDateTime = $p.startDateTime; endDateTime = $p.endDateTime } } }
            foreach ($k in @($a.keyCredentials)) { if ($k) { [pscustomobject]@{ type = 'Certificate'; displayName = "$($k.displayName)"; startDateTime = $k.startDateTime; endDateTime = $k.endDateTime } } }
        )
        [pscustomobject]@{ displayName = "$($a.displayName)"; appId = "$($a.appId)"; credentials = $creds }
    }

    # Methods switched off in the authentication methods policy (phone counts only if SMS or voice is on)
    $disabledTypes = New-Object System.Collections.Generic.List[string]
    try {
        $amp = Invoke-MgGraphRequest -Method GET -Uri 'v1.0/policies/authenticationMethodsPolicy'
        $state = @{}
        foreach ($c in @($amp.authenticationMethodConfigurations)) { $state["$($c.id)"] = "$($c.state)" }
        $map = @{ microsoftAuthenticator = @('MicrosoftAuthenticator'); fido2 = @('Fido2'); softwareOath = @('SoftwareOath'); phone = @('Sms', 'Voice') }
        foreach ($t in $map.Keys) {
            $known = @($map[$t] | Where-Object { $state.ContainsKey($_) })
            if ($known.Count -and -not @($known | Where-Object { $state[$_] -eq 'enabled' }).Count) { $disabledTypes.Add($t) }
        }
    }
    catch { Write-Verbose "Authentication methods policy not readable: $($_.Exception.Message)" }

    $ca = [pscustomobject]@{ readable = $false; policies = @() }
    try {
        $policies = foreach ($p in @(Get-IcGraphAll 'v1.0/identity/conditionalAccess/policies')) {
            $excluded = New-Object System.Collections.Generic.List[string]
            foreach ($id in @($p.conditions.users.excludeUsers)) { if ($id) { $excluded.Add("$id") } }
            foreach ($g in @($p.conditions.users.excludeGroups)) {
                if ($g) { foreach ($m in @(Get-IcGraphAll "v1.0/groups/$g/transitiveMembers?`$select=id")) { $excluded.Add("$($m.id)") } }
            }
            [pscustomobject]@{ displayName = "$($p.displayName)"; state = "$($p.state)"; excludedUserIds = $excluded.ToArray() }
        }
        $ca = [pscustomobject]@{ readable = $true; policies = @($policies) }
    }
    catch { Write-Verbose "Conditional Access policies not readable: $($_.Exception.Message)" }

    [pscustomobject]@{
        tenantName = "$($org.displayName)"
        snapshotDate = (Get-Date).ToUniversalTime().ToString('o')
        users = @($users)
        nonUserGlobalAdmins = $gaOther.ToArray()
        disabledMethodTypes = $disabledTypes.ToArray()
        applications = @($apps)
        conditionalAccess = $ca
    }
}

#endregion

Export-ModuleMember -Function ConvertTo-IcDate, Get-IcConfig, Test-IcAccountMatch, Measure-IcMfa, Measure-IcGlobalAdmins,
    Measure-IcLeavers, Measure-IcAccessReview, Measure-IcOrphans, Measure-IcCredentialLifetime, Measure-IcExpiredCredentials,
    Measure-IcBreakGlass, Invoke-IcControlCheck, ConvertTo-IcMarkdown, Get-IcLiveSnapshot
