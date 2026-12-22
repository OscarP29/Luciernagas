"""Aplica la configuración Android al proyecto temporal creado por Flutter."""
from pathlib import Path
import shutil

root = Path('build_app')
main = root / 'android/app/src/main'
manifest = main / 'AndroidManifest.xml'
text = manifest.read_text(encoding='utf-8')
text = text.replace('<application', '''<uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <application''', 1)
text = text.replace('android:label="bajavid"', 'android:label="Luciernagas"')
text = text.replace('android:icon="@mipmap/ic_launcher"', 'android:icon="@drawable/ic_luciernagas" android:extractNativeLibs="true"')
text = text.replace('</activity>', '''<intent-filter>
                <action android:name="android.intent.action.SEND" />
                <category android:name="android.intent.category.DEFAULT" />
                <data android:mimeType="text/plain" />
            </intent-filter>
        </activity>''', 1)
text = text.replace('</application>', '''<service android:name=".DownloadService"
            android:exported="false" android:foregroundServiceType="dataSync" />
    </application>''', 1)
manifest.write_text(text, encoding='utf-8')

gradle_kotlin = root / 'android/app/build.gradle.kts'
gradle_groovy = root / 'android/app/build.gradle'
gradle = gradle_kotlin if gradle_kotlin.exists() else gradle_groovy
text = gradle.read_text(encoding='utf-8')
assert 'flutter.minSdkVersion' in text, 'Plantilla Flutter inesperada'
text = text.replace('flutter.minSdkVersion', '29')
if gradle == gradle_kotlin:
    text += '''\n\ndependencies {
    implementation("io.github.junkfood02.youtubedl-android:library:0.18.1")
    implementation("io.github.junkfood02.youtubedl-android:ffmpeg:0.18.1")
}\n'''
else:
    text += '''\n\ndependencies {
    implementation 'io.github.junkfood02.youtubedl-android:library:0.18.1'
    implementation 'io.github.junkfood02.youtubedl-android:ffmpeg:0.18.1'
}\n'''
gradle.write_text(text, encoding='utf-8')

drawable = main / 'res/drawable'
drawable.mkdir(parents=True, exist_ok=True)
shutil.copy('android-assets/ic_luciernagas.xml', drawable)
activity = main / 'kotlin/com/example/bajavid/MainActivity.kt'
assert activity.exists(), 'No se encontró MainActivity generado'
shutil.copy('android-assets/MainActivity.kt', activity)
shutil.copy('android-assets/DownloadService.kt', activity.parent)
