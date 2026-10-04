#!/usr/bin/env bash
# Release APK gates (also usable locally): no INTERNET permission, 16 KB
# page alignment, no debug info in the Dart code, size within budget.
# Prints a Markdown report on stdout; exits non-zero when a gate fails.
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

# gen_snapshot writes libapp.so with DWARF and a symbol table (readable
# Dart names); AGP strips them before packaging. Fail if any survive.
debug_sections="$(unzip -p "$apk" 'lib/*/libapp.so' | python3 -c '
import struct, sys
elf = sys.stdin.buffer.read()
shoff, = struct.unpack_from("<Q", elf, 0x28)
shentsize, shnum, shstrndx = struct.unpack_from("<HHH", elf, 0x3A)
def header(i):  # (name offset, file offset) of section i
    name, = struct.unpack_from("<I", elf, shoff + i * shentsize)
    offset, = struct.unpack_from("<Q", elf, shoff + i * shentsize + 0x18)
    return name, offset
strings = header(shstrndx)[1]
names = [elf[strings + header(i)[0]:].split(b"\0", 1)[0].decode() for i in range(shnum)]
print(" ".join(n for n in names if n.startswith(".debug") or n in (".symtab", ".strtab")))
')"
if [[ -z "$debug_sections" ]]; then
  stripped="✅ no DWARF or symbol table"
else
  stripped="❌ libapp.so has ${debug_sections}"; fail=1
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
| Dart code stripped | ${stripped} |
| Size | ${size} |

<details><summary>Permissions</summary>

\`\`\`
${perms}
\`\`\`
</details>
MD
exit "$fail"
