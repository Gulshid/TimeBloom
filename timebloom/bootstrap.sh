#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
command -v flutter >/dev/null || { echo 'Flutter must be installed and available on PATH.'; exit 1; }
# Generate native runners in a temporary folder without overwriting application source.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
flutter create --no-pub --org com.gulshid --project-name timebloom --platforms=android,ios,web,macos "$tmp/timebloom"
for platform in android ios web macos; do
  if [ ! -d "$platform" ]; then cp -R "$tmp/timebloom/$platform" .; fi
done
if [ ! -f .metadata ]; then cp "$tmp/timebloom/.metadata" .; fi
flutter pub get
echo 'Ready. Run flutter run or flutter run -d chrome.'
