# Safe Windows Remediation Playbooks

Never execute any playbook below during a default read-only audit. Every remediation requires:
1. Explicit operator approval for the exact scope;
2. Pre-flight safety snapshot (BitLocker check, restore point / backup directory, `sshd` AutoStart confirmation if remote);
3. Post-fix fresh verification (re-running `win-health-audit.ps1` and confirming zero regressions).

---

## Pre-Flight Safety Gate (Mandatory Before Any Mutation)

1. **Snapshot state** to `C:\Temp\win-repair-backup-YYYYMMDD\`:
   - Export `HKLM\...\Run`, `HKLM\...\WOW6432Node\...\Run`, `HKCU\...\Run`, `...\Session Manager\Power`, and `...\Internet Settings` via `reg export`.
   - Export `Get-Service | Export-Csv` and `Get-PnpDevice | Export-Csv`.
   - Confirm a recent System Restore Point exists (`Get-ComputerRestorePoint`) or create one (`Checkpoint-Computer`) on Windows PowerShell 5.1. Note: `Checkpoint-Computer` is unavailable in PowerShell 7+, disabled by default on many Windows 11 installations, and throttled to once per 24 hours; if unavailable, rely on the registry/CSV snapshots above and explicitly disclose Restore Point unavailability before proceeding.
2. **BitLocker & Remote Reboot Guard**:
   - Check `Get-BitLockerVolume`. Standard driver/service changes normally do not alter PCR 7, **but never flash BIOS, toggle Secure Boot/TPM, or update storage firmware remotely** without confirmed recovery key backup and `Suspend-BitLocker -MountPoint "C:" -RebootCount 1`.
   - Confirm remote recovery path survives reboot (`Get-Service sshd` is `Running / Automatic`; use `shutdown /r /t 5`, never `shutdown /s`).

---

## Playbook 1: Fast Startup & Unclean Shutdowns (`FAST_STARTUP_WITH_UNCLEAN_SHUTDOWN`)

Disable hybrid boot so kernel, PCIe, USB, and GPU states initialize cleanly on every power cycle:
```powershell
Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name 'HiberbootEnabled' -Value 0 -Type DWord
```
Verify with a clean reboot and check that Code 24/43 USB/NPU devices recover.

---

## Playbook 2: Dual-GPU WDDM Mismatch & Watchdog Crashes (`WDDM_GENERATION_MISMATCH`, `GPU_WATCHDOG_DUMP_NEW`, `VULKANINFO_HUNG`)

1. **Golden rule over SSH**: Never run DDU remotely (Safe Mode drops networking), never uninstall both iGPU and dGPU in the same cycle, and reboot cleanly between major driver tiers.
2. **Fix broken virtual display drivers first**: Remove crashing IDD devices (`pnputil /remove-device <InstanceId>` and `pnputil /delete-driver oemX.inf /uninstall`) before diagnosing physical GPUs.
3. **Headless WHQL iGPU / NPU update via Microsoft Update Catalog `.cab` + `pnputil`**:
   - Match the exact OEM `SUBSYS` hardware ID (or verified generic hardware ID) before downloading.
   - Extract `.cab` with `expand.exe -F:* <pkg.cab> <dir>` and stage with `pnputil /add-driver "<dir>\*.inf" /subdirs /install`.
   - If the old driver holds a kernel lock (`timeout` / `Reboot required`), reboot cleanly first; if a new extension INF binds before the base INF (`Code 31`), remove the obsolete base `oemX.inf` and re-run `pnputil /add-driver <base.inf> /install`.
4. **Post-reboot verification gates** (all must pass):
   - `ErrorDeviceCount == 0`
   - `vulkaninfo --summary` completes in `< 2s` enumerating all physical GPUs
   - Zero new `C:\Windows\LiveKernelReports\WATCHDOG\*.dmp` **both at boot AND after interactive desktop logon**
   - Optional dGPU compute/VRAM check (e.g., `nvcuda.dll` alloc/memset/sync + PCIe link width/gen under load).

---

## Playbook 3: External Monitor "No Signal" (`DCI_4K_OUT_OF_RANGE_RISK` / Inactive CCD Path)

Session 0 SSH cannot modify desktop display paths (`ERROR_ACCESS_DENIED`). Bridge via a one-shot interactive scheduled task (`-LogonType Interactive`) when the desktop is unlocked:
1. Run `QueryDisplayConfig(QDC_ALL_PATHS)` in Session 1 to distinguish:
   - **Inactive path (`Active=False, Avail=True`)**: Windows CCD remembers the monitor as "Disconnect this display"; standard `DisplaySwitch /extend` will NOT re-enable it. Explicitly set `DISPLAYCONFIG_PATH_ACTIVE` on an unused source on the target adapter, clear mode indices (`0xFFFFFFFF`), and call `SetDisplayConfig(..., SDC_APPLY | SDC_USE_SUPPLIED_DISPLAY_CONFIG | SDC_ALLOW_CHANGES | SDC_SAVE_TO_DATABASE)`.
   - **Out-of-range timing** (e.g., `4096x2160` DCI 4K sent to a `3840x2160` UHD monitor, or `240Hz` panel cloned to a `60Hz` capture card): Decouple clone mode into Extend and set the exact EDID-supported resolution/refresh via `ChangeDisplaySettingsEx`.
2. Verify active modes in `HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Configuration` (latest timestamp) and confirm monitor native resolution/refresh match EDID.

---

## Playbook 4: Loud Fans on Light Workloads (`CPU_MIN_STATE_100`, `OVERLAY_BEST_PERFORMANCE`, `PROCESS_CRASH_LOOP`)

1. **Check for crash-looping OEM fan/control services first**: If `Application Error #1000` / `.NET Runtime #1026` shows an OEM service crashing repeatedly (e.g., every 10–30s), stop and disable it (`Set-Service <name> -StartupType Disabled`) rather than restarting it.
2. **Switch to Balanced power scheme AND reset Windows 11 Modern Overlay Power Mode**:
   ```powershell
   $bal = '381b4222-f694-41f0-9685-ff5bb260df2e'
   powercfg /setactive $bal
   powercfg /SETACVALUEINDEX $bal SUB_PROCESSOR PROCTHROTTLEMIN 5
   powercfg /SETACVALUEINDEX $bal SUB_PROCESSOR PROCTHROTTLEMAX 100
   powercfg /SETACVALUEINDEX $bal SUB_PROCESSOR be337238-0d82-4146-a960-4f3749d470c7 4  # Efficient Aggressive
   powercfg /SETACTIVE $bal
   ```
   Reset `ActiveOverlayAcPowerScheme` to Balanced (`00000000-0000-0000-0000-000000000000`) via `powrprof.dll::PowerSetActiveOverlayScheme` — switching legacy power schemes alone does NOT clear a "Best Performance" (`ded574b5-...`) overlay!
3. If the host is accessed remotely, preserve AC anti-sleep (`standby-timeout-ac 0`, `hibernate-timeout-ac 0`, Unattended Sleep AC `0`, USB selective suspend AC `0`) on the newly activated scheme, and set `HKCU\Software\Microsoft\Windows NT\CurrentVersion\Winlogon\RestartApps = 0` so disabled backup apps cannot resurrect after reboot.

---

## Playbook 5: Dead/Blackhole Proxy, Proxy Core CPU Storms, Public Wi-Fi & Clock Skew (`DEAD_SYSTEM_PROXY`, `BLACKHOLE_SYSTEM_PROXY`, `PROXY_CORE_CPU_STORM`, `PROXY_CONFIG_PERF_TRAP`, `NIC_PUBLIC_PROFILE`, `W32TIME_NOT_RUNNING`)

1. **Dead or blackhole system proxy**: Back up `HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings`, disable the dead proxy (`ProxyEnable = 0`), or replace with a verified healthy proxy whose Windows `ProxyOverride` uses valid semicolon-delimited prefixes (WinINET does NOT support `..` range syntax): `localhost;127.*;10.*;172.16.*;172.17.*;172.18.*;172.19.*;172.20.*;172.21.*;172.22.*;172.23.*;172.24.*;172.25.*;172.26.*;172.27.*;172.28.*;172.29.*;172.30.*;172.31.*;192.168.*;*.local;*.ts.net;<local>`. For full CIDR ranges such as Tailscale CGNAT `100.64.0.0/10`, use a PAC script (`AutoConfigURL`) or proxy-level direct rules rather than `ProxyOverride`.
2. **Proxy core CPU / socket storm on high-bandwidth downloads (`PROXY_CORE_CPU_STORM`, `PROXY_SOCKET_STORM`, `PROXY_CONFIG_PERF_TRAP`)**:
   - Bypass high-bandwidth direct game/driver CDNs in both system `ProxyOverride` and proxy `DIRECT` rules (e.g., `*.steamcontent.com`, `*.steamstatic.com`, `*.steamserver.net`, regional Steam download CDNs, `*.download.nvidia.com`) while keeping store/community/login domains proxied.
   - In Clash/Mihomo on Windows, set `tcp-concurrent: false`, `find-process-mode: off` (avoiding `PROCESS-NAME` rules that trigger per-connection `GetExtendedTcpTable` scans), and align `ipv6: false` with `dns.ipv6: false` to stop 15-20x parallel `SynSent`/`Bound` socket storms.
3. **Trusted LAN mistakenly marked Public**: `Set-NetConnectionProfile -InterfaceAlias '<NIC>' -NetworkCategory Private` (only after confirming it is a trusted home/office LAN).
4. **Clock skew / unsynchronized CMOS clock**: Enable & start `w32time`, configure reliable NTP peers, and run `w32tm /resync /force`.
