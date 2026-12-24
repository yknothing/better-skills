# Run with Windows PowerShell 5.1. Parse the collector without running its audit.
param([string]$Source)
$ErrorActionPreference = 'Stop'
if (-not $Source) {
    $Source = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot '..\skills\bs-windows-health-audit\scripts\win-health-audit.ps1')
}
$tokens = $null
$errors = $null
$ast = [Management.Automation.Language.Parser]::ParseInput($Source, [ref]$tokens, [ref]$errors)
if ($errors) { throw 'Parse failure' }
foreach ($name in 'Get-Dci4kSupport','Get-StorageEvents','Redact-Text','Add-Finding','Invoke-Domain') {
    $def = $ast.Find({ param($node) $node -is [Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq $name }, $true)
    . ([scriptblock]::Create($def.Extent.Text))
}
function Check($Passed, $Label) {
    if (-not $Passed) { throw "Failed $Label" }
    "PASS $Label"
}
function Section($From, $Until) {
    $start = $Source.IndexOf($From)
    $end = $Source.IndexOf($Until, $start + 1)
    if ($start -lt 0 -or $end -le $start) { throw 'Collector section missing' }
    [scriptblock]::Create($Source.Substring($start, $end - $start))
}
$active = @(@{instance='A';active=$true})
$modes = @{InstanceName='A';MonitorSourceModes=@(@{HorizontalActivePixels=4096;VerticalActivePixels=1080},@{HorizontalActivePixels=3840;VerticalActivePixels=2160})}
Check ($null -eq (Get-Dci4kSupport $active @())) 'empty EDID'
Check ($false -eq (Get-Dci4kSupport $active @($modes))) 'same mode required'
$modes.MonitorSourceModes[0].VerticalActivePixels = 2160
Check ($true -eq (Get-Dci4kSupport $active @($modes))) 'supported mode'
$script:Findings = New-Object System.Collections.Generic.List[object]
$skipped = New-Object System.Collections.Generic.List[string]
$isAdmin = $false
$gpus = @(@{name='fixture';res_w=4096;res_h=2160})
. (Section '$monitors = ' '$s1Display = ')
Check ($skipped.Contains('monitors_edid_wmi:skipped_nonadmin') -and $script:Findings.Count -eq 0) 'non-admin display'
function Get-AuditEvents($Filter, $Limit) {
    if ($Filter.ProviderName -eq 'missing') { throw 'unavailable' }
    @{TimeCreated=[datetime]'2026-01-01';Id=7}
}
$result = Get-StorageEvents -Providers 'missing','disk' -Ids 7 -Since (Get-Date) -Skipped $skipped
Check ($result.checked.Count -eq 1 -and $result.events.Count -eq 1 -and $skipped.Contains('storage_provider:missing:unavailable')) 'partial event coverage'
function Invoke-CimSafe { @{status='timeout';data=$null} }
function Invoke-BoundedCommand { @{timed_out=$true;exit_code=-1;stdout=''} }
$cpuCheck = Section '$cpuCim = ' '# Power Scheme'
$cpuRow = Invoke-Domain 'memory_cpu_thermals_power' {
    $skipped = New-Object System.Collections.Generic.List[string]
    . $cpuCheck
    @{_skipped=$skipped.ToArray();speed=$baseMhz}
}
Check ($null -eq $cpuRow.data.speed -and $cpuRow.skipped -contains 'cpu:timeout' -and $script:Findings.code -contains 'CIM_QUERY_TIMEOUT') 'CPU timeout'
. (Section '$excludedRanges = ' '# Active IPv4 DNS')
Check ($null -eq $excludedPortTotal -and $skipped.Contains('winnat:timeout') -and $script:Findings.code -contains 'WINNAT_TIMEOUT') 'WinNAT timeout'
$rVer = @{timed_out=$true}
$rSt = @{timed_out=$true}
. (Section '$tsVersion = $null' 'if ($rSt.timed_out)')
Check ($null -eq $tsVersion -and $skipped.Contains('tailscale_version:timeout') -and $script:Findings.code -contains 'TAILSCALE_TIMEOUT') 'version timeout'
