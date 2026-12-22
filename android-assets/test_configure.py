import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ASSETS = Path(__file__).resolve().parent


class ConfigureTest(unittest.TestCase):
    def test_gradle_templates(self):
        for filename in ('build.gradle', 'build.gradle.kts'):
            with self.subTest(filename=filename), tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                assets = root / 'android-assets'
                assets.mkdir()
                for name in ('configure.py', 'MainActivity.kt', 'DownloadService.kt', 'ic_luciernagas.xml'):
                    (assets / name).write_bytes((ASSETS / name).read_bytes())
                app = root / 'build_app/android/app'
                main = app / 'src/main'
                activity = main / 'kotlin/com/example/bajavid/MainActivity.kt'
                activity.parent.mkdir(parents=True)
                activity.write_text('original', encoding='utf-8')
                (main / 'AndroidManifest.xml').write_text(
                    '<manifest><application android:label="bajavid" '
                    'android:icon="@mipmap/ic_launcher"><activity></activity>'
                    '</application></manifest>', encoding='utf-8')
                (app / filename).write_text('minSdk = flutter.minSdkVersion', encoding='utf-8')
                subprocess.run([sys.executable, str(assets / 'configure.py')], cwd=root, check=True)
                gradle = (app / filename).read_text(encoding='utf-8')
                self.assertIn('minSdk = 29', gradle)
                self.assertIn('youtubedl-android:library:0.18.1', gradle)
                self.assertIn('Luciernagas', (main / 'AndroidManifest.xml').read_text(encoding='utf-8'))
                self.assertIn('foregroundServiceType="dataSync"', (main / 'AndroidManifest.xml').read_text(encoding='utf-8'))
                self.assertEqual(activity.read_bytes(), (ASSETS / 'MainActivity.kt').read_bytes())
                self.assertTrue((activity.parent / 'DownloadService.kt').exists())


if __name__ == '__main__':
    unittest.main()
