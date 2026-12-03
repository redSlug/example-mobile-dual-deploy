---
name: play-internal-deploy
description: >-
  How the Android app is signed and shipped to the Google Play internal testing
  track via CI. Use when touching Android release signing, the Play workflow, or
  the upload keystore.
---

# Play internal testing (CI)

- **Workflow:** `.github/workflows/android-play-internal.yml` (tags `android-v<versionName>` or manual dispatch; use the `deploy` skill). Runs `bundle exec fastlane internal` in `android/`.
- **Version code:** CI passes `-PversionCodeOverride = GITHUB_RUN_NUMBER + 100`. It must always exceed any code already uploaded to Play.

## Upload keystore (private, never commit)

- Keep it outside the repo and back up the file and password in a password manager.
- Never guess, search for, or print the password. Ask the user to run commands that need it.
- Check which key a keystore holds: `keytool -list -v -keystore <path>` and compare the SHA-256 with Play Console > App integrity > Upload key certificate.

## GitHub secrets expected by the workflow

`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `PLAY_SERVICE_ACCOUNT_JSON`. Setup steps are in `SETUP.md`.

## Common failures

- Package not found: the app does not exist in Play Console yet, or the first bundle was never uploaded by hand.
- Permission denied: the service account needs release permission on the app.
- "Only releases with status draft may be created on draft app": set `release_status: "draft"` in `android/fastlane/Fastfile` until the app is set up.
- Version code already used: raise the `+ 100` offset in the workflow.
