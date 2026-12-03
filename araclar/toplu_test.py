"""Autotest botunu N kez paralel çalıştırıp özet çıkarır.
Kullanım: python araclar/toplu_test.py [N=12] [ek godot argümanları...]
"""
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT", os.path.expanduser(
    r"~\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"))
N = int(sys.argv[1]) if len(sys.argv) > 1 else 12
EXTRA = sys.argv[2:]


def run(i):
    p = subprocess.run([GODOT, "--headless", "--path", ROOT, "--", "--autotest"] + EXTRA,
                       capture_output=True, timeout=600, encoding="utf-8", errors="replace")
    return p.stdout + p.stderr


with ThreadPoolExecutor(max_workers=6) as ex:
    logs = list(ex.map(run, range(N)))

wins = 0
errors = 0
waves = []
losses_per_run = []
times = {}
for log in logs:
    errors += len(re.findall(r"SCRIPT ERROR|Parse Error|ERROR:", log))
    m = re.search(r"KOŞU BİTTİ: (\w+) \| dalga (\d+)", log)
    if m:
        wins += m.group(1) == "ZAFER"
        waves.append(int(m.group(2)))
    losses_per_run.append(len(re.findall(r"KAYIP", log)))
    for w, s in re.findall(r"W(\d+) temiz \|(?:[^|]*\|)*? (\d+)s \|", log):
        times.setdefault(int(w), []).append(int(s))
    if "TAKILDI" in log:
        print("TAKILDI:", [l for l in log.splitlines() if "TAKILDI" in l][0][:200])

print(f"Koşu: {N} | zafer: {wins} ({100 * wins // max(1, N)}%) | hata satırı: {errors}")
print(f"Ulaşılan dalga: {sorted(waves)}")
print(f"Koşu başına kayıp savaş: {losses_per_run}")
print("Ortalama savaş süresi (sn) dalga başına:")
print("  " + "  ".join(f"W{w}:{sum(v) // len(v)}" for w, v in sorted(times.items())))
if errors:
    for log in logs:
        for l in log.splitlines():
            if "ERROR" in l:
                print("  ", l[:200])
                break
