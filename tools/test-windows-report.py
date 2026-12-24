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
                            os_build='123', uptime_hours=1, is_admin=False, session_id=0),
            domains={d: dict(status='ok', skipped=[], data={'count': 0}, elapsed_ms=1) for d in DOMAINS},
            findings=[], summary=dict(verdict='HEALTHY', p0_critical=0, p1_warning=0,
                                      p2_info=0, domain_errors=0, domain_partials=0))

    def read_report(self, content=None):
        self.path.write_text(content if content is not None else json.dumps(self.doc))
        return subprocess.run([sys.executable, '-IB', '-', self.path, self.dest, '0'],
                              input=READER, text=True, capture_output=True, timeout=5)

    def test_valid_partial_and_private_mode(self):
        self.doc['domains'][DOMAINS[0]].update(status='partial', skipped=['unavailable'])
        self.doc['summary']['domain_partials'] = 1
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
