#!/usr/bin/env bash
set -euo pipefail
apk="${1:-build/app/outputs/flutter-apk/app-release.apk}"
sdk="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-$HOME/Android/Sdk}}"
if command -v apkanalyzer >/dev/null; then
  analyzer=apkanalyzer
else
  analyzer="$sdk/cmdline-tools/latest/bin/apkanalyzer"
fi
permissions="$("$analyzer" manifest permissions "$apk")"
if grep -Fxq 'android.permission.INTERNET' <<< "$permissions"; then
  echo 'O APK solicita android.permission.INTERNET.' >&2
  exit 1
fi
manifest="$("$analyzer" manifest print "$apk")"
if [[ "$("$analyzer" manifest min-sdk "$apk")" != 24 ]]; then
  echo 'O SDK mínimo do APK diverge do alvo Android 7.' >&2
  exit 1
fi
grep -Fq 'android:allowBackup="false"' <<< "$manifest"
grep -Fq 'android:dataExtractionRules=' <<< "$manifest"
echo 'Manifesto release verificado: sem INTERNET e com regras de backup.'
