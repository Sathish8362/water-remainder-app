"""Patches the Android project that `flutter create` generates.

Run from the project root, after `flutter create --platforms=android .`:
    python3 tool/patch_android.py

It adds what the reminder plugin needs (permissions, boot receivers, notification
icon, Java desugaring), sets the app name, and installs the launcher icon.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path("android/app")
MANIFEST = ROOT / "src/main/AndroidManifest.xml"
RES = ROOT / "src/main/res"

PERMS = """
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
"""

RECEIVERS = """
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
"""

ICON_XML = """<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
  <path android:fillColor="#FFFFFFFF"
      android:pathData="M12,2.5C12,2.5 5.5,9.5 5.5,14.2C5.5,17.9 8.4,20.8 12,20.8C15.6,20.8 18.5,17.9 18.5,14.2C18.5,9.5 12,2.5 12,2.5Z"/>
</vector>
"""

KEEP_XML = """<?xml version="1.0" encoding="utf-8"?>
<resources xmlns:tools="http://schemas.android.com/tools"
    tools:keep="@drawable/ic_notification" />
"""


def fail(msg):
    print("PATCH ERROR:", msg)
    sys.exit(1)


def patch_manifest():
    if not MANIFEST.exists():
        fail(f"{MANIFEST} not found. Run `flutter create --platforms=android .` first.")
    text = MANIFEST.read_text(encoding="utf-8")
    if "POST_NOTIFICATIONS" not in text:
        text, n = re.subn(r"(<manifest[^>]*>)", r"\1" + PERMS, text, count=1)
        if n != 1:
            fail("could not find <manifest> tag")
    if "ScheduledNotificationBootReceiver" not in text:
        if "</application>" not in text:
            fail("could not find </application>")
        text = text.replace("</application>", RECEIVERS + "    </application>", 1)
    text = re.sub(r'android:label="[^"]*"', 'android:label="Water Reminder"', text, count=1)
    MANIFEST.write_text(text, encoding="utf-8")
    print("manifest patched")


def patch_gradle():
    kts = ROOT / "build.gradle.kts"
    groovy = ROOT / "build.gradle"
    if kts.exists():
        path, is_kts = kts, True
    elif groovy.exists():
        path, is_kts = groovy, False
    else:
        fail("android/app/build.gradle(.kts) not found")
    text = path.read_text(encoding="utf-8")
    if "desugar_jdk_libs" in text:
        print("gradle already patched")
        return
    flag = "isCoreLibraryDesugaringEnabled = true" if is_kts else "coreLibraryDesugaringEnabled true"
    text, n = re.subn(r"(compileOptions\s*\{)", r"\1\n        " + flag, text, count=1)
    if n != 1:
        fail("could not find compileOptions block in the gradle file")
    dep = (
        '\n\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
        if is_kts
        else "\n\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'\n}\n"
    )
    path.write_text(text + dep, encoding="utf-8")
    print("gradle patched:", path)


def add_resources():
    (RES / "drawable").mkdir(parents=True, exist_ok=True)
    (RES / "raw").mkdir(parents=True, exist_ok=True)
    (RES / "drawable/ic_notification.xml").write_text(ICON_XML, encoding="utf-8")
    (RES / "raw/keep.xml").write_text(KEEP_XML, encoding="utf-8")
    print("notification icon added")


def install_launcher_icon():
    src = pathlib.Path("assets/icon.png")
    if not src.exists():
        print("assets/icon.png missing, keeping default launcher icon")
        return
    try:
        from PIL import Image
    except ImportError:
        print("Pillow not installed, keeping default launcher icon")
        return
    img = Image.open(src).convert("RGBA")
    for folder, size in [("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)]:
        out = RES / f"mipmap-{folder}"
        if out.exists():
            img.resize((size, size), Image.LANCZOS).save(out / "ic_launcher.png")
    print("launcher icon installed")


if __name__ == "__main__":
    patch_manifest()
    patch_gradle()
    add_resources()
    install_launcher_icon()
