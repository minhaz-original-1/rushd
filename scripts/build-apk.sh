#!/usr/bin/env bash
# Rushd নেটিভ — ডিবাগ APK বিল্ড (অনুমতি পেলে চালাতে হবে)।
# চালানোর আগে README.md-এর "Resume" ধাপে টুলচেইন তৈরি থাকতে হবে।
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export ANDROID_HOME="$ROOT/toolchain/android-sdk"
export PATH="$PATH:$ROOT/toolchain/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"
cd "$ROOT/rushd"
bash ../scripts/inject-env.sh
flutter pub get
flutter build apk --debug --dart-define-from-file=../.dart-define.json
echo "APK: $ROOT/rushd/build/app/outputs/flutter-apk/app-debug.apk"
ls -la build/app/outputs/flutter-apk/app-debug.apk
