import pathlib
import plistlib
import shutil
import subprocess
import tempfile
import unittest


class PrepareFlutterTest(unittest.TestCase):
    def test_ios_configuration_is_idempotent(self):
        with tempfile.TemporaryDirectory() as temp:
            root = pathlib.Path(temp)
            (root / 'scripts').mkdir()
            shutil.copy(pathlib.Path(__file__).resolve().parents[1] / 'scripts/prepare_voxlocal_flutter.py', root / 'scripts')
            flutter = root / 'voxlocal/ios/Flutter'
            runner = root / 'voxlocal/ios/Runner'
            flutter.mkdir(parents=True)
            runner.mkdir(parents=True)
            for config in ('Debug.xcconfig', 'Release.xcconfig'):
                (flutter / config).write_text('#include "Generated.xcconfig"\n')
            (runner / 'Info.plist').write_bytes(plistlib.dumps({'CFBundleName': 'VoxLocal'}))
            for _ in range(2):
                subprocess.run(['python3', str(root / 'scripts/prepare_voxlocal_flutter.py'), 'ios'], check=True)
            for config in ('Debug.xcconfig', 'Release.xcconfig'):
                text = (flutter / config).read_text()
                self.assertEqual(text.count('-force_load'), 1)
                self.assertIn('$(SRCROOT)/Runner/libvoxlocal_engine.a', text)
                self.assertIn('$(inherited)', text)
            values = plistlib.loads((runner / 'Info.plist').read_bytes())
            self.assertEqual(values['CFBundleName'], 'VoxLocal')
            self.assertIn('NSMicrophoneUsageDescription', values)
            self.assertIn('NSLocalNetworkUsageDescription', values)


if __name__ == '__main__':
    unittest.main()
