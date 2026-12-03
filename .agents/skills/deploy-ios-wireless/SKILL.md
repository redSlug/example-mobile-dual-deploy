---
name: deploy-ios-wireless
description: >-
  Build, install, and launch the iOS app onto the user's physical iPhone
  wirelessly (or over USB) using xcodebuild and CoreDevice (devicectl). Use
  whenever the user asks to install or test the iOS app on their iPhone.
---

# Install on an iPhone

Bundle ID: read it from `ios/fastlane/Appfile`. Team ID: same file. Commit changes first so the hash shown in the app matches `HEAD`.

> `xcrun devicectl` and `xcodebuild` need Keychain and CoreDevice access outside any sandbox.

The phone needs Developer Mode on (Settings > Privacy & Security) and one earlier pairing with Xcode.

1. Find the device: `xcrun devicectl list devices | grep physical`. A paired iPhone on the same Wi-Fi is found without a cable.
2. Build:
   ```bash
   xcodebuild -project ios/DemoApp.xcodeproj -scheme DemoApp -configuration Debug \
     -destination id=<UDID> -derivedDataPath ios/DerivedData \
     DEVELOPMENT_TEAM=<TEAM_ID> -allowProvisioningUpdates build
   ```
3. Install: `xcrun devicectl device install app --device <UDID> ios/DerivedData/Build/Products/Debug-iphoneos/DemoApp.app`
4. Launch: `xcrun devicectl device process launch --device <UDID> <BUNDLE_ID>`. A "Locked" error means it installed; ask the user to unlock the phone.
