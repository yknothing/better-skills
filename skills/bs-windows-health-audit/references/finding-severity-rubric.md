# Finding Severity Rubric & False-Green Prevention

Use this deterministic rubric to grade every observation from `scripts/win-health-audit.ps1`. Never downgrade a deterministic `P0` finding based on subjective impressions ("it feels fast right now").

## Severity Levels

| Severity | Meaning | Examples | Required Action |
| :--- | :--- | :--- | :--- |
| **P0 (Critical)** | Active hardware/kernel failure, crash loop, dead/blackhole network path, proxy CPU storm, or silent data-loss risk | `DISK_UNHEALTHY`, `DISK_UNCORRECTED_READ_ERRORS`, `WHEA_HARDWARE_ERRORS`, `STORAGE_IO_ERRORS`, `PNP_DEVICE_ERRORS`, `WDDM_GENERATION_MISMATCH`, `GPU_WATCHDOG_DUMP_NEW`, `BSOD_MINIDUMP_NEW`, `VULKANINFO_HUNG`, `NVIDIA_SMI_HUNG`, `PROCESS_CRASH_LOOP` (>=3 deduplicated crashes since boot), `DEAD_SYSTEM_PROXY`, `BLACKHOLE_SYSTEM_PROXY`, `PROXY_CORE_CPU_STORM` (>=25% total CPU) | Fix or isolate immediately before trusting the host for production or gaming workloads. |
| **P1 (Warning)** | Significant stability, thermal, security, probe-timeout, proxy perf trap, or boot-latency degradation | `DOMAIN_PROBE_ERROR`, `WMI_OS_QUERY_FAILED`, `EVENT_LOG_DISABLED`, `CIM_QUERY_TIMEOUT`, `FAST_STARTUP_WITH_UNCLEAN_SHUTDOWN`, `SLOW_BOOT_MAINPATH` (>60s), `W32TIME_NOT_RUNNING`, `SSD_HIGH_WEAR` (>=85%), `DISK_HIGH_TEMP` (>=70C), `VOLUME_LOW_SPACE` (<10%), `HIGH_MEMORY_COMMIT` (>=85%), `NONPAGED_POOL_LEAK` (>=2 GB), `CPU_MIN_STATE_100`, `SUSTAINED_HIGH_CPU_PROCESS` (>=25% over 3s), `SCM_SERVICE_TIMEOUT_OR_CRASH`, `KERNEL_PNP_219`, `USBHUB3_RESETS`, `DCI_4K_OUT_OF_RANGE_RISK`, `DEFENDER_SIG_STALE` (>7d), `PROXY_SOCKET_STORM`, `PROXY_CONFIG_PERF_TRAP`, `MULTIPLE_PROXY_CONFLICT`, `WINNAT_PORT_CONFLICT`, `STALE_DNS_SERVER`, `DIRECT_INTERNET_TIMEOUT`, `TAILSCALE_NOT_RUNNING`, `TAILSCALE_TIMEOUT`, `WINNAT_TIMEOUT` | Plan targeted remediation with backups and post-fix verification. |
| **P2 (Info / Optimization)** | Non-fatal drift, pending servicing, idle GPU/overlay bloat, or profile polish | `PENDING_REBOOT`, `BITLOCKER_SUSPENDED`, `OVERLAY_BEST_PERFORMANCE`, `REMOTE_HOST_AC_SLEEP_ENABLED`, `RESTART_APPS_ENABLED`, `SCHEDULED_TASK_FAILURES`, `DGPU_IDLE_HIGH_POWER`, `BLOAT_OVERLAY_RUNNING`, `WINDOWS_UPDATE_FAILURES`, `NIC_PUBLIC_PROFILE` | Address during maintenance window or confirm operator preference first. |
| **OK** | Probe executed cleanly with fresh evidence and zero violations | Domain `status: "ok"` (or `partial` with disclosed `skipped` sub-checks) and zero findings | Record verified metric (not just "OK"). |

## False-Green Prevention Rules

A clean zero (`0`) is ONLY valid when the underlying probe actually ran with sufficient privilege and session context. Distinguish these non-green states explicitly:

| State | Meaning | Rule |
| :--- | :--- | :--- |
| `skipped_nonadmin` | Ran without Administrator elevation (`is_admin: false`) | Never report BitLocker, System Restore, SMART/Storage, `root\wmi` sensors/EDID, or crash dumps (`LiveKernelReports`/`Minidump`) as clean zeros; disclose privilege limit. Also note `HKCU` proxy/Run keys reflect `provenance.current_user`. |
| `skipped_session0` | Executed over SSH in Session 0 (`session_id: 0`) | Win32 CCD (`QueryDisplayConfig` / `SetDisplayConfig`) cannot inspect or modify interactive desktop monitors from Session 0; bridge via `schtasks /it` only when an interactive user is logged on. |
| `skipped_gpu_wake` | Operator passed `-SkipGpuWake` to avoid waking a D3cold dGPU on battery | Do not claim dGPU clocks/thermals were verified. |
| `timeout` | Probe hit its hard timeout (e.g., `vulkaninfo`, `nvidia-smi`, `curl`, `tailscale`, or CIM) | Treat probe hangs as active findings (`P0` for GPU/proxy hangs, `P1` for direct NCSI/Tailscale/CIM), NEVER as "no output / OK". |
| `partial` / `unavailable` / `error` | Sub-check skipped (`partial`), cmdlet/WMI missing (`unavailable`), or domain crashed (`error`) | Domain errors emit `P1` `DOMAIN_PROBE_ERROR` and prevent a `HEALTHY` verdict; `partial` domains must list every skipped sub-check. |

Absent storage providers limit event coverage. A count only covers the listed providers. With no usable providers it is null. Missing display modes or probe timeouts cannot establish an unsupported resolution.

## Host Verdict Mapping

- **`CRITICAL`**: `p0_critical >= 1`
- **`DEGRADED`**: `p0_critical == 0` and (`p1_warning >= 1` or `domain_errors >= 1`)
- **`HEALTHY_WITH_NOTES`**: `p0_critical == 0`, `p1_warning == 0`, `domain_errors == 0`, and at least one P2 finding or partial domain
- **`HEALTHY`**: Zero findings, no errors and no partial domains
