#!/usr/bin/env bash
# Release APK gates (also usable locally): no INTERNET permission, 16 KB
# page alignment, size within budget. Prints a Markdown report on stdout;
# exits non-zero when a gate fails.
#   bash tool/ci/check_release_apk.sh build/app/outputs/flutter-apk/app-release.apk 24.0
set -euo pipefail
apk="$1"
budget_mb="$2"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
bt="$(ls -d "$sdk"/build-tools/* | sort -V | tail -1)"
fail=0

perms="$("$bt/aapt2" dump permissions "$apk")"
if grep -q "android.permission.INTERNET" <<<"$perms"; then
  internet="❌ requested"; fail=1
else
  internet="✅ not requested"
fi

if "$bt/zipalign" -c -P 16 -v 4 "$apk" >/dev/null 2>&1; then
  aligned="✅ yes"
else
  aligned="❌ no"; fail=1
fi

bytes="$(wc -c <"$apk" | tr -d ' ')"
mb="$(awk -v b="$bytes" 'BEGIN { printf "%.2f", b / 1000000 }')"
if awk -v m="$mb" -v x="$budget_mb" 'BEGIN { exit !(m > x) }'; then
  size="❌ ${mb} MB (budget ${budget_mb} MB)"; fail=1
else
  size="✅ ${mb} MB (budget ${budget_mb} MB)"
fi

cat <<MD
### Release APK checks

| Gate | Result |
|---|---|
| INTERNET permission | ${internet} |
| 16 KB aligned | ${aligned} |
| Size | ${size} |

<details><summary>Permissions</summary>

\`\`\`
${perms}
\`\`\`
</details>
MD
exit "$fail"
