"""Spoiler-free tests for the audit_maps CLI using invented maps only."""
import json
import pathlib
import subprocess
import sys
import tempfile
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parents[1] / 'audit_maps.py'


class MapAuditCLITest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.mapfile = pathlib.Path(self.tmp.name) / 'maps.json'
        self.mapfile.write_text(json.dumps({"maps": {
            "entry": {"w": 4, "h": 4, "ents": [
                {"kind": "door", "id": "door", "to": "room", "tx": 2, "ty": 2}
            ]},
            "room": {"w": 4, "h": 4, "ents": []}
        }}), encoding='utf-8')

    def run_audit(self, *args):
        return subprocess.run([sys.executable, '-I', str(SCRIPT), *args],
                              cwd=self.tmp.name, text=True, capture_output=True)

    def test_selected_map(self):
        result = self.run_audit(self.tmp.name, '--map', 'room')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('maps checked: 1', result.stdout)

    def test_default_directory_and_all(self):
        result = self.run_audit('--all')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('maps checked: 2', result.stdout)

    def test_unknown_map_is_not_a_successful_empty_audit(self):
        result = self.run_audit('--map', 'typo')
        self.assertEqual(result.returncode, 2)
        self.assertIn('unknown map ID', result.stderr)
        self.assertNotIn('maps checked: 0', result.stdout)

    def test_missing_map_flag_value_uses_cli_error(self):
        result = self.run_audit('--map')
        self.assertEqual(result.returncode, 2)
        self.assertIn('expected one argument', result.stderr)
        self.assertNotIn('Traceback', result.stderr)

    def test_empty_dataset_is_not_a_successful_audit(self):
        self.mapfile.write_text('{"maps": {}}', encoding='utf-8')
        result = self.run_audit()
        self.assertEqual(result.returncode, 2)
        self.assertIn('non-empty maps object', result.stderr)

    def test_missing_dataset_uses_cli_error(self):
        self.mapfile.unlink()
        result = self.run_audit()
        self.assertEqual(result.returncode, 2)
        self.assertIn('cannot load maps.json', result.stderr)
        self.assertNotIn('Traceback', result.stderr)


if __name__ == '__main__':
    unittest.main()
