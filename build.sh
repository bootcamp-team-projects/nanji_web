#!/usr/bin/env bash
set -euo pipefail
export CI=true
flutter config --no-analytics
flutter pub get
[ -z "${FORMAT:-}" ] || { dart fix --apply; dart format --line-length 100 lib test; }
flutter analyze
flutter test --timeout 60s
flutter build web --release --no-web-resources-cdn ${API_BASE_URL:+--dart-define=API_BASE_URL=$API_BASE_URL}
