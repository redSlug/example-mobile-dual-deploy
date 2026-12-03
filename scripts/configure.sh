#!/usr/bin/env bash
# Replace the placeholders with your own identifiers. Run once, from a clean checkout.
set -euo pipefail

if [ $# -ne 4 ]; then
  echo "usage: $0 <ios-bundle-id> <android-package> <apple-team-id> <certs-repo-ssh-url>"
  echo "e.g.:  $0 com.acme.myapp com.acme.myapp ABCDE12345 git@github.com:acme/certs.git"
  exit 1
fi
export BUNDLE_ID="$1" PACKAGE="$2" TEAM_ID="$3" CERTS_URL="$4"

segment='[a-z][a-z0-9]*'
for id in "$BUNDLE_ID" "$PACKAGE"; do
  [[ "$id" =~ ^$segment(\.$segment)+$ ]] || { echo "error: '$id' must look like com.acme.myapp (lowercase letters, digits, dots)"; exit 1; }
done
[[ "$TEAM_ID" =~ ^[A-Z0-9]{10}$ ]] || { echo "error: team ID must be 10 characters, A-Z and 0-9"; exit 1; }
[[ "$CERTS_URL" =~ ^git@github\.com:.+/.+\.git$ ]] || { echo "error: certs URL must look like git@github.com:OWNER/REPO.git"; exit 1; }

cd "$(dirname "$0")/.."
old_dir=android/app/src/main/java/com/example/dualdeploy
[ -d "$old_dir" ] || { echo "error: already configured ($old_dir is gone)"; exit 1; }

edit() { perl -pi -e "$1" "${@:2}"; }

edit 's/com\.example\.dualdeploy/$ENV{BUNDLE_ID}/g' \
  ios/fastlane/Appfile ios/fastlane/Matchfile ios/fastlane/Fastfile ios/DemoApp.xcodeproj/project.pbxproj
edit 's/com\.example\.dualdeploy/$ENV{PACKAGE}/g' \
  android/app/build.gradle.kts android/fastlane/Appfile "$old_dir/MainActivity.kt" \
  .agents/skills/deploy-android-wireless/SKILL.md
edit 's/YOUR_TEAM_ID/$ENV{TEAM_ID}/g' ios/fastlane/Appfile ios/fastlane/Matchfile ios/fastlane/Fastfile
edit 's/git\@github\.com:YOUR_GITHUB_USER\/YOUR_CERTS_REPO\.git/$ENV{CERTS_URL}/g' ios/fastlane/Matchfile
edit 's/ *(#|\/\/) CHANGE ME//' \
  ios/fastlane/Appfile ios/fastlane/Matchfile ios/fastlane/Fastfile android/fastlane/Appfile android/app/build.gradle.kts

new_dir="android/app/src/main/java/${PACKAGE//.//}"
mkdir -p "$new_dir"
mv "$old_dir/MainActivity.kt" "$new_dir/"
find android/app/src/main/java -type d -empty -delete

echo "Done. Review with 'git diff', then commit."
