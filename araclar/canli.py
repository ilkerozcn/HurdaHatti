"""Hurda Hattı canlı önizleme.

Oyunu ayrı pencerede açar; proje dosyaları değişince oyunu kapatıp yeniden açar.
Çalıştırma (proje klasöründe):  python araclar/canli.py
Godot yolu farklıysa:            python araclar/canli.py "C:/yol/Godot_console.exe"
  ya da GODOT ortam değişkeni.
Durdurmak için: Ctrl+C
"""
import ctypes
import os
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_GODOT = os.path.expanduser(
    r"~\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe")
GODOT = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("GODOT", DEFAULT_GODOT)

WATCH_EXT = {".gd", ".tscn", ".tres", ".gdshader", ".godot", ".png", ".ttf", ".wav", ".ogg"}
SKIP_DIRS = {".godot", ".git", "_eski", "araclar"}
WIN_W, WIN_H = 960, 540


def snapshot() -> dict:
    out = {}
    for d, dirs, files in os.walk(ROOT):
        dirs[:] = [x for x in dirs if x not in SKIP_DIRS]
        for f in files:
            if os.path.splitext(f)[1].lower() in WATCH_EXT:
                p = os.path.join(d, f)
                try:
                    out[p] = os.stat(p).st_mtime_ns
                except OSError:
                    pass
    return out


def window_args() -> list:
    """Pencereyi ekranın sağ üstüne yerleştir."""
    try:
        user32 = ctypes.windll.user32
        user32.SetProcessDPIAware()

        class RECT(ctypes.Structure):
            _fields_ = [("l", ctypes.c_long), ("t", ctypes.c_long), ("r", ctypes.c_long), ("b", ctypes.c_long)]
        r = RECT()
        user32.SystemParametersInfoW(0x30, 0, ctypes.byref(r), 0)  # SPI_GETWORKAREA
        x = max(r.l, r.r - WIN_W - 12)
        y = r.t + 40
        return ["--resolution", f"{WIN_W}x{WIN_H}", "--position", f"{x},{y}"]
    except Exception:
        return ["--resolution", f"{WIN_W}x{WIN_H}"]


def start():
    print(f"\n[canlı] {time.strftime('%H:%M:%S')}  oyun başlatılıyor...", flush=True)
    return subprocess.Popen([GODOT, "--path", ROOT] + window_args(), cwd=ROOT)


def stop(p):
    if p and p.poll() is None:
        p.terminate()
        try:
            p.wait(5)
        except subprocess.TimeoutExpired:
            p.kill()


def changed(a: dict, b: dict) -> list:
    return [os.path.relpath(k, ROOT) for k in set(a) | set(b) if a.get(k) != b.get(k)]


PID_FILE = os.path.join(ROOT, "araclar", ".canli.pid")


def pid_alive(pid: int) -> bool:
    # Windows: süreci açıp hâlâ çalışıyor mu bak (os.kill Windows'ta süreci öldürür, kullanılmaz)
    if sys.platform == "win32":
        k = ctypes.windll.kernel32
        h = k.OpenProcess(0x1000, False, pid)  # PROCESS_QUERY_LIMITED_INFORMATION
        if not h:
            return False
        code = ctypes.c_ulong()
        ok = k.GetExitCodeProcess(h, ctypes.byref(code))
        k.CloseHandle(h)
        return bool(ok) and code.value == 259  # STILL_ACTIVE
    try:
        os.kill(pid, 0)
        return True
    except OSError:
        return False


def already_running() -> bool:
    try:
        pid = int(open(PID_FILE).read().strip())
    except (OSError, ValueError):
        return False
    return pid != os.getpid() and pid_alive(pid)


def main():
    if not os.path.isfile(GODOT):
        sys.exit(f"[canlı] Godot bulunamadı: {GODOT}\n  Yolu argüman olarak ver ya da GODOT ortam değişkenini ayarla.")
    if already_running():
        print("[canlı] İzleyici zaten çalışıyor, ikinci kopya açılmadı.", flush=True)
        return
    with open(PID_FILE, "w") as f:
        f.write(str(os.getpid()))
    print("[canlı] Dosyalar izleniyor. Değişiklikte oyun yeniden açılır. Durdurmak: Ctrl+C", flush=True)
    state = snapshot()
    proc = start()
    closed_note = False
    try:
        while True:
            time.sleep(0.5)
            if proc.poll() is not None and not closed_note:
                print("[canlı] Pencere kapandı. Bir dosya değişince yeniden açılacak.", flush=True)
                closed_note = True
            now = snapshot()
            diff = changed(state, now)
            if not diff:
                continue
            # kaydetme bitene kadar bekle (birden çok dosya art arda yazılabilir)
            while True:
                time.sleep(0.4)
                later = snapshot()
                if later == now:
                    break
                now = later
            diff = changed(state, now)
            state = now
            print("[canlı] Değişti: " + ", ".join(sorted(diff)[:6]) + (" ..." if len(diff) > 6 else ""), flush=True)
            stop(proc)
            proc = start()
            closed_note = False
    except KeyboardInterrupt:
        print("\n[canlı] Durduruluyor.", flush=True)
    finally:
        stop(proc)
        try:
            if int(open(PID_FILE).read().strip()) == os.getpid():
                os.remove(PID_FILE)
        except (OSError, ValueError):
            pass


if __name__ == "__main__":
    main()
