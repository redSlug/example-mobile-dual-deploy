---
name: deploy
description: >-
  Deliberately deploy this app to TestFlight (iOS) and/or Google Play internal
  testing (Android) by pushing a version tag. Use when the user says deploy,
  ship, release, push a build, or /deploy. Checks the repo state and version
  first, then tags, pushes, and watches the CI run.
---

# Deploy (tag-driven)

Pushing a tag is the only thing that deploys. Ordinary pushes to `main` do **not**.

| Tag | Workflow | Result |
|---|---|---|
| `ios-v<version>` e.g. `ios-v1.0.0` | `testflight.yml` | TestFlight build |
| `android-v<version>` e.g. `android-v1.0.0` | `android-play-internal.yml` | Play internal testing build |

CI first checks that the tag version equals the version in the project and fails fast if not:
- iOS: `MARKETING_VERSION` in `ios/DemoApp.xcodeproj/project.pbxproj` (two lines, Debug and Release).
- Android: `versionName` in `android/app/build.gradle.kts`. `versionCode` is set by CI (run number + 100); never edit it for a deploy.

iOS build numbers are automatic (TestFlight latest + 1).
To deploy both platforms from one commit, push both tags together (GitHub skips workflows if more than 3 tags arrive at once).

## Procedure

1. **Preconditions.** On `main`, `git status --porcelain` empty, and after `git fetch origin` `main` is not behind `origin/main`. Stop and say why if not. Check `gh secret list` has the secrets in `SETUP.md`, and that no placeholders remain (`git grep -n "CHANGE ME\|YOUR_\|com\.example" -- ios android` prints nothing; if it does, run `scripts/configure.sh`).
2. **Ask what to deploy** (TestFlight, Play, or both), unless the user already said. Show for each platform the last tag (`git tag -l 'ios-v*' --sort=-v:refname | head -1`), the current version, and the commits since that tag (`git log --oneline <tag>..HEAD -- ios`).
3. **Version check.** If the current version equals the last tag's version, suggest a bump and let the user choose. Apple rejects new builds of a version already released on the App Store, and only the user knows whether it was.
4. **Bump (only if needed)** and commit as "Bump <platform> version to X".
5. **Push and tag.** `git push origin main`, tag, then push the tags in one command, e.g. `git push origin ios-v1.0.1 android-v1.0.1`. Never reuse or move an existing tag.
6. **Watch.** `gh run list --workflow <file> --limit 1`, then `gh run watch <id> --exit-status`.
7. **Report** the version and commit (`git rev-parse --short HEAD`, also shown in the app), then give install steps:
   - iPhone: open TestFlight and tap Update/Install. Apple can take several minutes to process a build. Builds expire after 90 days.
   - Android: open the internal testing opt-in link (Play Console > Internal testing > Testers) signed in as a tester account. If the old version still shows, clear the Play Store cache. A locally installed build must be uninstalled first (different signing key).

On failure read `gh run view <id> --log-failed`.
