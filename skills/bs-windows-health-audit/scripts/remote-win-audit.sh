#!/usr/bin/env bash
# Safe, read-only remote SSH runner for bs-windows-health-audit.
# Uploads win-health-audit.ps1 into the SSH user's private AppData\Local\Temp via scp,
# invokes PowerShell via -EncodedCommand + -File (avoiding cmd.exe 8191-char limits,
# GBK stdin corruption, and remote shell quoting/injection differences), attempts to clean up
# the remote temp script on exit, validates JSON, and prints a concise summary or raw JSON.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PS_SCRIPT="${SCRIPT_DIR}/win-health-audit.ps1"

HOST=""
JUMP=""
OUT_JSON=""
REDACT=0
SKIP_GPU_WAKE=0
SKIP_NET=0
LOOKBACK_HOURS=24
PROBE_TIMEOUT=6
CONNECT_TIMEOUT=10
RAW_JSON=0

usage() {
  cat <<'EOF'
Usage: remote-win-audit.sh --host <ssh-host> [options]

Options:
  --host <ssh-host>        SSH host alias or user@host (required)
  --jump <jump-host>       Optional SSH ProxyJump host (-J)
  --out-json <path>        Create a new private report file (refuse existing paths)
  --redact                 Redact LAN/Tailscale IPs, hostnames, usernames, and SSIDs
  --skip-gpu-wake          Skip vulkaninfo and nvidia-smi to avoid waking D3cold dGPUs on battery
  --skip-net               Skip outbound HTTP connectivity probes
  --lookback-hours <N>     Event log lookback window in hours (1-8760, default: 24)
  --probe-timeout <sec>    Per-probe hard timeout in seconds (1-8, default: 6)
  --connect-timeout <sec>  SSH connect timeout in seconds (1-60, default: 10)
  --json                   Print validated JSON to stdout instead of Markdown summary
  -h, --help               Show this help
EOF
}

require_val() {
  if [[ "$2" -lt 2 ]]; then
    echo "Error: option '$1' requires a value." >&2
    usage >&2
    exit 2
  fi
}

validate_int_range() {
  local name="$1" val="$2" min="$3" max="$4"
  if [[ ! "$val" =~ ^[1-9][0-9]*$ ]] || (( val < min || val > max )); then
    echo "Error: ${name} must be an integer between ${min} and ${max} (got '${val}')." >&2
    exit 2
  fi
}

validate_ssh_target() {
  local name="$1" val="$2"
  local re='^[]A-Za-z0-9._:@%+[-]+$'
  if [[ -z "$val" || "$val" == -* || ! "$val" =~ $re ]]; then
    echo "Error: invalid ${name} '${val}' (must not start with '-' or contain whitespace/shell metacharacters)." >&2
    exit 2
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) require_val "$1" "$#"; HOST="$2"; shift 2 ;;
    --jump) require_val "$1" "$#"; JUMP="$2"; shift 2 ;;
    --out-json) require_val "$1" "$#"; OUT_JSON="$2"; shift 2 ;;
    --redact) REDACT=1; shift ;;
    --skip-gpu-wake) SKIP_GPU_WAKE=1; shift ;;
    --skip-net) SKIP_NET=1; shift ;;
    --lookback-hours) require_val "$1" "$#"; LOOKBACK_HOURS="$2"; shift 2 ;;
    --probe-timeout) require_val "$1" "$#"; PROBE_TIMEOUT="$2"; shift 2 ;;
    --connect-timeout) require_val "$1" "$#"; CONNECT_TIMEOUT="$2"; shift 2 ;;
    --json) RAW_JSON=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ -z "$HOST" ]]; then
  echo "Error: --host is required." >&2
  usage >&2
  exit 2
fi

validate_ssh_target "--host" "$HOST"
if [[ -n "$JUMP" ]]; then
  validate_ssh_target "--jump" "$JUMP"
fi
validate_int_range "--lookback-hours" "$LOOKBACK_HOURS" 1 8760
validate_int_range "--probe-timeout" "$PROBE_TIMEOUT" 1 8
validate_int_range "--connect-timeout" "$CONNECT_TIMEOUT" 1 60

if [[ ! -f "$PS_SCRIPT" ]]; then
  echo "Error: missing $PS_SCRIPT" >&2
  exit 5
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required for encoding/parsing JSON." >&2
  exit 5
fi

encode_ps_b64() {
  python3 -c 'import base64, sys; print(base64.b64encode(sys.argv[1].encode("utf-16le")).decode("ascii"))' "$1"
}

SSH_OPTS=(
  -o BatchMode=yes
  -o "ConnectTimeout=${CONNECT_TIMEOUT}"
  -o ServerAliveInterval=10
  -o ServerAliveCountMax=3
)
SCP_OPTS=(
  -o BatchMode=yes
  -o "ConnectTimeout=${CONNECT_TIMEOUT}"
  -o ServerAliveInterval=10
  -o ServerAliveCountMax=3
)
if [[ -n "$JUMP" ]]; then
  SSH_OPTS+=(-J "$JUMP")
  SCP_OPTS+=(-o "ProxyJump=${JUMP}")
fi

RAND_HEX="$(python3 -c 'import secrets; print(secrets.token_hex(6))')"
RUN_ID="bs-audit-$(date +%s)-${RAND_HEX}"
REMOTE_REL_SCP="AppData/Local/Temp/${RUN_ID}.ps1"
LOCAL_TMP="$(mktemp "${TMPDIR:-/tmp}/bs_win_audit.XXXXXX")"
chmod 600 "$LOCAL_TMP"
UPLOADED=0

PS_DEL_B64="$(encode_ps_b64 "\$ProgressPreference='SilentlyContinue'; Remove-Item -LiteralPath (Join-Path \$env:USERPROFILE 'AppData\\Local\\Temp\\${RUN_ID}.ps1') -Force -ErrorAction Stop")"
PS_MKDIR_B64="$(encode_ps_b64 "\$ProgressPreference='SilentlyContinue'; New-Item -ItemType Directory -Force -Path (Join-Path \$env:USERPROFILE 'AppData\\Local\\Temp') | Out-Null")"

PS_RUN_CMD="\$ProgressPreference='SilentlyContinue'; & (Join-Path \$env:USERPROFILE 'AppData\\Local\\Temp\\${RUN_ID}.ps1') -LookbackHours ${LOOKBACK_HOURS} -ProbeTimeoutSec ${PROBE_TIMEOUT}"
[[ "$REDACT" -eq 1 ]] && PS_RUN_CMD+=" -Redact"
[[ "$SKIP_GPU_WAKE" -eq 1 ]] && PS_RUN_CMD+=" -SkipGpuWake"
[[ "$SKIP_NET" -eq 1 ]] && PS_RUN_CMD+=" -SkipNetworkProbes"
PS_RUN_B64="$(encode_ps_b64 "$PS_RUN_CMD")"

cleanup() {
  /bin/rm -f "$LOCAL_TMP"
  if [[ "$UPLOADED" -eq 1 ]]; then
    ssh "${SSH_OPTS[@]}" -- "$HOST" "powershell -NoProfile -NonInteractive -EncodedCommand ${PS_DEL_B64}" >/dev/null 2>&1 || echo "WARNING: Remote audit script cleanup unconfirmed." >&2
  fi
}
trap cleanup EXIT

# Ensure per-user private AppData\Local\Temp exists (works for both Admin and Standard users)
ssh "${SSH_OPTS[@]}" -- "$HOST" "powershell -NoProfile -NonInteractive -EncodedCommand ${PS_MKDIR_B64}" >/dev/null

# Upload script using relative path inside user profile (compatible with both SFTP-mode scp and legacy scp)
scp -q "${SCP_OPTS[@]}" -- "$PS_SCRIPT" "${HOST}:${REMOTE_REL_SCP}"
UPLOADED=1

# Execute read-only auditor via -EncodedCommand wrapper invoking the uploaded -File script
ssh "${SSH_OPTS[@]}" -- "$HOST" "powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -EncodedCommand ${PS_RUN_B64}" > "$LOCAL_TMP"

PYTHONIOENCODING=utf-8 python3 - "$LOCAL_TMP" "$OUT_JSON" "$RAW_JSON" <<'PY'
import json, os, sys

tmp_path, out_json, raw_json = sys.argv[1], sys.argv[2], sys.argv[3] == '1'

DOMAINS = {
    'os_boot_servicing', 'hardware_storage_bus', 'memory_cpu_thermals_power',
    'services_startup_stability', 'drivers_pnp', 'gpu_display_multimedia',
    'security_updates', 'network_proxy_tls', 'remote_access',
}


def require(ok):
    if not ok:
        raise ValueError()


def unique(pairs):
    obj = dict(pairs)
    require(len(obj) == len(pairs))
    return obj


def validate(report):
    require(report['schema_version'] == '1.2' and report['mode'] == 'read-only')
    prov, domains = report['provenance'], report['domains']
    require(isinstance(prov['is_admin'], bool) and type(prov['session_id']) is int)
    require(all(isinstance(prov[k], str) and prov[k].strip()
                for k in ('hostname', 'current_user', 'os_caption', 'os_build')))
    require(type(prov['uptime_hours']) in (float, int))
    require(isinstance(domains, dict) and set(domains) == DOMAINS)
    errors = partials = 0
    for row in domains.values():
        status, skipped = row['status'], row['skipped']
        require(status in ('ok', 'partial', 'error'))
        require(type(row['elapsed_ms']) is int and row['elapsed_ms'] >= 0)
        require(isinstance(skipped, list) and all(isinstance(x, str) and x for x in skipped))
        require(bool(skipped) == (status == 'partial'))
        if status == 'error':
            require(row['data'] is None and isinstance(row['error'], str) and row['error'])
            errors += 1
        else:
            require(isinstance(row['data'], dict) and row['data'] and not row.get('error'))
            partials += status == 'partial'
    counts = {'P0': 0, 'P1': 0, 'P2': 0}
    require(isinstance(report['findings'], list))
    for finding in report['findings']:
        require(finding['domain'] in DOMAINS)
        require(all(isinstance(finding[k], str) and finding[k] for k in ('summary', 'code')))
        counts[finding['severity']] += 1
    p0, p1, p2 = counts.values()
    summary = report['summary']
    for key, count in zip(('p0_critical', 'p1_warning', 'p2_info', 'domain_errors', 'domain_partials'),
                          (p0, p1, p2, errors, partials)):
        require(type(summary[key]) is int and summary[key] == count)
    verdict = ('CRITICAL' if p0 else 'DEGRADED' if p1 or errors
               else 'HEALTHY_WITH_NOTES' if p2 else 'HEALTHY')
    require(summary['verdict'] == verdict)


try:
    with open(tmp_path, encoding='utf-8-sig') as f:
        d = json.load(f, object_pairs_hook=unique)
    validate(d)
    clean_json = json.dumps(d, ensure_ascii=False, indent=2, allow_nan=False)
    clean_json.encode('utf-8')
except (ValueError, KeyError, TypeError, OSError, RecursionError):
    sys.exit('ERROR: Invalid or inconsistent audit report. No report saved.')

if out_json:
    try:
        fd = os.open(out_json, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
        with os.fdopen(fd, 'w', encoding='utf-8') as out_f:
            out_f.write(clean_json + '\n')
    except OSError:
        sys.exit('ERROR: Could not create a new private report. Check the destination.')

if raw_json:
    print(clean_json)
    sys.exit(0)

prov = d.get('provenance', {})
summ = d.get('summary', {})
print(f"## Windows Health Audit - {prov.get('hostname')} ({summ.get('verdict')})")
print(
    f"- **OS**: {prov.get('os_caption')} (Build {prov.get('os_build')}) | "
    f"**Uptime**: {prov.get('uptime_hours')}h | **Admin**: {prov.get('is_admin')} | "
    f"**Session**: {prov.get('session_id')} | **User**: {prov.get('current_user')}"
)
print(
    f"- **Findings**: P0={summ.get('p0_critical', 0)}, "
    f"P1={summ.get('p1_warning', 0)}, P2={summ.get('p2_info', 0)} | "
    f"**Domain Errors**: {summ.get('domain_errors', 0)}"
)
print()
print("| Domain | Status | Elapsed | Notes |")
print("| :--- | :---: | ---: | :--- |")
for name, dom in d.get('domains', {}).items():
    st = dom.get('status')
    notes = []
    if dom.get('error'):
        notes.append(f"error: {dom['error']}")
    skipped = dom.get('skipped') or []
    if skipped:
        notes.append("skipped: " + ", ".join(skipped))
    note_str = "; ".join(notes) if notes else "-"
    print(f"| `{name}` | `{st}` | {dom.get('elapsed_ms')} ms | {note_str} |")

findings = d.get('findings') or []
if findings:
    print()
    print("### Findings")
    for fn in findings:
        ev = f" (`{fn['evidence']}`)" if fn.get('evidence') else ""
        print(f"- **[{fn['severity']}] `{fn['code']}`** ({fn['domain']}): {fn['summary']}{ev}")
else:
    print("\nNo P0/P1/P2 findings detected.")
PY
