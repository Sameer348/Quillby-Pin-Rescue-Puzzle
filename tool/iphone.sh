#!/bin/bash
# Signs the newest cloud-built iPhone app on this Mac, installs it and opens it.
# Usage: tool/iphone.sh DEVICE_UDID PROFILE.mobileprovision SIGNING_IDENTITY_SHA1
set -euo pipefail
[ $# -eq 3 ] || { sed -n 2,3p "$0"; exit 1; }
udid=$1 profile=$2 identity=$3 id=com.quillby.pullpin.rescuepuzzle
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
run=$(gh run list -w iphone.yml -s success -L 1 --json databaseId -q '.[0].databaseId')
gh run download "$run" -n iphone -D "$tmp"
ditto -x -k "$tmp/app.zip" "$tmp"
app="$tmp/Runner.app"
cp "$profile" "$app/embedded.mobileprovision"
security cms -D -i "$profile" > "$tmp/profile.plist"
plutil -extract Entitlements xml1 -o "$tmp/ent.plist" "$tmp/profile.plist"
team=$(plutil -extract TeamIdentifier.0 raw "$tmp/profile.plist")
plutil -replace application-identifier -string "$team.$id" "$tmp/ent.plist"
for f in "$app"/Frameworks/*; do codesign -f -s "$identity" --timestamp=none "$f"; done
codesign -f -s "$identity" --timestamp=none --entitlements "$tmp/ent.plist" "$app"
codesign --verify --deep --strict "$app"
xcrun devicectl device install app --device "$udid" "$app"
xcrun devicectl device process launch --device "$udid" "$id"
