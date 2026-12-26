"""Exercise the packaged resource layout without signing or launching the app."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


class SucrasePackageTests(unittest.TestCase):
    def test_only_one_current_stream_is_shared_with_the_helper(self):
        scripts = Path(__file__).resolve().parent
        plugins = scripts.parent / "Sources/CodexBarCore/Resources/Plugins"
        source = plugins / "sucrase-3.35.1.min.js"
        packed = source.with_suffix(".js.blood")
        with tempfile.TemporaryDirectory() as temp:
            app = Path(temp) / "Fixture.app"
            bundle = app / "Contents/Resources/CodexBar_CodexBarCore.bundle"
            resources = bundle / "Contents/Resources"
            resources.mkdir(parents=True)
            helper = app / "Contents/Helpers" / bundle.name
            helper.parent.mkdir()
            helper.symlink_to(Path("../Resources") / bundle.name)
            target = resources / packed.name
            shutil.copyfile(packed, target)

            def verify():
                return subprocess.run(
                    [sys.executable, scripts / "pack-sucrase.py", "--app", app],
                    capture_output=True, text=True, check=False)

            result = verify()
            self.assertEqual(result.returncode, 0, result.stderr)
            plain = resources / source.name
            plain.touch()
            self.assertNotEqual(verify().returncode, 0)
            plain.unlink()
            target.write_bytes(b"stale")
            self.assertNotEqual(verify().returncode, 0)
            shutil.copyfile(packed, target)
            helper.unlink()
            shutil.copytree(bundle, helper)
            self.assertNotEqual(verify().returncode, 0)
