#!/usr/bin/env bash
# Kalıtım zincirinde aynı isimli fonksiyonları bulur. Üst dosyadaki fonksiyon alttakini
# SESSİZCE ezer (Godot hata vermez); bu yüzden her isim zincirde tek olmalı.
# Kullanım: bash araclar/cakisma_kontrol.sh   (çakışma yoksa çıkış kodu 0)
cd "$(dirname "$0")/.."
FILES="game.gd kod/veri.gd kod/durum.gd kod/ses.gd kod/gorsel.gd kod/robotlar.gd kod/makine.gd kod/pazar.gd kod/harita.gd kod/kosu.gd kod/savas_temel.gd kod/yetenekler.gd kod/makinist.gd kod/savas.gd kod/cizim_saha.gd kod/cizim_hud.gd kod/cizim_harita.gd kod/cizim_ekran.gd kod/girdi.gd kod/otomatik.gd"
out=$(for f in $FILES; do grep -oE "^func [A-Za-z_0-9]+" "$f" | sed "s|^func ||; s|$| $f|"; done | sort | awk '{c[$1]++; f[$1]=f[$1]" "$2} END {for (k in c) if (c[k]>1) print k":"f[k]}')
if [ -n "$out" ]; then
  echo "ÇAKIŞAN FONKSİYONLAR:"
  echo "$out"
  exit 1
fi
echo "Çakışma yok."
