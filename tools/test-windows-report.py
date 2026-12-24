"""Offline contract tests for the Windows report reader. Never opens SSH."""
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1] / 'skills/bs-windows-health-audit/scripts'
WRAPPER = (ROOT / 'remote-win-audit.sh').read_text()
READER = WRAPPER.split("<<'PY'\n")[-1].split('\nPY\n')[0]
COLLECTOR = (ROOT / 'win-health-audit.ps1').read_text()
DOMAINS = re.findall(r"^\$report\.domains\['(\w+)'\] = Invoke-Domain", COLLECTOR, re.M)


class Reports(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.path = Path(folder.name) / 'input'
        self.dest = self.path.with_name('report')
        self.assertEqual(len(DOMAINS), 9)
        self.doc = dict(
            schema_version='1.2', mode='read-only',
            provenance=dict(hostname='demo', current_user='sample', os_caption='Windows',
                            os_build='123', uptime_hours=1, boot_time_exact=True, is_admin=True, session_id=1, skip_gpu_wake=False),
            domains={d: dict(status='ok', skipped=[], data={'count': 0}, elapsed_ms=1) for d in DOMAINS},
            findings=[], summary=dict(verdict='HEALTHY', p0_critical=0, p1_warning=0,
                                      p2_info=0, domain_errors=0, domain_partials=0))

        for domain, fields in zip(DOMAINS, [
            dict(bitlocker=[], restore_point_count=0),
            dict(disks=[], storage_io_err_count=0, storage_providers_checked=['disk'], whea_error_count=0),
            dict(cpu_base_mhz=2000, acpi_thermals=[]),
            dict(scm_error_count=0), dict(error_device_count=0),
            dict(vulkaninfo_status='ok', nvidia_smi='not_present', session1_ccd_status='interactive_session',
                 monitors=[], edid_max_res={}, dci4k_supported=None, watchdog_total=0, watchdog_since_boot=0, minidump_since_boot=0),
            dict(wu_fail_count=0),
            dict(http_probes={"direct_ncsi": "code=200;total=1s"}, winnat_excluded_count=0, winnat_excluded_ports=0),
            dict(tailscale='not_installed')
        ]):
            self.doc['domains'][domain]['data'] = fields

    def read_report(self, content=None):
        self.path.write_text(content if content is not None else json.dumps(self.doc))
        return subprocess.run([sys.executable, '-IB', '-', self.path, self.dest, '0'],
                              input=READER, text=True, capture_output=True, timeout=5)

    def test_valid_partial_and_private_mode(self):
        self.doc['domains'][DOMAINS[0]].update(status='partial', skipped=['unavailable'])
        self.doc['summary'].update(domain_partials=1, verdict='HEALTHY_WITH_NOTES')
        result = self.read_report()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('unavailable', result.stdout)
        self.assertEqual(json.loads(self.dest.read_text()), self.doc)
        self.assertEqual(self.dest.stat().st_mode & 0o777, 0o600)

    def test_malformed_never_echoes_or_saves(self):
        text = json.dumps(self.doc)
        for payload in ['sensitive-marker', '{"schema_version":"1.2","domains":{}}',
                        text + text, '{"mode":"bad",' + text[1:], text + 'sensitive-marker']:
            result = self.read_report(payload)
            self.assertNotEqual(result.returncode, 0)
            self.assertNotIn('sensitive-marker', result.stderr + result.stdout)
            self.assertFalse(self.dest.exists())

    def test_rejects_false_green(self):
        self.doc['summary']['p0_critical'] = 1
        self.assertNotEqual(self.read_report().returncode, 0)
        self.doc['summary']['p0_critical'] = 0
        self.doc['domains'][DOMAINS[0]].update(status='error', data=None, error='failed')
        self.doc['summary']['domain_errors'] = 1
        self.assertNotEqual(self.read_report().returncode, 0)
        self.assertFalse(self.dest.exists())

    def test_cannot_overwrite_any_existing_path(self):
        self.dest.write_text('original')
        self.assertNotEqual(self.read_report().returncode, 0)
        target = self.dest
        self.dest = target.with_name('link')
        self.dest.symlink_to(target)
        self.assertNotEqual(self.read_report().returncode, 0)
        self.assertEqual(target.read_text(), 'original')

    def test_valid_complete(self):
        self.assertEqual(self.read_report().returncode, 0)

    def test_privilege_and_session_require_evidence(self):
        for key, value in [('is_admin', False), ('session_id', 0), ('skip_gpu_wake', True)]:
            with self.subTest(key=key):
                original = self.doc['provenance'][key]
                self.doc['provenance'][key] = value
                self.assertNotEqual(self.read_report().returncode, 0)
                self.doc['provenance'][key] = original

    def test_rejects_timeouts_without_findings(self):
        for index, key, value in [(5, 'vulkaninfo_status', 'timeout'), (5, 'nvidia_smi', 'timeout'),
                                  (7, 'http_probes', {'proxy_gstatic': 'timeout'}),
                                  (8, 'tailscale', {'status': 'timeout'})]:
            with self.subTest(key=key):
                data = self.doc['domains'][DOMAINS[index]]['data']
                saved = data[key]
                data[key] = value
                self.assertNotEqual(self.read_report().returncode, 0)
                data[key] = saved

    def test_skipped_checks_cannot_report_clean_zeros(self):
        for index, mark, key in [(1, 'storage_provider:disk:unavailable', 'storage_providers_checked'),
                                 (2, 'cpu:timeout', 'cpu_base_mhz'), (7, 'winnat:timeout', 'winnat_excluded_count')]:
            with self.subTest(key=key):
                row = self.doc['domains'][DOMAINS[index]]
                row.update(status='partial', skipped=[mark])
                row['data'][key] = [] if index == 1 else 0
                self.doc['summary'].update(domain_partials=1, verdict='HEALTHY_WITH_NOTES')
                self.assertNotEqual(self.read_report().returncode, 0)
                row.update(status='ok', skipped=[])
                row['data'][key] = ['disk'] if index == 1 else 2000 if index == 2 else 0

    def test_rejects_unreported_events_and_http_failures(self):
        for index, field, value in [(1, 'storage_io_err_count', 1), (1, 'whea_error_count', 1),
                                    (3, 'scm_error_count', 1), (4, 'error_device_count', 1),
                                    (6, 'wu_fail_count', 1), (5, 'watchdog_since_boot', 1),
                                    (7, 'http_probes', {'status': 'skipped_by_flag'}),
                                    (7, 'http_probes', {'direct_ncsi': 'code=000;total=0s'})]:
            with self.subTest(field=field, value=value):
                data = self.doc['domains'][DOMAINS[index]]['data']
                original = data[field]
                data[field] = value
                self.assertNotEqual(self.read_report().returncode, 0)
                data[field] = original

    def test_unavailable_dumps_cannot_be_counted(self):
        gpu = self.doc['domains'][DOMAINS[5]]
        self.doc['summary'].update(domain_partials=1, verdict='HEALTHY_WITH_NOTES')
        for why in ['watchdog:unavailable', 'minidump:unavailable', 'crash_dumps:boot_time_unknown']:
            gpu.update(status='partial', skipped=[why])
            self.assertNotEqual(self.read_report().returncode, 0)
        gpu['data'].update(watchdog_since_boot=None, minidump_since_boot=None)
        self.assertNotEqual(self.read_report().returncode, 0)
        self.doc['provenance']['boot_time_exact'] = False
        self.assertNotEqual(self.read_report().returncode, 0)
        self.doc['findings'] = [dict(domain=DOMAINS[0], code='WMI_OS_QUERY_FAILED',
                                     severity='P1', summary='boot time estimated')]
        self.doc['summary'].update(verdict='DEGRADED', p1_warning=1)
        self.assertEqual(self.read_report().returncode, 0)

    def test_estimated_boot_cannot_prove_zero_dumps(self):
        for flag in (False, None, 1, 'true'):
            self.doc['provenance']['boot_time_exact'] = flag
            self.assertNotEqual(self.read_report().returncode, 0)
        self.assertFalse(self.dest.exists())

    def test_accepts_consistent_findings(self):
        self.doc['domains'][DOMAINS[4]]['data']['error_device_count'] = 1
        self.doc['findings'] = [dict(domain=DOMAINS[4], code='PNP_DEVICE_ERRORS',
                                     severity='P0', summary='device error')]
        self.doc['summary'].update(verdict='CRITICAL', p0_critical=1)
        self.assertEqual(self.read_report().returncode, 0)

    def test_unknown_edid_cannot_support_a_warning(self):
        self.doc['findings'] = [dict(domain=DOMAINS[5], code='DCI_4K_OUT_OF_RANGE_RISK',
                                     severity='P1', summary='unsupported mode')]
        self.doc['summary'].update(verdict='DEGRADED', p1_warning=1)
        self.assertNotEqual(self.read_report().returncode, 0)

    def test_cleanup_is_armed_before_upload(self):
        self.assertLess(WRAPPER.index('UPLOADED=1'), WRAPPER.index('scp -q'))

    def test_proxy_privacy_contract(self):
        self.assertNotIn('--ssl-no-revoke', COLLECTOR)
        self.assertNotIn('$probeProxyUrl = $chosen', COLLECTOR)
        self.assertIn("proxy_endpoint:unsupported_or_private", COLLECTOR)
        self.assertEqual(COLLECTOR.count("'curl.exe' -ArgumentList @('-q'"), 2)
        self.assertIn('$psi.EnvironmentVariables.Remove($key)', COLLECTOR)
        self.assertIn("$proxyEnv[$evName] = 'configured'", COLLECTOR)
        self.assertNotIn('Redact-Text $rawProxySrv', COLLECTOR)

    def test_listener_failure_is_distinct_from_no_match(self):
        block = COLLECTOR.split('    $proxyAlive = $null', 1)[1].split('# WinHTTP system', 1)[0]
        self.assertIn('Get-NetTCPConnection -State Listen -ErrorAction Stop', block)
        self.assertIn('Where-Object { $_.LocalPort -eq $localProxyPort }).Count -gt 0', block)
        self.assertIn("catch {\n            $proxyAlive = $null\n            $skipped.Add('proxy_listener:unavailable')", block)
        self.assertIn('if ($proxyAlive -eq $false)', block)
        self.assertIn('$null -eq $proxyAlive -or $proxyAlive -eq $true', COLLECTOR)

    def test_static_probe_boundaries(self):
        self.assertNotIn('Get-PnpDevice -PresentOnly -EA SilentlyContinue', COLLECTOR)
        self.assertEqual(COLLECTOR.count('Get-WinEvent -FilterHashtable'), 1)
        self.assertIn('NoMatchingEventsFound', COLLECTOR)
        for probe in ('vulkaninfo', 'nvidia-smi'):
            self.assertRegex(COLLECTOR, r'if \(\$SkipGpuWake\) \{[^}]+} elseif \(Get-Command ' + probe)
        self.assertIn('[ValidateRange(1, 8)]', COLLECTOR)
        self.assertIn('"$PROBE_TIMEOUT" 1 8', WRAPPER)


if __name__ == '__main__':
    unittest.main()
