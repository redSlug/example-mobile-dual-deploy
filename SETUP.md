# One-time setup

Work through these in order. Expect an hour or two, plus any waiting on Apple or Google account approval.

## 0. What you need

- Paid [Apple Developer Program](https://developer.apple.com/programs/) membership, signed in as Account Holder or Admin
- [Google Play developer account](https://play.google.com/console/signup)
- A Mac with Xcode 16 or newer (open it once to accept the license)
- JDK 17 or 21, and the Android SDK (installing Android Studio gives you both)
- Ruby 3.x with Bundler (`brew install ruby`; the macOS system Ruby is too old)
- [GitHub CLI](https://cli.github.com), signed in with `gh auth login`

## 1. Make your own copy and configure it

Copy the files into a new private repo of your own, so your secrets and releases stay with you:

```bash
git clone <URL of this repo> my-app && cd my-app
rm -rf .git && git init -b main
scripts/configure.sh com.acme.myapp com.acme.myapp ABCDE12345 git@github.com:<YOU>/<CERTS_REPO>.git
git add -A && git commit -m "Initial setup"
gh repo create my-app --private --source . --push
```

The four arguments are your iOS bundle ID, Android package name, Apple team ID (developer.apple.com > Membership details) and the SSH URL of the certificates repo you create in step 2. Pick the IDs carefully: the stores do not let you change them after the first upload.

Run all later commands from the root of `my-app`.

## 2. iOS / TestFlight

1. Register your bundle ID and create the app in App Store Connect.
2. Create an App Store Connect API key (Users and Access > Integrations) with App Manager access. Note the key ID and issuer ID, and download the `.p8` file.
3. Create an empty **private** repo for certificates, using the name you gave `configure.sh`:
   ```bash
   gh repo create <YOU>/<CERTS_REPO> --private
   ```
4. Fill it once from your Mac. It asks for your Apple ID sign-in and a new passphrase; save the passphrase, it becomes `MATCH_PASSWORD`. This needs SSH access to GitHub from your Mac.
   ```bash
   (cd ios && bundle install && bundle exec fastlane match appstore --readonly false)
   ```
5. Make a deploy key and add the public half to the certificates repo (read access is enough):
   ```bash
   ssh-keygen -t ed25519 -N "" -f ~/match_deploy
   gh repo deploy-key add ~/match_deploy.pub --repo <YOU>/<CERTS_REPO>
   ```
6. Add the secrets to this repo:
   ```bash
   gh secret set APP_STORE_CONNECT_API_KEY_ID          # paste when prompted
   gh secret set APP_STORE_CONNECT_API_KEY_ISSUER_ID
   base64 -i AuthKey_XXXX.p8 | gh secret set APP_STORE_CONNECT_API_KEY_CONTENT
   gh secret set MATCH_PASSWORD
   gh secret set MATCH_SSH_PRIVATE_KEY < ~/match_deploy
   ```
   Then delete the local key files: `rm ~/match_deploy ~/match_deploy.pub`. Delete the `.p8` too once it is saved in your password manager.
7. In TestFlight, create an internal testing group and add yourself.

## 3. Android / Play internal testing

1. Create an upload keystore outside the repo and save it and its password in a password manager. `keytool` uses one password for both the store and the key, so enter the same value for both password secrets below.
   ```bash
   keytool -genkeypair -v -keystore ~/upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
   ```
2. Create the app in Play Console with Play App Signing. A new app needs its first bundle uploaded by hand:
   ```bash
   export ANDROID_HOME="$HOME/Library/Android/sdk"
   printf 'Keystore password: '; read -rs ANDROID_KEYSTORE_PASSWORD; echo
   export ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_PASSWORD="$ANDROID_KEYSTORE_PASSWORD"
   export ANDROID_KEYSTORE_PATH="$HOME/upload.jks" ANDROID_KEY_ALIAS=upload
   (cd android && ./gradlew bundleRelease)
   # upload android/app/build/outputs/bundle/release/app-release.aab to Internal testing
   ```
3. In Google Cloud, enable the **Google Play Android Developer API**, create a service account, and download a JSON key.
4. In Play Console > Users and permissions, invite the service account with release permission for the app.
5. Add testers under Internal testing and send them the opt-in link.
6. Add the secrets:
   ```bash
   base64 -i ~/upload.jks | gh secret set ANDROID_KEYSTORE_BASE64
   gh secret set ANDROID_KEYSTORE_PASSWORD
   gh secret set ANDROID_KEY_ALIAS
   gh secret set ANDROID_KEY_PASSWORD
   gh secret set PLAY_SERVICE_ACCOUNT_JSON < /path/to/service-account.json
   ```
   Keep the JSON key outside the repo.

## 4. Deploy

Check that all ten secrets are listed by `gh secret list`, then run `/deploy` in Claude Code, or:

```bash
git tag ios-v1.0.0 && git tag android-v1.0.0
git push origin ios-v1.0.0 android-v1.0.0
gh run list          # then: gh run watch <id>
```

The tag must match the version in the project. macOS runners cost more than Linux runners on private repos.

## Troubleshooting

Read the failing step with `gh run view <id> --log-failed`.

| Symptom | Fix |
| --- | --- |
| "Tag says X but the project says Y" | Change the version in the project, commit, and push a new tag |
| `match` cannot clone the certificates repo | Check the deploy key is on that repo and `MATCH_SSH_PRIVATE_KEY` holds the private half |
| `match` finds no certificate or profile | Run step 2.4 again; CI only reads, it never creates them |
| Apple: "train is closed for new build submissions" | That version is already released; raise `MARKETING_VERSION` |
| Build uploaded but not in TestFlight | Wait for processing, then check App Store Connect for warnings |
| Play: package not found | Create the app and upload the first bundle by hand (step 3.2) |
| Play: permission denied | Give the service account release permission on the app |
| Play: "Only releases with status draft may be created on draft app" | Set `release_status: "draft"` in `android/fastlane/Fastfile` until the app is set up |
| Play: version code already used | Raise the `+ 100` offset in the Android workflow (it appears in both steps). Start a new run instead of re-running an old one, which reuses its number |
| Wrong signing key | The keystore secret must be the same upload key as your first upload |
