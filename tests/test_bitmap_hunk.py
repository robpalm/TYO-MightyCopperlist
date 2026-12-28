"""Ensure the Refined DOS executable stores its initialized bitmap tail."""

import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('verify_hunk', ROOT / 'tools/verify_hunk.py')
HUNK = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(HUNK)


class BitmapHunkTests(unittest.TestCase):
    @unittest.skipUnless(shutil.which('vasmm68k_mot') and shutil.which('vlink'),
                         'Amiga build tools are not on PATH')
    def test_vscode_link_preserves_bitmap(self):
        tasks = {item['label']: item for item in
                 json.loads((ROOT / '.vscode/tasks.json').read_text())['tasks']}
        with tempfile.TemporaryDirectory() as directory:
            base = Path(directory) / 'Demo'
            args_map = {
                '${config:amiga.buildDir}/${config:amiga.refinedName}': str(base),
                '${config:amiga.buildDir}/${config:amiga.refinedName}.o': str(base.with_suffix('.o')),
                '${config:amiga.sourceDir}/${config:amiga.entryFile}': 'src/main.s',
            }
            for label in ('Amiga: Assemble', 'Amiga: Build'):
                task = tasks[label]
                subprocess.run([task['command'], *[args_map.get(a, a) for a in task['args']]],
                               cwd=ROOT, check=True, capture_output=True)
            allocation_words, code, _ = HUNK.read_hunk(base)
            bitmap = (ROOT / 'assets/bitmap-2026.bin').read_bytes()
            self.assertEqual(len(code), allocation_words * 4)
            self.assertTrue(code.endswith(bitmap), 'initialized bitmap bytes were omitted')


if __name__ == '__main__':
    unittest.main()
