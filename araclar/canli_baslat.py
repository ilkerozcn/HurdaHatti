"""Canlı önizleme izleyicisini (canli.py) arka planda başlatır ve hemen döner.

Claude Code oturumu açılınca SessionStart kancası bunu çalıştırır.
- İzleyici zaten çalışıyorsa hiçbir şey yapmaz (canli.py'deki kilit dosyası).
- Çıktı araclar/canli.log dosyasına yazılır.
"""
import os
import subprocess
import sys

sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # Windows konsolu Türkçe karakterde çökmesin
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "araclar"))
import canli  # noqa: E402  (kilit kontrolü için)

if canli.already_running():
    print("[canlı] İzleyici zaten çalışıyor.")
    sys.exit(0)

log = open(os.path.join(ROOT, "araclar", "canli.log"), "w", encoding="utf-8")
flags = 0
if sys.platform == "win32":
    flags = subprocess.DETACHED_PROCESS | subprocess.CREATE_NEW_PROCESS_GROUP | subprocess.CREATE_NO_WINDOW
env = dict(os.environ, PYTHONIOENCODING="utf-8")
subprocess.Popen([sys.executable, os.path.join(ROOT, "araclar", "canli.py")], cwd=ROOT,
                 stdout=log, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL,
                 creationflags=flags, close_fds=True, env=env)
print("[canlı] İzleyici arka planda başlatıldı (çıktı: araclar/canli.log).")
