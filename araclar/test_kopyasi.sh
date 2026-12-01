#!/usr/bin/env bash
# Projenin geçici bir kopyasını hazırlar: çalışma dosyaları + belirtilen dosyaların
# son commit'teki (HEAD) halleri. Paralel bir oturum o dosyalar üzerinde yarım iş
# yaparken testlerin onlardan etkilenmemesi için.
# Kullanım: bash araclar/test_kopyasi.sh <hedef_klasör> [HEAD'den alınacak dosyalar...]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DST="$1"; shift
rm -rf "$DST"
mkdir -p "$DST"
cd "$ROOT"
# izlenen + izlenmeyen (yok sayılmayan) dosyalar
git ls-files -co --exclude-standard | while IFS= read -r f; do
  [ -f "$f" ] || continue
  mkdir -p "$DST/$(dirname "$f")"
  cp "$f" "$DST/$f"
done
for f in "$@"; do
  if git cat-file -e "HEAD:$f" 2>/dev/null; then
    git show "HEAD:$f" > "$DST/$f"
  else
    rm -f "$DST/$f"
  fi
done
echo "Kopya hazır: $DST"
# Godot import önbelleği (yazı tipi vb.) — yoksa testler "Cannot open file" basar
GODOT="${GODOT:-$HOME/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
"$GODOT" --headless --path "$DST" --import >/dev/null 2>&1 || true
