# example-mobile-dual-deploy

A dummy iOS app and a dummy Android app in one repo, showing how to ship to **TestFlight** and **Google Play internal testing** by pushing a git tag.

```bash
git tag ios-v1.0.0          # -> TestFlight
git tag android-v1.0.0      # -> Play internal testing
git push origin ios-v1.0.0 android-v1.0.0
```

Ordinary pushes deploy nothing. Both apps just show their version and commit hash, so testers can confirm which build they have.

> [!CAUTION]
> **The iOS workflow runs on a macOS runner. macOS minutes cost far more than Linux minutes, and each run downloads the iOS runtime and builds the app, so use the iOS builds sparingly to prevent blowing through your GitHub CI credits.**

**Deploys will not work until you complete [SETUP.md](SETUP.md)** with your own Apple and Google accounts. No credentials are included. Local builds work without any setup; signing and store uploads need your accounts.

## Layout

| Path | What it is |
| --- | --- |
| `.github/workflows/testflight.yml` | iOS deploy (macOS runner) |
| `.github/workflows/android-play-internal.yml` | Android deploy (Linux runner) |
| `ios/` | SwiftUI app and fastlane (signing with `match`) |
| `android/` | Kotlin app and fastlane (upload keystore) |
| `scripts/configure.sh` | Swaps the placeholders for your identifiers |
| `.agents/skills/` | Agent skills, linked into `.claude/skills/` for Claude Code |

## Skills

| Skill | Use |
| --- | --- |
| `/deploy` | Check state and version, tag, push, watch CI |
| `play-internal-deploy` | Android signing and Play troubleshooting |
| `deploy-ios-wireless` | Install on your iPhone from your Mac |
| `deploy-android-wireless` | Install on your Android phone over Wi-Fi |

## Build locally

```bash
export ANDROID_HOME="$HOME/Library/Android/sdk"        # wherever your Android SDK is
(cd android && ./gradlew assembleDebug)                # needs JDK 17 or 21
xcodebuild -project ios/DemoApp.xcodeproj -scheme DemoApp \
  -destination 'generic/platform=iOS Simulator' build  # needs Xcode 16+
```

## Copying this into your own project

Open your project in a coding agent and say:

> Using the example-mobile-dual-deploy repo at `<path>` as the reference, add tag-driven TestFlight and Play internal testing deploys to this project. Copy the workflows, fastlane folders and skills, replace the app names, bundle ID, package name and version paths with this project's, and then walk me through SETUP.md. Never commit keys or passwords.

## How it works

- A tag must match the project's version (`MARKETING_VERSION` or `versionName`), or the run stops early.
- iOS build number = latest TestFlight build + 1. Android version code = workflow run number + 100.
- Each successful run also creates a GitHub release (`testflight/<n>` or `play-internal/<n>`).
- Running a workflow by hand from the Actions tab skips the version check.
