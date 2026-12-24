<#
.SYNOPSIS
  Read-only, locale-independent Windows 10/11 Workstation & Laptop Health and Network Auditor.
.DESCRIPTION
  Collects structured UTF-8 JSON across 9 diagnostic domains plus deterministic P0/P1/P2 findings.
  Strictly read-only: performs zero system mutations. Uses CIM/Registry/Win32 APIs rather than
  localized CLI text scraping, enforces hard timeouts on every external probe, distinguishes
  skipped/non-admin/timeout checks from clean zeros, and redacts sensitive proxy/auth strings.
#>
[CmdletBinding()]
param(
    [ValidateRange(1, 8760)]
    [int]$LookbackHours = 24,
    [ValidateRange(1, 8)]
    [int]$ProbeTimeoutSec = 6,
    [switch]$SkipGpuWake,
    [switch]$SkipNetworkProbes,
    [switch]$Redact
)

$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference = 'SilentlyContinue'
try { [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false) } catch {}
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)

# ---------------------------------------------------------------------------
# Helpers: safe execution, hard timeouts, CIM wrapper, redaction, findings
# ---------------------------------------------------------------------------
$script:Findings = New-Object System.Collections.Generic.List[object]

function Get-RegVal {
    param([string]$Path, [string]$Name)
    if (-not (Test-Path $Path)) { return $null }
    $obj = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
    if ($null -eq $obj) { return $null }
    $prop = $obj.PSObject.Properties[$Name]
    if ($null -eq $prop) { return $null }
    return $prop.Value
}

function Redact-Text {
    param([string]$Text)
    if ([string]::IsNullOrEmpty($Text)) { return $Text }
    $t = $Text
    # Always redact URL credentials: scheme://user:pass@host and schemeless user:pass@host
    $t = [regex]::Replace($t, '([a-zA-Z][a-zA-Z0-9+\-.]*://)[^/\s@]+@', '$1<redacted>@')
    $t = [regex]::Replace($t, '(?<!\S)[A-Za-z0-9._%+\-]+:[^@\s/]+@(?=[A-Za-z0-9.\-\[])', '<redacted>@')
    # Always redact query-string tokens/keys/passwords
    $t = [regex]::Replace($t, '(?i)([?&](?:token|key|auth|secret|password|pass|sig|access_token|api_key)=)[^&\s"'']+', '$1<redacted>')
    # Always redact Tailscale auth keys, login links & emails
    $t = [regex]::Replace($t, 'tskey-[a-zA-Z0-9\-]+', '<redacted-tskey>')
    $t = [regex]::Replace($t, 'https://login\.tailscale\.com/a/[A-Za-z0-9]+', 'https://login.tailscale.com/a/<redacted>')
    $t = [regex]::Replace($t, '[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}', '<redacted-email>')
    if ($Redact) {
        # RFC1918 + Tailscale CGNAT IPv4
        $t = [regex]::Replace($t, '\b(10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3}|100\.(6[4-9]|[7-9]\d|1[01]\d|12[0-7])\.\d{1,3}\.\d{1,3})\b', '<redacted-ip>')
        # Tailscale IPv6 (fd7a:115c:a1e0::/48) and link-local IPv6 (fe80::/10)
        $t = [regex]::Replace($t, '(?i)\b(?:fd7a:115c:a1e0:[0-9a-f:]+|fe80:[0-9a-f:]+)\b', '<redacted-ipv6>')
        # Tailscale MagicDNS hostnames
        $t = [regex]::Replace($t, '(?i)\b[a-z0-9\-]+(?:\.[a-z0-9\-]+)*\.ts\.net\b', '<redacted-ts-host>')
        # Local user profile paths & current username/hostname
        $t = [regex]::Replace($t, '(?i)([A-Z]:\\Users\\)[^\\/\s"'']+', '$1<redacted-user>')
        if ($env:COMPUTERNAME) {
            $t = [regex]::Replace($t, "(?i)\b$([regex]::Escape($env:COMPUTERNAME))\b", '<redacted-host>')
        }
        if ($env:USERNAME) {
            $t = [regex]::Replace($t, "(?i)\b$([regex]::Escape($env:USERNAME))\b", '<redacted-user>')
        }
    }
    return $t
}

function Add-Finding {
    param(
        [ValidateSet('P0','P1','P2')][string]$Severity,
        [string]$Domain,
        [string]$Code,
        [string]$Summary,
        [string]$Evidence = ''
    )
    $script:Findings.Add([PSCustomObject]@{
        severity = $Severity
        domain   = $Domain
        code     = $Code
        summary  = (Redact-Text $Summary)
        evidence = (Redact-Text $Evidence)
    })
}

function Invoke-CimSafe {
    param(
        [string]$ClassName,
        [string]$Namespace = 'root\cimv2',
        [string]$Filter = '',
        [int]$TimeoutSec = 5
    )
    try {
        $params = @{
            Namespace           = $Namespace
            ClassName           = $ClassName
            OperationTimeoutSec = $TimeoutSec
            ErrorAction         = 'Stop'
        }
        if ($Filter) { $params['Filter'] = $Filter }
        $items = @(Get-CimInstance @params)
        return [ordered]@{ status = 'ok'; data = $items; error = $null }
    } catch {
        $msg = $_.Exception.Message
        $st = if ($msg -match '(?i)access.*denied|unauthorized|0x80070005|privilege') {
            'skipped_nonadmin'
        } elseif ($_.Exception -is [TimeoutException] -or $_.CategoryInfo.Category -eq 'OperationTimeout' -or $msg -match '(?i)timeout|timed out') {
            'timeout'
        } else {
            'unavailable'
        }
        return [ordered]@{ status = $st; data = @(); error = (Redact-Text $msg) }
    }
}

function Invoke-BoundedCommand {
    param(
        [string]$FilePath,
        [string[]]$ArgumentList = @(),
        [int]$TimeoutMs = 6000
    )
    $p = New-Object System.Diagnostics.Process
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $FilePath
        if ($ArgumentList -and $ArgumentList.Count -gt 0) {
            $escaped = $ArgumentList | ForEach-Object {
                if ($_ -match '[\s"]') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ }
            }
            $psi.Arguments = ($escaped -join ' ')
        }
        $psi.UseShellExecute = $false
        if ($FilePath -eq 'curl.exe') {
            foreach ($key in @('HTTP_PROXY','HTTPS_PROXY','ALL_PROXY','NO_PROXY')) {
                $psi.EnvironmentVariables.Remove($key)
            }
        }
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.StandardOutputEncoding = [System.Text.UTF8Encoding]::new($false)
        $psi.StandardErrorEncoding = [System.Text.UTF8Encoding]::new($false)
        $p.StartInfo = $psi
        $timer = [Diagnostics.Stopwatch]::StartNew()
        [void]$p.Start()
        $outTask = $p.StandardOutput.ReadToEndAsync()
        $errTask = $p.StandardError.ReadToEndAsync()
        $exited = $p.WaitForExit([Math]::Max(0, [int]($TimeoutMs - $timer.ElapsedMilliseconds)))
        $remaining = [Math]::Max(0, [int]($TimeoutMs - $timer.ElapsedMilliseconds))
        if ($exited -and [Threading.Tasks.Task]::WaitAll([Threading.Tasks.Task[]]@($outTask, $errTask), $remaining)) {
            $outText = $outTask.Result
            $errText = $errTask.Result
            return [ordered]@{
                timed_out = $false
                exit_code = [int]$p.ExitCode
                stdout    = $outText
                stderr    = $errText
            }
        } else {
            try { $p.Kill($true) } catch { try { $p.Kill() } catch {} }
            return [ordered]@{ timed_out = $true; exit_code = -1; stdout = ''; stderr = "TIMEOUT_${TimeoutMs}MS" }
        }
    } catch {
        return [ordered]@{ timed_out = $false; exit_code = -2; stdout = ''; stderr = $_.Exception.Message }
    } finally {
        try { $p.Dispose() } catch {}
    }
}

function Get-PowerSettingAcDword {
    param([string]$SchemeGuid, [string]$SubGroupGuid, [string]$SettingGuid)
    if ([string]::IsNullOrEmpty($SchemeGuid)) { return $null }
    $p = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\$SchemeGuid\$SubGroupGuid\$SettingGuid"
    $v = Get-RegVal $p 'ACSettingIndex'
    if ($null -ne $v) { return [int]$v }
    $dp = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\$SubGroupGuid\$SettingGuid\DefaultPowerSchemeValues\$SchemeGuid"
    $v2 = Get-RegVal $dp 'ACSettingIndex'
    if ($null -ne $v2) { return [int]$v2 }
    return $null
}

function Parse-IntOrNull {
    param($Value)
    if ($null -eq $Value) { return $null }
    $out = 0
    if ([int]::TryParse([string]$Value, [ref]$out)) { return $out }
    return $null
}

# Only an explicit empty result can be counted as zero. Other failures
# propagate to the audited domain, which records its error and a P1 finding.
function Get-AuditEvents {
    param([hashtable]$Filter, [int]$Limit)
    try {
        Get-WinEvent -FilterHashtable $Filter -MaxEvents $Limit -ErrorAction Stop
    } catch {
        if (($_.FullyQualifiedErrorId -split ',')[0] -ne 'NoMatchingEventsFound') { throw }
    }
}

# A machine need not have every vendor's driver. One absent provider must
# neither discard other events nor turn an unobserved log into a clean zero.
function Get-StorageEvents {
    param([string[]]$Providers, [int[]]$Ids, [datetime]$Since, [System.Collections.Generic.List[string]]$Skipped)
    $checked = @()
    $events = @()
    foreach ($provider in $Providers) {
        try {
            $filter = @{LogName='System'; ProviderName=$provider; Id=$Ids; StartTime=$Since}
            $events += @(Get-AuditEvents -Filter $filter -Limit 20)
            $checked += $provider
        } catch {
            $reason = if (($_.FullyQualifiedErrorId -split ',')[0] -eq 'NoMatchingProvidersFound') { 'absent' } else { 'unavailable' }
            $Skipped.Add("storage_provider:${provider}:$reason")
        }
    }
    return @{ checked=$checked; events=@($events | Sort-Object TimeCreated -Descending | Select-Object -First 20) }
}

# Negative evidence requires complete mode lists for all active displays.
function Get-Dci4kSupport {
    param($Connections, $Displays)
    $active = @($Connections | Where-Object { $_.active })
    if (-not $active.Count) { return $null }
    $complete = $true
    foreach ($monitor in $active) {
        $matchesForMonitor = @($Displays | Where-Object { $_.InstanceName -and $_.InstanceName -eq $monitor.instance })
        if ($matchesForMonitor.Count -ne 1 -or -not $matchesForMonitor[0].MonitorSourceModes) {
            $complete = $false
            continue
        }
        foreach ($mode in $matchesForMonitor[0].MonitorSourceModes) {
            if ($mode.HorizontalActivePixels -eq 4096 -and $mode.VerticalActivePixels -eq 2160) { return $true }
            if ($mode.HorizontalActivePixels -le 0 -or $mode.VerticalActivePixels -le 0) { $complete = $false }
        }
    }
    if ($complete) { return $false }
    return $null
}

function Invoke-Domain {
    param([string]$Name, [scriptblock]$Body)
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $res = & $Body
        $sw.Stop()
        $skipped = @()
        $st = 'ok'
        if ($res -is [System.Collections.IDictionary]) {
            if ($res.Contains('_skipped')) {
                $skipped = @($res['_skipped'])
                $res.Remove('_skipped')
            }
            if ($res.Contains('_status')) {
                $st = [string]$res['_status']
                $res.Remove('_status')
            } elseif ($skipped.Count -gt 0) {
                $st = 'partial'
            }
        }
        foreach ($mark in $skipped) {
            if ($mark -like '*:timeout' -and $mark -notmatch '^(winnat|tailscale_version|tailscale_status):') {
                Add-Finding 'P1' $Name 'CIM_QUERY_TIMEOUT' "CIM probe timed out ($mark)." ''
            }
        }
        return [ordered]@{
            status     = $st
            elapsed_ms = $sw.ElapsedMilliseconds
            skipped    = $skipped
            data       = $res
        }
    } catch {
        $sw.Stop()
        $errMsg = Redact-Text $_.Exception.Message
        Add-Finding 'P1' $Name 'DOMAIN_PROBE_ERROR' "Domain '$Name' threw an unexpected error during audit." $errMsg
        return [ordered]@{
            status     = 'error'
            elapsed_ms = $sw.ElapsedMilliseconds
            skipped    = @()
            error      = $errMsg
            data       = $null
        }
    }
}

# ---------------------------------------------------------------------------
# Provenance & Context (Never emit false greens on Session 0 / Non-Admin)
# ---------------------------------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
$sessionId = (Get-Process -Id $PID).SessionId
$osCim = Invoke-CimSafe -ClassName 'Win32_OperatingSystem'
$os = if ($osCim.status -eq 'ok' -and $osCim.data.Count -gt 0) { $osCim.data[0] } else { $null }
$bootTimeKnown = $false
if ($os -and $os.LastBootUpTime) {
    $bootTime = $os.LastBootUpTime
    $bootTimeKnown = $true
} else {
    Add-Finding 'P1' 'os_boot_servicing' 'WMI_OS_QUERY_FAILED' 'Win32_OperatingSystem CIM query failed; boot time approximated from TickCount64.' "$($osCim.status): $($osCim.error)"
    $bootTime = (Get-Date).AddMilliseconds(-1 * [Environment]::TickCount64)
}
$lookbackStart = (Get-Date).AddHours(-1 * [Math]::Abs($LookbackHours))
$eventSince = if ($bootTime -gt $lookbackStart) { $bootTime } else { $lookbackStart }

$report = [ordered]@{
    schema_version = '1.2'
    generated_at   = (Get-Date).ToString('o')
    mode           = 'read-only'
    provenance     = [ordered]@{
        hostname         = if ($Redact) { '<redacted-host>' } else { $env:COMPUTERNAME }
        current_user     = if ($Redact) { '<redacted-user>' } else { $env:USERNAME }
        os_caption       = if ($os) { $os.Caption } else { 'unavailable' }
        os_version       = if ($os) { $os.Version } else { [Environment]::OSVersion.Version.ToString() }
        os_build         = if ($os) { $os.BuildNumber } else { 'unknown' }
        last_boot        = $bootTime.ToString('o')
        boot_time_exact  = $bootTimeKnown
        uptime_hours     = [math]::Round(((Get-Date) - $bootTime).TotalHours, 2)
        is_admin         = $isAdmin
        session_id       = $sessionId
        powershell_ver   = $PSVersionTable.PSVersion.ToString()
        redacted         = [bool]$Redact
        skip_gpu_wake    = [bool]$SkipGpuWake
        hkcu_scope_note  = 'HKCU proxy and Run keys reflect current_user hive'
    }
    domains        = [ordered]@{}
    findings       = @()
    summary        = [ordered]@{}
}

# ---------------------------------------------------------------------------
# Domain 1: OS Boot, Servicing, Time Sync, Event Logs, BitLocker, VBS
# ---------------------------------------------------------------------------
$report.domains['os_boot_servicing'] = Invoke-Domain 'os_boot_servicing' {
    $skipped = New-Object System.Collections.Generic.List[string]
    $hiberboot = Get-RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' 'HiberbootEnabled'
    $pendCbs = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
    $pendWu  = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
    $pendRen = ($null -ne (Get-RegVal 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' 'PendingFileRenameOperations'))

    # Event Log health check (prevents silent false greens if System/Application logs are disabled)
    $evLogHealth = @()
    foreach ($ln in @('System', 'Application')) {
        try {
            $li = Get-WinEvent -ListLog $ln -EA Stop
            $evLogHealth += [ordered]@{ log = $ln; enabled = [bool]$li.IsEnabled; records = $li.RecordCount }
            if (-not $li.IsEnabled) {
                Add-Finding 'P1' 'os_boot_servicing' 'EVENT_LOG_DISABLED' "Windows Event Log '$ln' is disabled; event-based findings are blind." ''
            }
        } catch {
            $evLogHealth += [ordered]@{ log = $ln; enabled = 'unavailable'; records = $null }
            $skipped.Add("eventlog_${ln}:unavailable")
        }
    }

    $bootEvents = @()
    $ev100 = Get-AuditEvents -Filter @{LogName='Microsoft-Windows-Diagnostics-Performance/Operational'; Id=100} -Limit 3
    foreach ($e in $ev100) {
        $x = [xml]$e.ToXml()
        $m = @{}
        foreach ($n in $x.Event.EventData.Data) { $m[$n.Name] = $n.'#text' }
        $bootEvents += [ordered]@{
            time                 = $e.TimeCreated.ToString('o')
            boot_ms              = (Parse-IntOrNull $m['BootTime'])
            main_path_ms         = (Parse-IntOrNull $m['MainPathBootTime'])
            other_logon_init_ms  = (Parse-IntOrNull $m['OtherLogonInitActivityDuration'])
            user_logon_wait_ms   = (Parse-IntOrNull $m['UserLogonWaitDuration'])
            post_boot_ms         = (Parse-IntOrNull $m['BootPostBootTime'])
        }
    }

    $kp41 = @(Get-AuditEvents -Filter @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-Power'; Id=41; StartTime=$lookbackStart} -Limit 5)

    # NTP / Time Sync (locale-independent via w32time service + registry + System Time-Service events)
    $w32Svc = Get-Service -Name w32time -EA SilentlyContinue
    $w32Type = Get-RegVal 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters' 'Type'
    $w32Ntp  = Redact-Text ([string](Get-RegVal 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters' 'NtpServer'))
    $timeSyncEv = Get-AuditEvents -Filter @{LogName='System'; ProviderName='Microsoft-Windows-Time-Service'; Id=35,37,139,142,158} -Limit 3 |
        Select-Object -First 1

    $bitlocker = 'skipped_nonadmin'
    if (-not $isAdmin) {
        $skipped.Add('bitlocker:skipped_nonadmin')
    } elseif (-not (Get-Command Get-BitLockerVolume -EA SilentlyContinue)) {
        $bitlocker = 'unavailable'
        $skipped.Add('bitlocker:unavailable')
    } else {
        try {
            $vols = @(Get-BitLockerVolume -EA Stop | ForEach-Object {
                $pSt = [string]$_.ProtectionStatus
                $vSt = [string]$_.VolumeStatus
                if ($vSt -eq 'FullyEncrypted' -and $pSt -eq 'Off') {
                    Add-Finding 'P2' 'os_boot_servicing' 'BITLOCKER_SUSPENDED' "BitLocker protection is suspended on $($_.MountPoint)." "VolumeStatus=$vSt ProtectionStatus=$pSt"
                }
                [ordered]@{
                    mount_point       = [string]$_.MountPoint
                    protection_status = $pSt
                    volume_status     = $vSt
                    encryption_pct    = $_.EncryptionPercentage
                }
            })
            $bitlocker = $vols
        } catch {
            $bitlocker = 'unavailable'
            $skipped.Add('bitlocker:unavailable')
        }
    }

    $secureBoot = 'unavailable'
    if (Get-Command Confirm-SecureBootUEFI -EA SilentlyContinue) {
        try { $secureBoot = Confirm-SecureBootUEFI -EA Stop } catch { $secureBoot = 'unavailable' }
    }

    $dgCim = Invoke-CimSafe -Namespace 'root\Microsoft\Windows\DeviceGuard' -ClassName 'Win32_DeviceGuard'
    $dg = if ($dgCim.status -eq 'ok' -and $dgCim.data.Count -gt 0) { $dgCim.data[0] } else { $null }
    if ($dgCim.status -ne 'ok') { $skipped.Add("device_guard:$($dgCim.status)") }
    $vbsStatus = if ($dg) { [int]$dg.VirtualizationBasedSecurityStatus } else { $null }
    $hvciRunning = if ($dg -and $dg.SecurityServicesRunning) { ($dg.SecurityServicesRunning -contains 2) } else { $false }

    $restorePoints = 'skipped_nonadmin'
    if (-not $isAdmin) {
        $skipped.Add('restore_points:skipped_nonadmin')
    } elseif (-not (Get-Command Get-ComputerRestorePoint -EA SilentlyContinue)) {
        $restorePoints = 'unavailable'
        $skipped.Add('restore_points:unavailable')
    } else {
        try {
            $restorePoints = @(Get-ComputerRestorePoint -EA Stop).Count
        } catch {
            $restorePoints = 'unavailable'
            $skipped.Add('restore_points:unavailable')
        }
    }

    if ($hiberboot -eq 1 -and $kp41.Count -gt 0) {
        Add-Finding 'P1' 'os_boot_servicing' 'FAST_STARTUP_WITH_UNCLEAN_SHUTDOWN' 'Fast Startup (HiberbootEnabled=1) combined with unclean shutdowns (Kernel-Power #41) can preserve corrupt kernel/driver state.' "HiberbootEnabled=1, KP41=$($kp41.Count)"
    }
    if ($bootEvents.Count -gt 0 -and $null -ne $bootEvents[0].main_path_ms -and $bootEvents[0].main_path_ms -gt 60000) {
        Add-Finding 'P1' 'os_boot_servicing' 'SLOW_BOOT_MAINPATH' "Latest MainPathBootTime exceeded 60s ($($bootEvents[0].main_path_ms)ms)." "OtherLogonInit=$($bootEvents[0].other_logon_init_ms)ms"
    }
    if ($pendCbs -or $pendWu) {
        Add-Finding 'P2' 'os_boot_servicing' 'PENDING_REBOOT' 'System has pending CBS/Windows Update reboot flags.' "CBS=$pendCbs WU=$pendWu FileRename=$pendRen"
    }
    if ($w32Svc -and $w32Svc.Status -ne 'Running') {
        Add-Finding 'P1' 'os_boot_servicing' 'W32TIME_NOT_RUNNING' 'Windows Time service (w32time) is not running; clock skew can break TLS, OAuth, and VPNs.' "Status=$($w32Svc.Status)"
    }

    return [ordered]@{
        _skipped            = $skipped.ToArray()
        event_log_health    = $evLogHealth
        hiberboot_enabled   = $hiberboot
        pending_reboot_cbs  = $pendCbs
        pending_reboot_wu   = $pendWu
        pending_file_rename = $pendRen
        recent_boots        = $bootEvents
        kernel_power_41_cnt = $kp41.Count
        w32time_status      = if ($w32Svc) { [string]$w32Svc.Status } else { 'missing' }
        w32time_type        = $w32Type
        w32time_server      = $w32Ntp
        w32time_last_event  = if ($timeSyncEv) { "$($timeSyncEv.TimeCreated.ToString('o')) #$($timeSyncEv.Id)" } else { 'none' }
        bitlocker           = $bitlocker
        secure_boot         = $secureBoot
        vbs_status          = $vbsStatus
        hvci_running        = $hvciRunning
        restore_point_count = $restorePoints
    }
}

# ---------------------------------------------------------------------------
# Domain 2: Hardware Bus (WHEA), Storage SMART & I/O Errors, Battery
# ---------------------------------------------------------------------------
$report.domains['hardware_storage_bus'] = Invoke-Domain 'hardware_storage_bus' {
    $skipped = New-Object System.Collections.Generic.List[string]
    $disks = 'skipped_nonadmin'
    if (-not $isAdmin) {
        $skipped.Add('physical_disks_smart:skipped_nonadmin')
    } elseif (-not (Get-Command Get-PhysicalDisk -EA SilentlyContinue)) {
        $disks = 'unavailable'
        $skipped.Add('physical_disks_smart:unavailable')
    } else {
        try {
            $disks = @(Get-PhysicalDisk -EA Stop | ForEach-Object {
                $rel = Get-StorageReliabilityCounter -PhysicalDisk $_ -EA SilentlyContinue
                $d = [ordered]@{
                    model           = $_.FriendlyName
                    media_type      = [string]$_.MediaType
                    health_status   = [string]$_.HealthStatus
                    temp_c          = if ($rel) { $rel.Temperature } else { $null }
                    wear_pct        = if ($rel) { $rel.Wear } else { $null }
                    read_err_uncorr = if ($rel) { $rel.ReadErrorsUncorrected } else { $null }
                }
                if ($_.HealthStatus -ne 'Healthy') {
                    Add-Finding 'P0' 'hardware_storage_bus' 'DISK_UNHEALTHY' "Physical disk $($_.FriendlyName) reports HealthStatus=$($_.HealthStatus)." ''
                }
                if ($rel -and $null -ne $rel.ReadErrorsUncorrected -and $rel.ReadErrorsUncorrected -gt 0) {
                    Add-Finding 'P0' 'hardware_storage_bus' 'DISK_UNCORRECTED_READ_ERRORS' "Disk $($_.FriendlyName) reports $($rel.ReadErrorsUncorrected) uncorrected SMART read errors." ''
                }
                if ($rel -and $null -ne $rel.Wear -and $rel.Wear -ge 85) {
                    Add-Finding 'P1' 'hardware_storage_bus' 'SSD_HIGH_WEAR' "SSD $($_.FriendlyName) wear level is $($rel.Wear)%." ''
                }
                if ($rel -and $null -ne $rel.Temperature -and $rel.Temperature -ge 70) {
                    Add-Finding 'P1' 'hardware_storage_bus' 'DISK_HIGH_TEMP' "Disk $($_.FriendlyName) temperature is $($rel.Temperature)C (thermal throttling risk)." ''
                }
                $d
            })
        } catch {
            $disks = 'unavailable'
            $skipped.Add('physical_disks_smart:unavailable')
        }
    }

    $volumes = @(Get-Volume -EA SilentlyContinue | Where-Object { $_.DriveLetter -and $_.Size -gt 0 } | ForEach-Object {
        $dl = [string]$_.DriveLetter
        $freePct = [math]::Round(($_.SizeRemaining / $_.Size) * 100, 1)
        if ($freePct -lt 10) {
            Add-Finding 'P1' 'hardware_storage_bus' 'VOLUME_LOW_SPACE' "Volume ${dl}: has only ${freePct}% free space." ''
        }
        [ordered]@{
            drive    = $dl
            size_gb  = [math]::Round($_.Size / 1GB, 1)
            free_gb  = [math]::Round($_.SizeRemaining / 1GB, 1)
            free_pct = $freePct
            health   = [string]$_.HealthStatus
        }
    })

    # WHEA-Logger (#17/#18/#19) + Storage I/O across NVMe, SATA AHCI, Intel VMD, Disk, NTFS
    $hardware = Get-StorageEvents -Providers 'Microsoft-Windows-WHEA-Logger' -Ids 17,18,19 -Since $lookbackStart -Skipped $skipped
    $storage = Get-StorageEvents -Providers 'stornvme','storahci','iaStorAC','iaStorVD','disk','Ntfs' -Ids 7,51,55,129,153 -Since $lookbackStart -Skipped $skipped
    $whea = $hardware.events
    $storIo = $storage.events

    if ($whea.Count -gt 0) {
        Add-Finding 'P0' 'hardware_storage_bus' 'WHEA_HARDWARE_ERRORS' "Detected $($whea.Count) WHEA-Logger hardware/PCIe/CPU errors in last ${LookbackHours}h." "Latest=$($whea[0].TimeCreated.ToString('o')) #$($whea[0].Id)"
    }
    if ($storIo.Count -gt 0) {
        Add-Finding 'P0' 'hardware_storage_bus' 'STORAGE_IO_ERRORS' "Detected $($storIo.Count) storage/NTFS I/O errors (#7/#51/#55/#129/#153) in last ${LookbackHours}h." "Latest=$($storIo[0].ProviderName) #$($storIo[0].Id)"
    }

    $batCim = Invoke-CimSafe -ClassName 'Win32_Battery'
    if ($batCim.status -ne 'ok') { $skipped.Add("battery:$($batCim.status)") }
    $bat = if ($batCim.status -eq 'ok' -and $batCim.data.Count -gt 0) { $batCim.data[0] } else { $null }
    $batStatic = $null
    $batFull = $null
    if ($bat) {
        if (-not $isAdmin) {
            $skipped.Add('battery_wear_wmi:skipped_nonadmin')
        } else {
            $bsCim = Invoke-CimSafe -Namespace 'root\wmi' -ClassName 'BatteryStaticData'
            $bfCim = Invoke-CimSafe -Namespace 'root\wmi' -ClassName 'BatteryFullChargedCapacity'
            if ($bsCim.status -ne 'ok') { $skipped.Add("battery_static:$($bsCim.status)") }
            if ($bfCim.status -ne 'ok') { $skipped.Add("battery_full:$($bfCim.status)") }
            if ($bsCim.status -eq 'ok' -and $bsCim.data.Count -gt 0) { $batStatic = $bsCim.data[0] }
            if ($bfCim.status -eq 'ok' -and $bfCim.data.Count -gt 0) { $batFull = $bfCim.data[0] }
        }
    }
    $batHealthPct = if ($batStatic -and $batFull -and $batStatic.DesignedCapacity -gt 0) {
        [math]::Round(($batFull.FullChargedCapacity / $batStatic.DesignedCapacity) * 100, 1)
    } else { $null }

    return [ordered]@{
        _skipped             = $skipped.ToArray()
        disks                = $disks
        volumes              = $volumes
        whea_error_count     = if ($hardware.checked.Count) { $whea.Count } else { $null }
        storage_providers_checked = $storage.checked
        storage_io_err_count = if ($storage.checked.Count) { $storIo.Count } else { $null }
        battery              = if ($bat) {
            [ordered]@{
                status_code      = (Parse-IntOrNull $bat.BatteryStatus)
                ac_plugged       = ((Parse-IntOrNull $bat.BatteryStatus) -in @(2,6,7,8,9))
                charge_pct       = (Parse-IntOrNull $bat.EstimatedChargeRemaining)
                designed_mwh     = if ($batStatic) { $batStatic.DesignedCapacity } else { $null }
                full_charged_mwh = if ($batFull) { $batFull.FullChargedCapacity } else { $null }
                health_pct       = $batHealthPct
            }
        } else { $null }
    }
}

# ---------------------------------------------------------------------------
# Domain 3: Memory Commit/Pool, True Live CPU Clock, Power Mode & Thermals
# ---------------------------------------------------------------------------
$report.domains['memory_cpu_thermals_power'] = Invoke-Domain 'memory_cpu_thermals_power' {
    $skipped = New-Object System.Collections.Generic.List[string]
    $memCim = Invoke-CimSafe -ClassName 'Win32_PerfFormattedData_PerfOS_Memory'
    $memPerf = if ($memCim.status -eq 'ok' -and $memCim.data.Count -gt 0) { $memCim.data[0] } else { $null }
    if ($memCim.status -ne 'ok') { $skipped.Add("memory:$($memCim.status)") }

    $totalRamGb = if ($os -and $os.TotalVisibleMemorySize) { [math]::Round($os.TotalVisibleMemorySize / 1MB, 1) } else { $null }
    $freeRamGb  = if ($os -and $os.FreePhysicalMemory) { [math]::Round($os.FreePhysicalMemory / 1MB, 1) } else { $null }
    $commitPct  = if ($memPerf -and $memPerf.CommitLimit -gt 0) { [math]::Round(($memPerf.CommittedBytes / $memPerf.CommitLimit) * 100, 1) } else { $null }
    $nonPagedMb = if ($memPerf) { [math]::Round($memPerf.PoolNonpagedBytes / 1MB, 1) } else { $null }
    $pagedMb    = if ($memPerf) { [math]::Round($memPerf.PoolPagedBytes / 1MB, 1) } else { $null }

    if ($null -ne $commitPct -and $commitPct -ge 85) {
        Add-Finding 'P1' 'memory_cpu_thermals_power' 'HIGH_MEMORY_COMMIT' "Memory commit charge is ${commitPct}%." "NonPagedPool=${nonPagedMb}MB"
    }
    if ($null -ne $nonPagedMb -and $nonPagedMb -ge 2048) {
        Add-Finding 'P1' 'memory_cpu_thermals_power' 'NONPAGED_POOL_LEAK' "Kernel NonPaged Pool is unusually high (${nonPagedMb} MB)." ''
    }

    # True Live CPU Clock via Win32_PerfFormattedData_Counters_ProcessorInformation
    $cpuCim = Invoke-CimSafe -ClassName 'Win32_Processor'
    $cpu = if ($cpuCim.status -eq 'ok' -and $cpuCim.data.Count -gt 0) { $cpuCim.data[0] } else { $null }
    $cpuPerfCim = Invoke-CimSafe -ClassName 'Win32_PerfFormattedData_Counters_ProcessorInformation' -Filter "Name='_Total'"
    $cpuPerf = if ($cpuPerfCim.status -eq 'ok' -and $cpuPerfCim.data.Count -gt 0) { $cpuPerfCim.data[0] } else { $null }
    $logicalCpus = [Math]::Max(1, [Environment]::ProcessorCount)
    $baseMhz = if ($cpu -and $cpu.MaxClockSpeed -gt 0) { [int]$cpu.MaxClockSpeed } else { $null }
    if ($null -eq $baseMhz) {
        $why = if ($cpuCim.status -eq 'ok') { 'unavailable' } else { $cpuCim.status }
        $skipped.Add("cpu:$why")
    }
    if (-not $cpuPerf) {
        $why = if ($cpuPerfCim.status -eq 'ok') { 'unavailable' } else { $cpuPerfCim.status }
        $skipped.Add("cpu_perf:$why")
    }
    $pctPerf = if ($cpuPerf) { [double]$cpuPerf.PercentProcessorPerformance } else { $null }
    $trueMhz = if ($baseMhz -gt 0 -and $null -ne $pctPerf) { [math]::Round($baseMhz * $pctPerf / 100.0) } else { $null }
    $cpuUtil = if ($cpuPerf) { [double]$cpuPerf.PercentProcessorUtility } elseif ($cpu -and $null -ne $cpu.LoadPercentage) { [double]$cpu.LoadPercentage } else { $null }

    # Power Scheme & Win11 Modern Overlay Power Mode (100% locale-independent Registry GUIDs)
    $psRoot = 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes'
    $activeScheme = Get-RegVal $psRoot 'ActivePowerScheme'
    $overlayAc    = Get-RegVal $psRoot 'ActiveOverlayAcPowerScheme'

    $subProc  = '54533251-82be-4824-96c1-47b60b740d00'
    $subSleep = '238c9fa8-0aad-41ed-83f4-97be242c8f20'
    $subUsb   = '2a737441-1930-4402-8d77-b2bebba308a3'
    $procMinAc   = Get-PowerSettingAcDword $activeScheme $subProc '893dee8e-2bef-41e0-89c6-b55d0929964c'
    $procMaxAc   = Get-PowerSettingAcDword $activeScheme $subProc 'bc5038f7-23e0-4960-96da-33abaf5935ec'
    $boostModeAc = Get-PowerSettingAcDword $activeScheme $subProc 'be337238-0d82-4146-a960-4f3749d470c7'
    $standbyAc   = Get-PowerSettingAcDword $activeScheme $subSleep '29f6c1db-86da-48c5-9fdb-f2b67b1f44da'
    $hibernateAc = Get-PowerSettingAcDword $activeScheme $subSleep '9d7815a6-7ee4-497e-8888-515a05f02364'
    $usbSuspAc   = Get-PowerSettingAcDword $activeScheme $subUsb '48e6b7a6-50f5-4782-a5d4-53bb8f07e226'

    if ($procMinAc -eq 100) {
        Add-Finding 'P1' 'memory_cpu_thermals_power' 'CPU_MIN_STATE_100' 'AC Minimum Processor State is locked to 100%, causing unnecessary heat and fan noise on light workloads.' "Scheme=$activeScheme"
    }
    if ($overlayAc -eq 'ded574b5-45a0-4f42-8737-46345c09c238') {
        Add-Finding 'P2' 'memory_cpu_thermals_power' 'OVERLAY_BEST_PERFORMANCE' 'Windows 11 Power Mode overlay is set to Best Performance (overrides Balanced EPP and increases fan ramp).' "Overlay=$overlayAc"
    }

    $thermals = 'skipped_nonadmin'
    if (-not $isAdmin) {
        $skipped.Add('acpi_thermals:skipped_nonadmin')
    } else {
        $thCim = Invoke-CimSafe -Namespace 'root\wmi' -ClassName 'MSAcpi_ThermalZoneTemperature'
        if ($thCim.status -eq 'ok') {
            $thermals = @($thCim.data | ForEach-Object {
                [ordered]@{ zone = $_.InstanceName; temp_c = [math]::Round(($_.CurrentTemperature / 10.0) - 273.15, 1) }
            })
        } else {
            $thermals = $thCim.status
            $skipped.Add("acpi_thermals:$($thCim.status)")
        }
    }

    # S0 Modern Standby cycles (Kernel-Power #506/#507)
    $s0Cycles = @(Get-AuditEvents -Filter @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-Power'; Id=506,507; StartTime=$lookbackStart} -Limit 20)

    # Check if remote-access SSH host still has AC sleep/hibernate enabled
    $sshdSvc = Get-Service -Name 'sshd' -EA SilentlyContinue
    if ($sshdSvc -and $sshdSvc.StartType -eq 'Automatic' -and (($null -ne $standbyAc -and $standbyAc -gt 0) -or ($null -ne $hibernateAc -and $hibernateAc -gt 0))) {
        Add-Finding 'P2' 'memory_cpu_thermals_power' 'REMOTE_HOST_AC_SLEEP_ENABLED' 'OpenSSH server is Automatic while AC sleep/hibernate timeout is non-zero (can drop remote SSH access).' "StandbyAC=${standbyAc}s HibernateAC=${hibernateAc}s"
    }

    # Real 3-second process CPU delta sampler (catches sustained CPU storms missed by instant snapshots)
    $sampleSec = 3
    $snap1 = @{}
    foreach ($pr in @(Get-Process -EA SilentlyContinue)) {
        if ($null -ne $pr.CPU) { $snap1[$pr.Id] = [double]$pr.CPU }
    }
    Start-Sleep -Seconds $sampleSec
    $script:ProcCpuDeltaMap = @{}
    $deltaList = New-Object System.Collections.Generic.List[object]
    foreach ($pr in @(Get-Process -EA SilentlyContinue)) {
        if ($snap1.ContainsKey($pr.Id) -and $null -ne $pr.CPU) {
            $dSec = [double]$pr.CPU - $snap1[$pr.Id]
            if ($dSec -lt 0) { $dSec = 0 }
            $totPct = [math]::Round(($dSec / $sampleSec / $logicalCpus) * 100.0, 1)
            $script:ProcCpuDeltaMap[$pr.Id] = $totPct
            if ($dSec -ge 0.05) {
                $deltaList.Add([ordered]@{
                    name          = $pr.ProcessName
                    pid           = [int]$pr.Id
                    delta_cpu_s   = [math]::Round($dSec, 2)
                    total_cpu_pct = $totPct
                    threads       = $pr.Threads.Count
                    ws_mb         = [math]::Round($pr.WorkingSet64 / 1MB, 1)
                })
            }
        }
    }
    $topCpu = @($deltaList | Sort-Object { $_['delta_cpu_s'] } -Descending | Select-Object -First 8)
    $proxyCorePattern = '(?i)^(verge-mihomo|mihomo|clash.*|sing-box|v2ray|xray|falemon.*)$'
    foreach ($tp in $topCpu) {
        if ($tp.total_cpu_pct -ge 25.0 -and $tp.name -notmatch $proxyCorePattern) {
            Add-Finding 'P1' 'memory_cpu_thermals_power' 'SUSTAINED_HIGH_CPU_PROCESS' "Process '$($tp.name)' sustained $($tp.total_cpu_pct)% total CPU over ${sampleSec}s." "PID=$($tp.pid) Delta=$($tp.delta_cpu_s)s Threads=$($tp.threads)"
        }
    }

    return [ordered]@{
        _skipped          = $skipped.ToArray()
        ram_total_gb      = $totalRamGb
        ram_free_gb       = $freeRamGb
        commit_pct        = $commitPct
        nonpaged_pool_mb  = $nonPagedMb
        paged_pool_mb     = $pagedMb
        cpu_name          = if ($cpu -and $cpu.Name) { ([string]$cpu.Name).Trim() } else { $null }
        cpu_logical_cores = $logicalCpus
        cpu_base_mhz      = $baseMhz
        cpu_true_mhz      = $trueMhz
        cpu_util_pct      = if ($null -ne $cpuUtil) { [math]::Round($cpuUtil, 1) } else { $null }
        power_scheme_guid = $activeScheme
        overlay_ac_guid   = $overlayAc
        proc_min_ac_pct   = $procMinAc
        proc_max_ac_pct   = $procMaxAc
        boost_mode_ac     = $boostModeAc
        standby_ac_sec    = $standbyAc
        hibernate_ac_sec  = $hibernateAc
        usb_suspend_ac    = $usbSuspAc
        acpi_thermals     = $thermals
        s0_standby_events = $s0Cycles.Count
        top_cpu_procs     = $topCpu
    }
}

# ---------------------------------------------------------------------------
# Domain 4: Services, Scheduled Tasks, Startup Hygiene & Crash-Loop Detection
# ---------------------------------------------------------------------------
$report.domains['services_startup_stability'] = Invoke-Domain 'services_startup_stability' {
    $skipped = New-Object System.Collections.Generic.List[string]
    $svcCim = Invoke-CimSafe -ClassName 'Win32_Service' -Filter "StartMode='Auto' AND State!='Running'"
    $stoppedAuto = @()
    if ($svcCim.status -eq 'ok') {
        $stoppedAuto = @($svcCim.data | Where-Object { -not $_.DelayedAutoStart } | Select-Object -First 15 | ForEach-Object {
            [ordered]@{ name = $_.Name; state = $_.State; exit_code = [int]$_.ExitCode }
        })
    } else {
        $skipped.Add("stopped_auto_services:$($svcCim.status)")
    }

    $scmErrors = @(Get-AuditEvents -Filter @{LogName='System'; ProviderName='Service Control Manager'; Id=7000,7009,7011,7023,7031; StartTime=$eventSince} -Limit 20)
    if ($scmErrors.Count -gt 0) {
        Add-Finding 'P1' 'services_startup_stability' 'SCM_SERVICE_TIMEOUT_OR_CRASH' "Detected $($scmErrors.Count) Service Control Manager failure/timeout events since boot." "Latest=#$($scmErrors[0].Id) at $($scmErrors[0].TimeCreated.ToString('o'))"
    }

    # Crash-loop detector: restrict ProviderName & avoid double-counting .NET #1026 + AppError #1000
    $appErrs = @(Get-AuditEvents -Filter @{
        LogName      = 'Application'
        ProviderName = @('Application Error', 'Application Hang', '.NET Runtime')
        Id           = @(1000, 1002, 1026)
        StartTime    = $eventSince
    } -Limit 80)

    $crashTimesByExe = @{}
    foreach ($ae in $appErrs) {
        $exe = $null
        if ($ae.Id -in @(1000, 1002) -and $ae.Properties -and $ae.Properties.Count -gt 0 -and $ae.Properties[0].Value) {
            $exe = [string]$ae.Properties[0].Value
        }
        if ([string]::IsNullOrWhiteSpace($exe) -and -not [string]::IsNullOrEmpty($ae.Message)) {
            $m = [regex]::Match($ae.Message, '([A-Za-z0-9_\-\.]+\.exe)')
            if ($m.Success) { $exe = $m.Groups[1].Value }
        }
        if ([string]::IsNullOrWhiteSpace($exe)) { $exe = "Event#$($ae.Id)" }
        $exeKey = $exe.ToLowerInvariant()
        if (-not $crashTimesByExe.ContainsKey($exeKey)) {
            $crashTimesByExe[$exeKey] = [ordered]@{ name = $exe; timestamps = (New-Object System.Collections.Generic.List[datetime]) }
        }
        # Deduplicate companion .NET #1026 + Application Error #1000 logged within 3 seconds
        $isDup = $false
        foreach ($ts in $crashTimesByExe[$exeKey].timestamps) {
            if ([Math]::Abs(($ae.TimeCreated - $ts).TotalSeconds) -le 3) {
                $isDup = $true
                break
            }
        }
        if (-not $isDup) {
            $crashTimesByExe[$exeKey].timestamps.Add($ae.TimeCreated)
        }
    }
    $crashLoops = @()
    foreach ($k in $crashTimesByExe.Keys) {
        $cnt = $crashTimesByExe[$k].timestamps.Count
        if ($cnt -ge 3) {
            $pname = $crashTimesByExe[$k].name
            $crashLoops += [ordered]@{ process = $pname; count = $cnt }
            Add-Finding 'P0' 'services_startup_stability' 'PROCESS_CRASH_LOOP' "Process $pname crashed/hung $cnt times since boot (deduplicated)." ''
        }
    }

    # Failing enabled Scheduled Tasks (non-zero LastTaskResult excluding benign Task Scheduler codes)
    $benignTaskCodes = @('0x0','0x41300','0x41301','0x41303','0x41304','0x41306','0x41325','0x800710E0')
    $failedTasks = @()
    if (Get-Command Get-ScheduledTask -EA SilentlyContinue) {
        try {
            $failedTasks = @(Get-ScheduledTask -EA Stop | Where-Object { $_.State -eq 'Ready' -and $_.TaskPath -notlike '\Microsoft\Windows\*' } | ForEach-Object {
                $ti = Get-ScheduledTaskInfo -InputObject $_ -EA SilentlyContinue
                if ($ti -and $ti.LastRunTime -gt $lookbackStart) {
                    $hexCode = ('0x{0:X}' -f ([uint32]($ti.LastTaskResult -band 0xFFFFFFFF)))
                    if ($hexCode -notin $benignTaskCodes) {
                        [ordered]@{
                            task        = (Redact-Text ($_.TaskPath + $_.TaskName))
                            last_result = $hexCode
                            last_run    = $ti.LastRunTime.ToString('o')
                        }
                    }
                }
            } | Select-Object -First 10)
            if ($failedTasks.Count -gt 0) {
                Add-Finding 'P2' 'services_startup_stability' 'SCHEDULED_TASK_FAILURES' "Detected $($failedTasks.Count) non-Microsoft Scheduled Task(s) failing in last ${LookbackHours}h." (($failedTasks | Select-Object -First 3 | ForEach-Object { "$($_.task)=$($_.last_result)" }) -join '; ')
            }
        } catch {
            $skipped.Add('scheduled_tasks:unavailable')
        }
    } else {
        $skipped.Add('scheduled_tasks:unavailable')
    }

    $runCount = 0
    foreach ($rp in @('HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run')) {
        if (Test-Path $rp) {
            $props = (Get-ItemProperty $rp -EA SilentlyContinue).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' }
            $runCount += @($props).Count
        }
    }

    $restartApps = Get-RegVal 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon' 'RestartApps'
    if ($restartApps -eq 1) {
        Add-Finding 'P2' 'services_startup_stability' 'RESTART_APPS_ENABLED' 'Windows RestartApps=1 is enabled; previously open apps (including backup VPNs with startup disabled) can auto-relaunch after reboot.' ''
    }

    return [ordered]@{
        _skipped              = $skipped.ToArray()
        stopped_auto_services = $stoppedAuto
        scm_error_count       = $scmErrors.Count
        app_crash_total       = $appErrs.Count
        crash_loops           = $crashLoops
        failed_sched_tasks    = $failedTasks
        startup_run_count     = $runCount
        restart_apps_enabled  = ($restartApps -eq 1)
    }
}

# ---------------------------------------------------------------------------
# Domain 5: Drivers & PnP Health
# ---------------------------------------------------------------------------
$report.domains['drivers_pnp'] = Invoke-Domain 'drivers_pnp' {
    $badDevs = @()
    $disabledDevs = @()
    foreach ($dev in @(Get-PnpDevice -PresentOnly -EA Stop | Where-Object { $_.Status -ne 'OK' })) {
        $prob = [string]$dev.Problem
        $item = [ordered]@{
            status      = [string]$dev.Status
            problem     = $prob
            class       = [string]$dev.Class
            name        = (Redact-Text ([string]$dev.FriendlyName))
            instance_id = [string]$dev.InstanceId
        }
        if ($prob -eq 'CM_PROB_DISABLED') {
            $disabledDevs += $item
        } else {
            $badDevs += $item
        }
    }
    if ($badDevs.Count -gt 0) {
        Add-Finding 'P0' 'drivers_pnp' 'PNP_DEVICE_ERRORS' "Found $($badDevs.Count) present PnP device(s) in non-OK error state." (($badDevs | ForEach-Object { "$($_.name)($($_.problem))" }) -join '; ')
    }

    $pnp219 = @(Get-AuditEvents -Filter @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-PnP'; Id=219; StartTime=$eventSince} -Limit 15)
    if ($pnp219.Count -gt 0) {
        Add-Finding 'P1' 'drivers_pnp' 'KERNEL_PNP_219' "Detected $($pnp219.Count) driver load failure warnings (Kernel-PnP #219) since boot." ''
    }

    $usbReset = @(Get-AuditEvents -Filter @{LogName='System'; ProviderName='Microsoft-Windows-USB-USBHUB3'; Level=1,2,3; StartTime=$lookbackStart} -Limit 15)
    if ($usbReset.Count -ge 3) {
        Add-Finding 'P1' 'drivers_pnp' 'USBHUB3_RESETS' "Detected $($usbReset.Count) USBHUB3 errors/resets in last ${LookbackHours}h." ''
    }

    return [ordered]@{
        error_device_count    = $badDevs.Count
        error_devices         = $badDevs
        disabled_device_count = $disabledDevs.Count
        disabled_devices      = $disabledDevs
        kernel_pnp_219_cnt    = $pnp219.Count
        usbhub3_err_cnt       = $usbReset.Count
    }
}

# ---------------------------------------------------------------------------
# Domain 6: GPU, WDDM Parity, Multi-Monitor & Multimedia
# ---------------------------------------------------------------------------
$report.domains['gpu_display_multimedia'] = Invoke-Domain 'gpu_display_multimedia' {
    $skipped = New-Object System.Collections.Generic.List[string]
    $gpuCim = Invoke-CimSafe -ClassName 'Win32_VideoController'
    $gpus = @()
    if ($gpuCim.status -eq 'ok') {
        $gpus = @($gpuCim.data | ForEach-Object {
            $ver = [string]$_.DriverVersion
            $major = if ($ver -match '^(\d+)\.') { [int]$Matches[1] } else { 0 }
            $pnpId = [string]$_.PNPDeviceID
            [ordered]@{
                name         = $_.Name
                pnp_id       = $pnpId
                is_pci       = ($pnpId -match '^PCI\\')
                status       = $_.Status
                error_code   = [int]$_.ConfigManagerErrorCode
                driver_ver   = $ver
                wddm_major   = $major
                res_w        = [int]$_.CurrentHorizontalResolution
                res_h        = [int]$_.CurrentVerticalResolution
                refresh_hz   = [int]$_.CurrentRefreshRate
            }
        })
    } else {
        $skipped.Add("video_controllers:$($gpuCim.status)")
    }

    # Detect WDDM major version mismatch strictly across PCI physical GPUs
    $physMajors = @($gpus | Where-Object { $_.is_pci -and $_.wddm_major -gt 20 } | Select-Object -ExpandProperty wddm_major -Unique)
    if ($physMajors.Count -gt 1) {
        Add-Finding 'P0' 'gpu_display_multimedia' 'WDDM_GENERATION_MISMATCH' 'Multiple physical PCI GPUs have mismatched WDDM driver generations, a primary cause of hybrid-graphics Watchdog crashes.' ($physMajors -join ' vs ')
    }

    # Watchdog & Minidump folders have Admin-only ACLs; never emit false 0 when non-admin
    $wdTotal = 'skipped_nonadmin'
    $wdSinceBoot = 'skipped_nonadmin'
    $mdSinceBoot = 'skipped_nonadmin'
    if (-not $isAdmin) {
        $skipped.Add('crash_dumps:skipped_nonadmin')
    } else {
        $wdTotal = $wdSinceBoot = $mdSinceBoot = $null
        if (-not $bootTimeKnown) { $skipped.Add('crash_dumps:boot_time_unknown') }
        foreach ($kind in 'watchdog','minidump') {
            $folder = if ($kind -eq 'watchdog') { 'LiveKernelReports\WATCHDOG' } else { 'Minidump' }
            try {
                $allDumps = @(Get-ChildItem -LiteralPath (Join-Path $env:SystemRoot $folder) -File -Filter '*.dmp' -EA Stop)
            } catch {
                $skipped.Add("${kind}:unavailable")
                continue
            }
            if ($kind -eq 'watchdog') { $wdTotal = $allDumps.Count }
            if (-not $bootTimeKnown) { continue }
            $recentDumps = @($allDumps | Where-Object { $_.LastWriteTime -gt $bootTime })
            if ($kind -eq 'watchdog') {
                $wdSinceBoot = $recentDumps.Count
                $code = 'GPU_WATCHDOG_DUMP_NEW'
            } else {
                $mdSinceBoot = $recentDumps.Count
                $code = 'BSOD_MINIDUMP_NEW'
            }
            if ($recentDumps.Count) {
                Add-Finding 'P0' 'gpu_display_multimedia' $code "Detected $($recentDumps.Count) new $kind dump(s) since last boot." (($recentDumps | Select-Object -First 3 -ExpandProperty Name) -join ', ')
            }
        }
    }

    # Bounded vulkaninfo check (catches wedged ICDs without hanging)
    $vkStatus = 'not_installed'
    if ($SkipGpuWake) {
        $vkStatus = 'skipped_gpu_wake'
        $skipped.Add('vulkaninfo:skipped_gpu_wake')
    } elseif (Get-Command vulkaninfo.exe -EA SilentlyContinue) {
        $vk = Invoke-BoundedCommand -FilePath 'vulkaninfo.exe' -ArgumentList @('--summary') -TimeoutMs ($ProbeTimeoutSec * 1000)
        if ($vk.timed_out) {
            $vkStatus = 'timeout'
            Add-Finding 'P0' 'gpu_display_multimedia' 'VULKANINFO_HUNG' "vulkaninfo --summary timed out after ${ProbeTimeoutSec}s (indicates wedged GPU/ICD driver)." ''
        } elseif ($vk.exit_code -eq 0) {
            $vkStatus = 'ok'
        } else {
            $vkStatus = "exit_$($vk.exit_code)"
        }
    }

    # Bounded nvidia-smi (optional skip to avoid waking D3cold dGPU on battery)
    $nvData = 'not_present'
    if ($SkipGpuWake) {
        $nvData = 'skipped_gpu_wake'
        $skipped.Add('nvidia_smi:skipped_gpu_wake')
    } elseif (Get-Command nvidia-smi.exe -EA SilentlyContinue) {
        $nv = Invoke-BoundedCommand -FilePath 'nvidia-smi.exe' -ArgumentList @('--query-gpu=name,driver_version,pstate,temperature.gpu,power.draw,power.limit,pcie.link.gen.current,pcie.link.width.current,utilization.gpu,memory.used,memory.total','--format=csv,noheader') -TimeoutMs ($ProbeTimeoutSec * 1000)
        if ($nv.timed_out) {
            $nvData = 'timeout'
            Add-Finding 'P0' 'gpu_display_multimedia' 'NVIDIA_SMI_HUNG' "nvidia-smi timed out after ${ProbeTimeoutSec}s (indicates wedged dGPU or driver lock)." ''
        } elseif ($nv.exit_code -eq 0) {
            $nvData = $nv.stdout.Trim()
            # Check for idle dGPU stuck in P0 with high power draw (>= 18W at < 15% GPU utilization)
            foreach ($nvLine in ($nvData -split "`r?`n")) {
                $cols = @($nvLine -split ',' | ForEach-Object { $_.Trim() })
                if ($cols.Count -ge 9) {
                    $nvPstate = $cols[2]
                    $nvPowM = [regex]::Match($cols[4], '(\d+(?:\.\d+)?)')
                    $nvUtilM = [regex]::Match($cols[8], '(\d+(?:\.\d+)?)')
                    if ($nvPstate -eq 'P0' -and $nvPowM.Success -and $nvUtilM.Success) {
                        $nvPowW = [double]$nvPowM.Groups[1].Value
                        $nvUtil = [double]$nvUtilM.Groups[1].Value
                        if ($nvUtil -lt 15 -and $nvPowW -ge 18) {
                            Add-Finding 'P2' 'gpu_display_multimedia' 'DGPU_IDLE_HIGH_POWER' "Discrete GPU ($($cols[0])) is in P0 at ${nvPowW}W despite low utilization (${nvUtil}%)." "Temp=$($cols[3])C"
                        }
                    }
                }
            }
        } else {
            $nvData = "exit_$($nv.exit_code)"
        }
    }

    # Background overlay / recording / leftover audio bloat processes
    $overlayProcs = @(Get-Process -EA SilentlyContinue | Where-Object { $_.ProcessName -match '^(NVIDIA Overlay|AMDRSServ|AMDRSSrcExt|Nahimic3)$' } | ForEach-Object {
        [ordered]@{ name = $_.ProcessName; pid = [int]$_.Id; ws_mb = [math]::Round($_.WorkingSet64 / 1MB, 1) }
    })
    $nahSvc = Get-Service -Name 'NahimicService' -EA SilentlyContinue
    $hasLeftoverNahimic = (@($overlayProcs | Where-Object { $_.name -eq 'Nahimic3' }).Count -gt 0 -and $nahSvc -and $nahSvc.StartType -eq 'Disabled')
    if ($overlayProcs.Count -ge 3 -or $hasLeftoverNahimic) {
        Add-Finding 'P2' 'gpu_display_multimedia' 'BLOAT_OVERLAY_RUNNING' "Detected $($overlayProcs.Count) background overlay/recording/audio process(es) that can keep GPUs awake or add idle fan noise." (($overlayProcs | Select-Object -ExpandProperty name -Unique) -join ', ')
    }

    # Monitors & EDID out-of-range check (root\wmi requires Admin)
    $monitors = 'skipped_nonadmin'
    $edidModes = 'skipped_nonadmin'
    $anyMonitorSupportsDci4k = $null
    if (-not $isAdmin) {
        $skipped.Add('monitors_edid_wmi:skipped_nonadmin')
    } else {
        $monCim = Invoke-CimSafe -Namespace 'root\wmi' -ClassName 'WmiMonitorConnectionParams'
        if ($monCim.status -eq 'ok') {
            $monitors = @($monCim.data | ForEach-Object {
                [ordered]@{ instance = $_.InstanceName; active = $_.Active; tech_code = [int]$_.VideoOutputTechnology }
            })
        } else {
            $monitors = $monCim.status
            $skipped.Add("monitors_wmi:$($monCim.status)")
        }

        $edidCim = Invoke-CimSafe -Namespace 'root\wmi' -ClassName 'WmiMonitorListedSupportedSourceModes'
        if ($edidCim.status -eq 'ok') {
            $edidModes = @{}
            foreach ($em in $edidCim.data) {
                $largest = $em.MonitorSourceModes | Sort-Object HorizontalActivePixels, VerticalActivePixels -Descending | Select-Object -First 1
                if ($largest -and $em.InstanceName) {
                    $edidModes[$em.InstanceName] = "$($largest.HorizontalActivePixels)x$($largest.VerticalActivePixels)"
                }
            }
            $anyMonitorSupportsDci4k = Get-Dci4kSupport $monitors $edidCim.data
            if ($null -eq $anyMonitorSupportsDci4k) { $skipped.Add('edid_modes:incomplete') }
        } else {
            $edidModes = $edidCim.status
            $skipped.Add("edid_wmi:$($edidCim.status)")
        }
    }

    foreach ($g in $gpus) {
        if ($g.res_w -eq 4096 -and $g.res_h -eq 2160 -and $null -ne $anyMonitorSupportsDci4k -and $anyMonitorSupportsDci4k -eq $false) {
            Add-Finding 'P1' 'gpu_display_multimedia' 'DCI_4K_OUT_OF_RANGE_RISK' "Adapter $($g.name) is driving 4096x2160 (DCI 4K) while no connected monitor EDID advertises 4096x2160." ''
        }
    }

    $s1Display = if ($sessionId -eq 0) { 'skipped_session0' } else { 'interactive_session' }
    if ($sessionId -eq 0) { $skipped.Add('session1_ccd:skipped_session0') }

    return [ordered]@{
        _skipped            = $skipped.ToArray()
        gpus                = $gpus
        watchdog_total      = $wdTotal
        watchdog_since_boot = $wdSinceBoot
        minidump_since_boot = $mdSinceBoot
        vulkaninfo_status   = $vkStatus
        nvidia_smi          = $nvData
        monitors            = $monitors
        edid_max_res        = $edidModes
        dci4k_supported     = $anyMonitorSupportsDci4k
        session1_ccd_status = $s1Display
        overlay_bloat_procs = $overlayProcs
    }
}

# ---------------------------------------------------------------------------
# Domain 7: Security, Defender & Windows Update Drift
# ---------------------------------------------------------------------------
$report.domains['security_updates'] = Invoke-Domain 'security_updates' {
    $skipped = New-Object System.Collections.Generic.List[string]
    $mp = $null
    if (Get-Command Get-MpComputerStatus -EA SilentlyContinue) {
        try { $mp = Get-MpComputerStatus -EA Stop } catch { $skipped.Add('defender_status:unavailable') }
    } else {
        $skipped.Add('defender_status:unavailable')
    }
    $sigAgeDays = if ($mp -and $mp.AntivirusSignatureLastUpdated) { [math]::Round(((Get-Date) - $mp.AntivirusSignatureLastUpdated).TotalDays, 1) } else { $null }
    if ($null -ne $sigAgeDays -and $sigAgeDays -gt 7) {
        Add-Finding 'P1' 'security_updates' 'DEFENDER_SIG_STALE' "Defender antivirus signatures are ${sigAgeDays} days old." ''
    }

    $wuFails = @(Get-AuditEvents -Filter @{LogName='System'; ProviderName='Microsoft-Windows-WindowsUpdateClient'; Id=20; StartTime=$lookbackStart} -Limit 10)
    if ($wuFails.Count -gt 0) {
        Add-Finding 'P2' 'security_updates' 'WINDOWS_UPDATE_FAILURES' "Detected $($wuFails.Count) Windows Update installation failure(s) (#20) in last ${LookbackHours}h." ''
    }

    $wuServer = Get-RegVal 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' 'WUServer'

    return [ordered]@{
        _skipped           = $skipped.ToArray()
        defender_realtime  = if ($mp) { $mp.RealTimeProtectionEnabled } else { 'unavailable' }
        defender_tamper    = if ($mp) { $mp.IsTamperProtected } else { 'unavailable' }
        defender_sig_age_d = $sigAgeDays
        wu_fail_count      = $wuFails.Count
        wsus_policy_server = if ($wuServer) { (Redact-Text ([string]$wuServer)) } else { $null }
    }
}

# ---------------------------------------------------------------------------
# Domain 8: Network, Proxy Consistency, WinNAT Ports, DNS, TLS & Firewall
# ---------------------------------------------------------------------------
$report.domains['network_proxy_tls'] = Invoke-Domain 'network_proxy_tls' {
    $skipped = New-Object System.Collections.Generic.List[string]
    $adapters = @(Get-NetAdapter -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' } | ForEach-Object {
        [ordered]@{ name = $_.Name; desc = $_.InterfaceDescription; link_speed = $_.LinkSpeed }
    })
    $profiles = @(Get-NetConnectionProfile -EA SilentlyContinue | ForEach-Object {
        if ($_.NetworkCategory -eq 'Public' -and $_.IPv4Connectivity -eq 'Internet') {
            Add-Finding 'P2' 'network_proxy_tls' 'NIC_PUBLIC_PROFILE' "Internet adapter '$($_.InterfaceAlias)' is on Public network profile (blocks LAN ping/discovery/SMB)." ''
        }
        [ordered]@{
            iface    = $_.InterfaceAlias
            name     = if ($Redact) { '<redacted-ssid>' } else { $_.Name }
            category = [string]$_.NetworkCategory
            ipv4     = [string]$_.IPv4Connectivity
        }
    })

    # Proxy Consistency: WinINET (multi-scheme), PAC, WinHTTP, and Env Vars
    $inetPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
    $proxyEn = [int](Get-RegVal $inetPath 'ProxyEnable')
    $rawProxySrv = [string](Get-RegVal $inetPath 'ProxyServer')
    $proxySrv = if ($rawProxySrv) { 'configured' } else { 'unset' }
    $autoConfigUrl = if (Get-RegVal $inetPath 'AutoConfigURL') { 'configured' } else { 'unset' }

    # Parse target proxy endpoint for probing (supports bare host:port, http://, https=, http=, socks=)
    $probeProxyUrl = $null
    $localProxyPort = $null
    if ($proxyEn -eq 1 -and -not [string]::IsNullOrWhiteSpace($rawProxySrv)) {
        $chosen = $rawProxySrv.Trim()
        $schemePrefix = 'http://'
        if ($chosen -match ';') {
            $parts = $chosen -split ';'
            $httpsPart = $parts | Where-Object { $_ -match '^https=' } | Select-Object -First 1
            $httpPart  = $parts | Where-Object { $_ -match '^http=' }  | Select-Object -First 1
            $socksPart = $parts | Where-Object { $_ -match '^socks=' } | Select-Object -First 1
            if ($httpsPart) { $chosen = $httpsPart -replace '^https=', '' }
            elseif ($httpPart) { $chosen = $httpPart -replace '^http=', '' }
            elseif ($socksPart) { $chosen = $socksPart -replace '^socks=', ''; $schemePrefix = 'socks5h://' }
        } elseif ($chosen -match '^socks=') {
            $chosen = $chosen -replace '^socks=', ''
            $schemePrefix = 'socks5h://'
        } elseif ($chosen -match '^https?=') {
            $chosen = $chosen -replace '^https?=', ''
        }
        # Never place credentials, paths or arbitrary options in process arguments.
        if ($chosen -match '\A(?:(https?|socks5h?)://)?([a-z0-9._-]+|\[[0-9a-f:]+\]):([0-9]{1,5})\z' -and
            [int]$Matches[3] -gt 0 -and [int]$Matches[3] -le 65535) {
            if ($Matches[1]) { $schemePrefix = "$($Matches[1])://" }
            $probeProxyUrl = "$schemePrefix$($Matches[2]):$($Matches[3])"
            if ($Matches[2] -in @('127.0.0.1', 'localhost', '[::1]')) {
                $localProxyPort = [int]$Matches[3]
            }
        } else {
            $skipped.Add('proxy_endpoint:unsupported_or_private')
        }
    }

    $proxyAlive = $null
    if ($null -ne $localProxyPort) {
        # Query before filtering. An unavailable listener table is not an empty one.
        try {
            $listeners = @(Get-NetTCPConnection -State Listen -ErrorAction Stop)
            $proxyAlive = @($listeners | Where-Object { $_.LocalPort -eq $localProxyPort }).Count -gt 0
        } catch {
            $proxyAlive = $null
            $skipped.Add('proxy_listener:unavailable')
        }
        if ($proxyAlive -eq $false) {
            Add-Finding 'P0' 'network_proxy_tls' 'DEAD_SYSTEM_PROXY' "System proxy is enabled ($proxySrv) but no local process is listening on port $localProxyPort." ''
        }
    }

    # WinHTTP system proxy presence (binary blob byte 8 bit 0x02 = manual proxy)
    $winHttpBytes = Get-RegVal 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Internet Settings\Connections' 'WinHttpSettings'
    $winHttpManualProxy = ($winHttpBytes -and $winHttpBytes.Length -gt 8 -and (($winHttpBytes[8] -band 0x02) -ne 0))

    # Proxy environment variables (always redacted)
    $proxyEnv = [ordered]@{}
    foreach ($evName in @('HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY', 'NO_PROXY')) {
        $val = [Environment]::GetEnvironmentVariable($evName)
        if ($val) { $proxyEnv[$evName] = 'configured' }
    }

    # WinNAT / Hyper-V / WSL2 excluded TCP port ranges (locale-independent numeric pair parsing)
    $excludedRanges = @()
    $excludedPortTotal = $null
    if (Get-Command netsh.exe -EA SilentlyContinue) {
        $rNat = Invoke-BoundedCommand -FilePath 'netsh.exe' -ArgumentList @('interface','ipv4','show','excludedportrange','protocol=tcp') -TimeoutMs 4000
        if ($rNat.timed_out) {
            $skipped.Add('winnat:timeout')
            Add-Finding 'P1' 'network_proxy_tls' 'WINNAT_TIMEOUT' 'Excluded TCP port query timed out.' ''
        } elseif ($rNat.exit_code -ne 0 -or -not $rNat.stdout.Trim()) {
            $skipped.Add('winnat:unavailable')
        } else {
            $excludedPortTotal = 0
            foreach ($line in ($rNat.stdout -split "`r?`n")) {
                if ($line -match '^\s*(\d+)\s+(\d+)\s*') {
                    $sPort = [int]$Matches[1]; $ePort = [int]$Matches[2]
                    if ($ePort -ge $sPort -and $ePort -le 65535) {
                        $excludedRanges += "${sPort}-${ePort}"
                        $excludedPortTotal += ($ePort - $sPort + 1)
                        if ($null -ne $localProxyPort -and $localProxyPort -ge $sPort -and $localProxyPort -le $ePort) {
                            Add-Finding 'P1' 'network_proxy_tls' 'WINNAT_PORT_CONFLICT' "Configured local proxy port $localProxyPort falls inside WinNAT excluded range ${sPort}-${ePort}." ''
                        }
                    }
                }
            }
        }
    } else { $skipped.Add('winnat:unavailable') }

    # Active IPv4 DNS servers (detect stale 127.0.0.1 / 198.18.x.x fake-IP DNS without local UDP/53 listener)
    $dnsServers = @()
    $upIfaces = @($adapters | ForEach-Object { $_.name })
    $hasLocalDns = [bool](Get-NetUDPEndpoint -LocalPort 53 -EA SilentlyContinue | Select-Object -First 1)
    foreach ($dObj in @(Get-DnsClientServerAddress -AddressFamily IPv4 -EA SilentlyContinue | Where-Object { $_.InterfaceAlias -in $upIfaces -and $_.ServerAddresses.Count -gt 0 })) {
        $srvs = @($dObj.ServerAddresses)
        $dnsServers += [ordered]@{
            iface   = $dObj.InterfaceAlias
            servers = @($srvs | ForEach-Object { Redact-Text $_ })
        }
        if (-not $hasLocalDns) {
            foreach ($sIp in $srvs) {
                if ($sIp -eq '127.0.0.1') {
                    Add-Finding 'P1' 'network_proxy_tls' 'STALE_DNS_SERVER' "Active adapter '$($dObj.InterfaceAlias)' uses 127.0.0.1 DNS with no local UDP/53 DNS listener." ''
                }
            }
        }
    }

    $schannelErr = @(Get-AuditEvents -Filter @{LogName='System'; ProviderName='Schannel'; Id=36876; StartTime=$eventSince} -Limit 15)
    $dns1012     = @(Get-AuditEvents -Filter @{LogName='System'; ProviderName='Microsoft-Windows-DNS-Client'; Id=1012; StartTime=$eventSince} -Limit 10)

    $probes = [ordered]@{}
    if ($SkipNetworkProbes) {
        $probes['status'] = 'skipped_by_flag'
        $skipped.Add('http_probes:skipped_by_flag')
    } elseif (Get-Command curl.exe -EA SilentlyContinue) {
        $rDir = Invoke-BoundedCommand -FilePath 'curl.exe' -ArgumentList @('-q','-sS','-o','NUL','--max-time',"$ProbeTimeoutSec",'-w','code=%{http_code};total=%{time_total}s','http://www.msftconnecttest.com/connecttest.txt') -TimeoutMs ($ProbeTimeoutSec * 1000)
        $probes['direct_ncsi'] = if ($rDir.timed_out -or $rDir.exit_code -eq 28) { 'timeout' } else { $rDir.stdout.Trim() }
        if ($rDir.timed_out -or $rDir.exit_code -ne 0 -or $rDir.stdout -notmatch '^code=[1-5][0-9]{2};') {
            Add-Finding 'P1' 'network_proxy_tls' 'DIRECT_INTERNET_TIMEOUT' 'Direct HTTP NCSI probe failed or timed out.' $probes['direct_ncsi']
        }

        $shouldProbeProxy = ($proxyEn -eq 1 -and $probeProxyUrl -and ($null -eq $proxyAlive -or $proxyAlive -eq $true))
        if ($shouldProbeProxy) {
            $rPrx = Invoke-BoundedCommand -FilePath 'curl.exe' -ArgumentList @('-q','-sS','-x',$probeProxyUrl,'-o','NUL','--max-time',"$ProbeTimeoutSec",'-w','code=%{http_code};total=%{time_total}s','https://www.gstatic.com/generate_204') -TimeoutMs ($ProbeTimeoutSec * 1000)
            $probes['proxy_gstatic'] = if ($rPrx.timed_out -or $rPrx.exit_code -eq 28) { 'timeout' } else { $rPrx.stdout.Trim() }
            if ($rPrx.timed_out -or $rPrx.exit_code -ne 0 -or $rPrx.stdout -notmatch '^code=[1-5][0-9]{2};') {
                if ($rPrx.timed_out -or $rPrx.exit_code -eq 28) {
                    Add-Finding 'P0' 'network_proxy_tls' 'BLACKHOLE_SYSTEM_PROXY' 'Proxied request timed out. Verify the upstream and local proxy separately.' $probes['proxy_gstatic']
                } else {
                    Add-Finding 'P1' 'network_proxy_tls' 'PROXY_HTTPS_PROBE_FAILED' 'HTTPS probe through the configured proxy failed. Verify TLS and endpoint availability before attributing the failure.' $probes['proxy_gstatic']
                }
            }
        }
    } else {
        $probes['status'] = 'curl_unavailable'
        $skipped.Add('http_probes:curl_unavailable')
    }

    $fw = @(Get-NetFirewallProfile -EA SilentlyContinue | ForEach-Object {
        [ordered]@{ name = [string]$_.Name; enabled = [bool]$_.Enabled }
    })
    $tcp = $null
    try { $tcp = @(Get-NetTCPConnection -EA Stop) } catch { $skipped.Add('tcp_connections:unavailable') }
    $listeners = @( $tcp | Where-Object { $_.State -eq 'Listen' } |
        Where-Object { $_.LocalAddress -in @('0.0.0.0','::') -and $_.LocalPort -lt 49152 } |
        Sort-Object LocalPort -Unique | ForEach-Object {
            $pn = (Get-Process -Id $_.OwningProcess -EA SilentlyContinue).Name
            [ordered]@{ port = [int]$_.LocalPort; process = $pn }
        })

    if ($null -eq $tcp) { $listeners = $null }

    # Proxy Core Runtime Health (CPU storm, SynSent/Bound socket storm, competing proxy families, config perf traps)
    $proxyCoreHealth = @()
    $proxyFamilies = New-Object System.Collections.Generic.HashSet[string]
    foreach ($pp in @(Get-Process -EA SilentlyContinue | Where-Object { $_.ProcessName -match '(?i)^(verge-mihomo|mihomo|clash-meta|clash-verge|clash|sing-box|v2ray|xray|falemon.*)$' })) {
        $fam = if ($pp.ProcessName -match '(?i)mihomo|clash') { 'clash_mihomo' }
               elseif ($pp.ProcessName -match '(?i)sing-box') { 'sing_box' }
               elseif ($pp.ProcessName -match '(?i)v2ray|xray') { 'v2ray_xray' }
               elseif ($pp.ProcessName -match '(?i)falemon') { 'falemon' }
               else { $pp.ProcessName.ToLowerInvariant() }
        [void]$proxyFamilies.Add($fam)
        if ($pp.ProcessName -match '(?i)^(verge-mihomo|mihomo|clash-meta|clash|sing-box|v2ray|xray|falemonch64)$') {
            $pCpu = if ($script:ProcCpuDeltaMap) { $script:ProcCpuDeltaMap[$pp.Id] } else { $null }
            if ($null -eq $pCpu) { $skipped.Add("proxy_cpu_$($pp.Id):unavailable") }
            $pSyn = $pBnd = $tcpTotal = $null
            if ($null -ne $tcp) {
                $pTcps = @($tcp | Where-Object { $_.OwningProcess -eq $pp.Id })
                $tcpTotal = $pTcps.Count
                $pSyn = @($pTcps | Where-Object { $_.State -eq 'SynSent' }).Count
                $pBnd = @($pTcps | Where-Object { $_.State -eq 'Bound' }).Count
            }
            $pThr = $pp.Threads.Count
            $proxyCoreHealth += [ordered]@{
                name        = $pp.ProcessName
                pid         = [int]$pp.Id
                cpu_pct     = $pCpu
                threads     = $pThr
                tcp_total   = $tcpTotal
                tcp_synsent = $pSyn
                tcp_bound   = $pBnd
            }
            if ($pCpu -ge 25.0) {
                Add-Finding 'P0' 'network_proxy_tls' 'PROXY_CORE_CPU_STORM' "Proxy core '$($pp.ProcessName)' is burning ${pCpu}% total CPU (check tcp-concurrent, find-process-mode, CDN bypass, or TUN routing loops)." "PID=$($pp.Id) Threads=$pThr SynSent=$pSyn Bound=$pBnd"
            }
            if ($pSyn -ge 30 -or $pThr -ge 120) {
                Add-Finding 'P1' 'network_proxy_tls' 'PROXY_SOCKET_STORM' "Proxy core '$($pp.ProcessName)' has excessive sockets/threads (SynSent=$pSyn, Bound=$pBnd, Threads=$pThr)." ''
            }
        }
    }
    if ($proxyFamilies.Count -ge 2) {
        Add-Finding 'P1' 'network_proxy_tls' 'MULTIPLE_PROXY_CONFLICT' "Multiple proxy/VPN client families are running simultaneously and may fight over WinINET ProxyEnable or TUN routes." ((@($proxyFamilies) | Sort-Object) -join ', ')
    }

    # Read-only scan of Clash Verge non-secret runtime flags for known Windows perf traps
    $proxyConfigTraps = @()
    $cvRuntime = Join-Path $env:APPDATA 'io.github.clash-verge-rev.clash-verge-rev\clash-verge.yaml'
    if (Test-Path $cvRuntime) {
        $cvLines = Get-Content -Path $cvRuntime -EA SilentlyContinue
        $hasTcpConcurrent = [bool]($cvLines | Where-Object { $_ -match '^tcp-concurrent:\s*true\s*$' } | Select-Object -First 1)
        $hasTopIpv6True   = [bool]($cvLines | Where-Object { $_ -match '^ipv6:\s*true\s*$' } | Select-Object -First 1)
        $hasDnsIpv6False  = [bool]($cvLines | Where-Object { $_ -match '^\s+ipv6:\s*false\s*$' } | Select-Object -First 1)
        $hasFindProcOff   = [bool]($cvLines | Where-Object { $_ -match '^find-process-mode:\s*off\s*$' } | Select-Object -First 1)
        $hasProcNameRule  = [bool]($cvLines | Where-Object { $_ -match '^\s*-\s*PROCESS-NAME,' } | Select-Object -First 1)
        if ($hasTcpConcurrent) { $proxyConfigTraps += 'tcp-concurrent=true' }
        if ($hasTopIpv6True -and $hasDnsIpv6False) { $proxyConfigTraps += 'ipv6_true_with_dns_ipv6_false' }
        if ($hasProcNameRule -and -not $hasFindProcOff) { $proxyConfigTraps += 'process_name_rule_kernel_table_scan' }
        if ($proxyConfigTraps.Count -gt 0) {
            Add-Finding 'P1' 'network_proxy_tls' 'PROXY_CONFIG_PERF_TRAP' 'Clash/Mihomo runtime config has Windows high-throughput CPU/socket performance traps.' ($proxyConfigTraps -join '; ')
        }
    }

    return [ordered]@{
        _skipped              = $skipped.ToArray()
        adapters              = $adapters
        profiles              = $profiles
        proxy_enabled         = ($proxyEn -eq 1)
        proxy_server          = $proxySrv
        proxy_port_alive      = $proxyAlive
        auto_config_url       = $autoConfigUrl
        winhttp_manual_proxy  = $winHttpManualProxy
        proxy_env_vars        = $proxyEnv
        proxy_core_health     = $proxyCoreHealth
        proxy_config_traps    = $proxyConfigTraps
        winnat_excluded_count = if ($null -ne $excludedPortTotal) { $excludedRanges.Count } else { $null }
        winnat_excluded_ports = $excludedPortTotal
        dns_servers           = $dnsServers
        schannel_36876        = $schannelErr.Count
        dns_hosts_1012        = $dns1012.Count
        http_probes           = $probes
        firewall_profiles     = $fw
        listening_ports       = $listeners
    }
}

# ---------------------------------------------------------------------------
# Domain 9: Remote Access Stack (SSH, Tailscale, Remote Desktop Agents)
# ---------------------------------------------------------------------------
$report.domains['remote_access'] = Invoke-Domain 'remote_access' {
    $svcs = @('sshd','TermService','Tailscale','GameViewerService','TeamViewer','AnyDesk','RustDesk')
    $svcState = @()
    foreach ($sn in $svcs) {
        $s = Get-Service -Name $sn -EA SilentlyContinue
        if ($s) {
            $svcState += [ordered]@{ name = $s.Name; status = [string]$s.Status; start_type = [string]$s.StartType }
        }
    }

    $skipped = New-Object System.Collections.Generic.List[string]
    $ts = 'not_installed'
    $tsExe = 'C:\Program Files\Tailscale\tailscale.exe'
    if (Test-Path $tsExe) {
        $rVer = Invoke-BoundedCommand -FilePath $tsExe -ArgumentList @('version') -TimeoutMs 4000
        $rSt  = Invoke-BoundedCommand -FilePath $tsExe -ArgumentList @('status','--json') -TimeoutMs 5000
        $tsVersion = $null
        if ($rVer.timed_out) {
            $skipped.Add('tailscale_version:timeout')
            Add-Finding 'P1' 'remote_access' 'TAILSCALE_TIMEOUT' 'Tailscale version query timed out.' ''
        } elseif ($rVer.exit_code -ne 0 -or -not $rVer.stdout.Trim()) {
            $skipped.Add('tailscale_version:unavailable')
        } else {
            $tsVersion = ($rVer.stdout -split "`n")[0].Trim()
        }
        if ($rSt.timed_out) {
            $skipped.Add('tailscale_status:timeout')
            $ts = [ordered]@{ version = $tsVersion; status = 'timeout' }
            Add-Finding 'P1' 'remote_access' 'TAILSCALE_TIMEOUT' 'tailscale status --json timed out after 5s.' ''
        } elseif ($rSt.exit_code -eq 0 -and $rSt.stdout) {
            $j = $rSt.stdout | ConvertFrom-Json -EA SilentlyContinue
            if (-not $j) { $skipped.Add('tailscale_status:invalid') }
            $healthArr = New-Object System.Collections.Generic.List[string]
            if ($j -and $j.Health) {
                foreach ($h in $j.Health) { if ($h) { $healthArr.Add((Redact-Text ([string]$h))) } }
            }
            $ts = [ordered]@{
                version       = $tsVersion
                backend_state = if ($j) { $j.BackendState } else { 'parse_error' }
                online        = if ($j -and $j.Self) { [bool]$j.Self.Online } else { $false }
                health        = $healthArr.ToArray()
            }
            if ($j -and $j.BackendState -ne 'Running') {
                Add-Finding 'P1' 'remote_access' 'TAILSCALE_NOT_RUNNING' "Tailscale backend state is '$($j.BackendState)'." ''
            }
        } else {
            $skipped.Add('tailscale_status:unavailable')
            $ts = [ordered]@{ version = $tsVersion; status_err = (Redact-Text $rSt.stderr) }
        }
    }

    return [ordered]@{
        _skipped  = $skipped.ToArray()
        services  = $svcState
        tailscale = $ts
    }
}

# ---------------------------------------------------------------------------
# Final Summary & Pure UTF-8 JSON Output
# ---------------------------------------------------------------------------
$report['findings'] = $script:Findings.ToArray()
$p0 = @($script:Findings | Where-Object { $_.severity -eq 'P0' }).Count
$p1 = @($script:Findings | Where-Object { $_.severity -eq 'P1' }).Count
$p2 = @($script:Findings | Where-Object { $_.severity -eq 'P2' }).Count
$domErrs = @($report.domains.Values | Where-Object { $_.status -eq 'error' }).Count
$domPartials = @($report.domains.Values | Where-Object { $_.status -eq 'partial' }).Count

$report.summary = [ordered]@{
    verdict         = if ($p0 -gt 0) { 'CRITICAL' } elseif ($p1 -gt 0 -or $domErrs -gt 0) { 'DEGRADED' } elseif ($p2 -gt 0 -or $domPartials -gt 0) { 'HEALTHY_WITH_NOTES' } else { 'HEALTHY' }
    p0_critical     = $p0
    p1_warning      = $p1
    p2_info         = $p2
    domain_errors   = $domErrs
    domain_partials = $domPartials
}

$report | ConvertTo-Json -Depth 8
