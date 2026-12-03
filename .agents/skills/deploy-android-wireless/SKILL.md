---
name: deploy-android-wireless
description: >-
  Discover, connect, build, install, and launch the Android app onto the user's
  physical phone over Wi-Fi (ADB) or USB. Use whenever the user asks to install
  or test the Android app on their phone.
---

# Install on an Android phone

Package: read `applicationId` in `android/app/build.gradle.kts`. ADB is usually `$HOME/Library/Android/sdk/platform-tools/adb`; if Java is missing, set `JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"`. Commit changes first so the hash shown in the app matches `HEAD`.

1. Find the phone: `adb devices -l`, then `adb mdns services`. If mDNS is empty, run `adb kill-server && adb start-server` and retry. Connect with `adb connect <IP>:<PORT>` from the `_adb-tls-connect._tcp` entry. Only ask for a pairing code (`adb pair`) if this computer was never trusted (phone: Developer options > Wireless debugging).
2. Build: `android/gradlew -p android assembleDebug`
3. Install: `adb -s <SERIAL> install -r android/app/build/outputs/apk/debug/app-debug.apk`. On `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, tell the user it requires uninstalling the existing app (which erases its data) and ask before doing it.
4. Launch: `adb -s <SERIAL> shell am start -n <PACKAGE>/com.example.dualdeploy.MainActivity`
