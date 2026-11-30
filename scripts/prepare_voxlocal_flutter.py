#!/usr/bin/env python3
"""Apply VoxLocal platform permissions and Rust linker settings after flutter create."""
from pathlib import Path
import plistlib
import sys

root = Path(__file__).resolve().parents[1]
project = root / "voxlocal"
platform = sys.argv[1] if len(sys.argv) > 1 else "all"

if platform in ("all", "android"):
    manifest = project / "android/app/src/main/AndroidManifest.xml"
    if manifest.exists():
        text = manifest.read_text()
        permissions = (
            "android.permission.INTERNET",
            "android.permission.RECORD_AUDIO",
            "android.permission.MODIFY_AUDIO_SETTINGS",
        )
        for permission in permissions:
            declaration = f'<uses-permission android:name="{permission}"/>'
            if permission not in text:
                text = text.replace("<application", f"{declaration}\n    <application", 1)
        manifest.write_text(text)

    # flutter_pcm_sound 3.3.3 pins API 33, but current AndroidX libraries
    # require a newer compile SDK. Configure the plugin without modifying the
    # pub cache; the app's targetSdk and minSdk remain unchanged.
    gradle = project / "android/build.gradle.kts"
    if gradle.exists():
        text = gradle.read_text()
        marker = "// VoxLocal: update flutter_pcm_sound compile SDK"
        if marker not in text:
            text += """
// VoxLocal: update flutter_pcm_sound compile SDK
subprojects {
    if (name == "flutter_pcm_sound") {
        afterEvaluate {
            extensions.configure<com.android.build.gradle.LibraryExtension> {
                compileSdk = 36
            }
        }
    }
}
"""
            gradle.write_text(text)

if platform in ("all", "ios"):
    plist = project / "ios/Runner/Info.plist"
    if plist.exists():
        values = plistlib.loads(plist.read_bytes())
        values["NSMicrophoneUsageDescription"] = (
            "VoxLocal uses your microphone to send voice directly to peers on your local network."
        )
        values["NSLocalNetworkUsageDescription"] = (
            "VoxLocal connects directly to voice peers on your local network."
        )
        plist.write_bytes(plistlib.dumps(values, sort_keys=False))

    # Flutter's Xcode configurations include these xcconfig files. Force-load
    # the static archive so Dart FFI can find its exported symbols at runtime.
    flag = 'OTHER_LDFLAGS = $(inherited) -force_load "$(SRCROOT)/Runner/libvoxlocal_engine.a"'
    for config in ("Debug.xcconfig", "Release.xcconfig"):
        path = project / "ios/Flutter" / config
        if path.exists():
            text = path.read_text()
            if flag not in text:
                path.write_text(text.rstrip() + "\n" + flag + "\n")
