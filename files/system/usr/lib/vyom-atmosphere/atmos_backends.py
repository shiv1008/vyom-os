"""Vyom OS v5.0 (Living Atmosphere) — Real Linux System Backends."""
import ast
import json
import math
import operator
import os
import re
import shlex
import shutil
import signal
import subprocess
import time
from pathlib import Path
from typing import Dict, List, Optional, Tuple

try:
    import psutil
except ImportError:
    psutil = None

from atmos_common import USER_CONFIG_DIR, resolve_sound

STASH_FILE = USER_CONFIG_DIR / "stash.json"
NOTES_FILE = USER_CONFIG_DIR / "atmosphere_notes.txt"
RAIN_PID_FILE = USER_CONFIG_DIR / "rain.pid"
STATE_FILE = USER_CONFIG_DIR / "atmosphere_state.json"


def _run(cmd: List[str], timeout: float = 2.0) -> Tuple[int, str]:
    if not cmd or not shutil.which(cmd[0]):
        return 127, ""
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, check=False)
        return r.returncode, (r.stdout or "").strip()
    except Exception:
        return 1, ""


def find_qdbus() -> Optional[str]:
    """Fedora Kinoite ships qdbus-qt6, NOT qdbus6."""
    for name in ("qdbus6", "qdbus-qt6", "qdbus"):
        p = shutil.which(name)
        if p:
            return p
    return None


def _parse_busctl_val(out: str) -> str:
    parts = out.strip().split(None, 1)
    if len(parts) == 2 and parts[0] in ("i", "u", "x", "t", "n", "q", "d", "b", "s"):
        return parts[1].strip().strip('"')
    return out.strip()


def dbus_call(service: str, obj_path: str, interface: str, member: str,
              *typed_args: Tuple[str, str]) -> Tuple[int, str]:
    qdb = find_qdbus()
    if qdb:
        raw_args = [val for _, val in typed_args]
        return _run([qdb, service, obj_path, f"{interface}.{member}", *raw_args])
    bctl = shutil.which("busctl")
    if bctl:
        cmd = [bctl, "--user", "call", service, obj_path, interface, member]
        if typed_args:
            cmd.append("".join(t for t, _ in typed_args))
            cmd.extend(val for _, val in typed_args)
        rc, out = _run(cmd)
        return rc, (_parse_busctl_val(out) if rc == 0 else out)
    return 1, ""


# ---------- PipeWire Audio (Master Sink + Microphone Source) ----------
def get_volume(node: str = "@DEFAULT_AUDIO_SINK@") -> Tuple[int, bool]:
    rc, out = _run(["wpctl", "get-volume", node])
    if rc == 0 and "Volume:" in out:
        m = re.search(r"Volume:\s*([0-9.]+)", out)
        if m:
            return max(0, min(100, int(round(float(m.group(1)) * 100)))), ("[MUTED]" in out)
    rc, out = _run(["pactl", "get-sink-volume" if "SINK" in node else "get-source-volume", node])
    if rc == 0:
        m = re.search(r"(\d+)%", out)
        if m:
            return max(0, min(100, int(m.group(1)))), False
    return 65, False


def set_volume(pct: int, node: str = "@DEFAULT_AUDIO_SINK@") -> None:
    pct = max(0, min(100, int(pct)))
    if shutil.which("wpctl"):
        _run(["wpctl", "set-mute", node, "0"])
        _run(["wpctl", "set-volume", node, f"{pct / 100.0:.2f}"])
    elif shutil.which("pactl"):
        cmd = "set-sink-volume" if "SINK" in node else "set-source-volume"
        _run(["pactl", cmd, node, f"{pct}%"])


def get_mic_volume() -> Tuple[int, bool]:
    return get_volume("@DEFAULT_AUDIO_SOURCE@")


def set_mic_volume(pct: int) -> None:
    set_volume(pct, "@DEFAULT_AUDIO_SOURCE@")


# ---------- Live Ambient Forest Rain (real looping 48kHz WAV via PipeWire) ----------
def is_rain_playing() -> bool:
    try:
        if RAIN_PID_FILE.exists():
            pid = int(RAIN_PID_FILE.read_text().strip())
            os.kill(pid, 0)
            return True
    except Exception:
        pass
    return False


def stop_rain() -> None:
    try:
        if RAIN_PID_FILE.exists():
            pid = int(RAIN_PID_FILE.read_text().strip())
            os.killpg(pid, signal.SIGTERM)
    except Exception:
        try:
            os.kill(int(RAIN_PID_FILE.read_text().strip()), signal.SIGTERM)
        except Exception:
            pass
    try:
        RAIN_PID_FILE.unlink()
    except OSError:
        pass


def start_rain() -> bool:
    if is_rain_playing():
        return True
    wav = resolve_sound("rain_forest_48k.wav")
    player = shutil.which("pw-play") or shutil.which("paplay") or shutil.which("aplay")
    if not wav.exists() or not player:
        return False
    USER_CONFIG_DIR.mkdir(parents=True, exist_ok=True)
    # Minimal loop shell command so audio plays smoothly without draining CPU
    cmd = ["bash", "-c", f'while true; do "{player}" "{wav}" >/dev/null 2>&1 || exit 0; done']
    try:
        p = subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        RAIN_PID_FILE.write_text(str(p.pid), encoding="utf-8")
        return True
    except Exception:
        return False


def toggle_rain() -> bool:
    if is_rain_playing():
        stop_rain()
        return False
    return start_rain()


# ---------- Screen Brightness ----------
def _find_backlight_dir() -> Optional[Path]:
    root = Path("/sys/class/backlight")
    if root.exists():
        for d in sorted(root.iterdir()):
            if (d / "brightness").exists() and (d / "max_brightness").exists():
                return d
    return None


def get_brightness() -> Tuple[int, bool]:
    rc1, cur = dbus_call(
        "org.kde.Solid.PowerManagement",
        "/org/kde/Solid/PowerManagement/Actions/BrightnessControl",
        "org.kde.Solid.PowerManagement.Actions.BrightnessControl",
        "brightness",
    )
    rc2, mx = dbus_call(
        "org.kde.Solid.PowerManagement",
        "/org/kde/Solid/PowerManagement/Actions/BrightnessControl",
        "org.kde.Solid.PowerManagement.Actions.BrightnessControl",
        "brightnessMax",
    )
    if rc1 == 0 and rc2 == 0 and cur.isdigit() and mx.isdigit() and int(mx) > 0:
        return max(5, min(100, int(round(int(cur) * 100 / int(mx))))), True
    if shutil.which("brightnessctl"):
        rc1, cur = _run(["brightnessctl", "get"])
        rc2, mx = _run(["brightnessctl", "max"])
        if rc1 == 0 and rc2 == 0 and cur.isdigit() and mx.isdigit() and int(mx) > 0:
            return max(5, min(100, int(round(int(cur) * 100 / int(mx))))), True
    bl = _find_backlight_dir()
    if bl:
        try:
            cur = int((bl / "brightness").read_text().strip())
            mx = int((bl / "max_brightness").read_text().strip())
            if mx > 0:
                return max(5, min(100, int(round(cur * 100 / mx)))), True
        except Exception:
            pass
    return 78, False


def set_brightness(pct: int) -> bool:
    pct = max(5, min(100, int(pct)))
    rc2, mx = dbus_call(
        "org.kde.Solid.PowerManagement",
        "/org/kde/Solid/PowerManagement/Actions/BrightnessControl",
        "org.kde.Solid.PowerManagement.Actions.BrightnessControl",
        "brightnessMax",
    )
    if rc2 == 0 and mx.isdigit() and int(mx) > 0:
        target = max(1, int(round(int(mx) * pct / 100.0)))
        rc, _ = dbus_call(
            "org.kde.Solid.PowerManagement",
            "/org/kde/Solid/PowerManagement/Actions/BrightnessControl",
            "org.kde.Solid.PowerManagement.Actions.BrightnessControl",
            "setBrightness",
            ("i", str(target)),
        )
        if rc == 0:
            return True
    if shutil.which("brightnessctl"):
        rc, _ = _run(["brightnessctl", "set", f"{pct}%"])
        return rc == 0
    return False


# ---------- Night Color Warmth (3400K–6500K) ----------
def get_warmth() -> int:
    rc, out = _run(["kreadconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "NightTemperature"])
    if rc == 0 and out.isdigit():
        return max(3400, min(6500, int(out)))
    return 4600


def set_warmth(kelvin: int) -> None:
    kelvin = max(3400, min(6500, int(kelvin)))
    active = "true" if kelvin < 6400 else "false"
    if shutil.which("kwriteconfig6"):
        _run(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "Active", active])
        _run(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "Mode", "Constant"])
        _run(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "NightTemperature", str(kelvin)])
    dbus_call("org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure")


# ---------- Real Media Control via playerctl ----------
def get_media_state() -> Dict[str, str]:
    if not shutil.which("playerctl"):
        return {"status": "Stopped", "title": "No media player", "artist": "Play audio or toggle forest rain"}
    rc, st = _run(["playerctl", "status"], timeout=1.0)
    if rc != 0 or not st:
        return {"status": "Stopped", "title": "Silence", "artist": "Ready for music or rain ambience"}
    _, title = _run(["playerctl", "metadata", "title"], timeout=1.0)
    _, artist = _run(["playerctl", "metadata", "artist"], timeout=1.0)
    return {
        "status": st.strip(),
        "title": (title or "Playing media")[:38],
        "artist": (artist or "Active PipeWire stream")[:40],
    }


def media_action(act: str) -> None:
    if act in ("play-pause", "next", "previous") and shutil.which("playerctl"):
        _run(["playerctl", act], timeout=1.0)


# ---------- Live System Telemetry (psutil) ----------
_LAST_NET = None


def get_telemetry() -> Dict[str, object]:
    global _LAST_NET
    if psutil is None:
        return {
            "cpu": 0.0, "ram_pct": 0.0, "ram_used": 0.0, "ram_total": 0.0,
            "temp_c": None, "bat_pct": None, "bat_plug": False,
            "down_kb": 0.0, "up_kb": 0.0, "disk_pct": 0.0, "home_pct": 0.0,
        }
    cpu = float(psutil.cpu_percent(interval=None))
    vm = psutil.virtual_memory()
    temp_c = None
    try:
        temps = psutil.sensors_temperatures()
        for k in ("coretemp", "k10temp", "zenpower", "acpitz"):
            if k in temps and temps[k]:
                temp_c = round(float(temps[k][0].current), 1)
                break
    except Exception:
        pass
    bat_pct, bat_plug = None, False
    try:
        bat = psutil.sensors_battery()
        if bat is not None:
            bat_pct, bat_plug = int(round(bat.percent)), bool(bat.power_plugged)
    except Exception:
        pass
    down_kb, up_kb = 0.0, 0.0
    now = time.monotonic()
    io = psutil.net_io_counters()
    if _LAST_NET is not None:
        dt = max(0.1, now - _LAST_NET[0])
        down_kb = max(0.0, (io.bytes_recv - _LAST_NET[1]) / 1024.0 / dt)
        up_kb = max(0.0, (io.bytes_sent - _LAST_NET[2]) / 1024.0 / dt)
    _LAST_NET = (now, io.bytes_recv, io.bytes_sent)
    disk_pct = 0.0
    home_pct = 0.0
    try:
        disk_pct = float(psutil.disk_usage("/").percent)
    except Exception:
        pass
    try:
        home_pct = float(psutil.disk_usage(str(Path.home())).percent)
    except Exception:
        home_pct = disk_pct
    return {
        "cpu": round(cpu, 1),
        "ram_pct": round(float(vm.percent), 1),
        "ram_used": round(vm.used / (1024 ** 3), 1),
        "ram_total": round(vm.total / (1024 ** 3), 1),
        "temp_c": temp_c,
        "bat_pct": bat_pct,
        "bat_plug": bat_plug,
        "down_kb": round(down_kb, 1),
        "up_kb": round(up_kb, 1),
        "disk_pct": round(disk_pct, 1),
        "home_pct": round(home_pct, 1),
    }


# ---------- Persistent Notes & Drop Shelf ----------
def load_notes() -> str:
    try:
        if NOTES_FILE.exists():
            return NOTES_FILE.read_text(encoding="utf-8")[:6000]
    except OSError:
        pass
    return "Atmosphere notes — auto-saved to ~/.config/vyom/atmosphere_notes.txt"


def save_notes(text: str) -> None:
    try:
        USER_CONFIG_DIR.mkdir(parents=True, exist_ok=True)
        NOTES_FILE.write_text(text[:6000], encoding="utf-8")
    except OSError:
        pass


def load_stash(path: Path = STASH_FILE) -> Dict[str, List[dict]]:
    try:
        if path.exists():
            d = json.loads(path.read_text(encoding="utf-8"))
            if isinstance(d, dict):
                return {"drops": list(d.get("drops", []))[:12]}
    except Exception:
        pass
    return {"drops": []}


def add_drop_file(file_path: str, path: Path = STASH_FILE) -> Dict[str, List[dict]]:
    fp = os.path.abspath(file_path)
    if not os.path.exists(fp):
        return load_stash(path)
    d = load_stash(path)
    drops = [x for x in d["drops"] if x.get("path") != fp]
    drops.insert(0, {"path": fp, "name": os.path.basename(fp), "ts": int(time.time())})
    d["drops"] = drops[:12]
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(d, indent=2), encoding="utf-8")
    return d


# ---------- Safe Math Parser & bwrap Sandbox Builder ----------
_BIN_OPS = {
    ast.Add: operator.add, ast.Sub: operator.sub,
    ast.Mult: operator.mul, ast.Div: operator.truediv,
    ast.Pow: operator.pow, ast.Mod: operator.mod,
}
_SAFE_FN = {"sqrt": math.sqrt, "abs": abs, "round": round, "pi": math.pi}


def _eval_node(node):
    if isinstance(node, ast.Expression):
        return _eval_node(node.body)
    if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
        return float(node.value)
    if isinstance(node, ast.Name) and node.id == "pi":
        return float(math.pi)
    if isinstance(node, ast.BinOp) and type(node.op) in _BIN_OPS:
        l, r = _eval_node(node.left), _eval_node(node.right)
        if isinstance(node.op, ast.Pow) and abs(r) > 200:
            raise ValueError("exp too large")
        return _BIN_OPS[type(node.op)](l, r)
    if isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.USub):
        return -_eval_node(node.operand)
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and callable(_SAFE_FN.get(node.func.id)):
        return float(_SAFE_FN[node.func.id](*[_eval_node(a) for a in node.args]))
    raise ValueError("unsupported")


def eval_safe_math(expr: str) -> Optional[str]:
    s = expr.strip()
    if s.startswith("="):
        s = s[1:].strip()
    if not s or len(s) > 100:
        return None
    try:
        v = _eval_node(ast.parse(s.replace("^", "**"), mode="eval"))
        if math.isnan(v) or math.isinf(v):
            return None
        return str(int(round(v))) if abs(v - round(v)) < 1e-9 else f"{v:.6g}"
    except Exception:
        return None


def build_bwrap_argv(command_argv: List[str], isolate_network: bool = True,
                     gpu_passthrough: bool = False, drop_file: str = "") -> List[str]:
    argv = [
        "bwrap",
        "--ro-bind", "/usr", "/usr",
        "--symlink", "usr/lib", "/lib",
        "--symlink", "usr/lib64", "/lib64",
        "--symlink", "usr/bin", "/bin",
        "--symlink", "usr/sbin", "/sbin",
        "--ro-bind", "/etc", "/etc",
        "--dev", "/dev",
        "--proc", "/proc",
        "--tmpfs", "/tmp",
        "--tmpfs", "/var",
        "--tmpfs", "/home/sandbox",
        "--setenv", "HOME", "/home/sandbox",
        "--setenv", "PS1", "[KAVACH-SANDBOX \\W]$ ",
        "--chdir", "/home/sandbox",
        "--unshare-pid",
        "--unshare-ipc",
        "--die-with-parent",
    ]
    if isolate_network:
        argv.append("--unshare-net")
    if gpu_passthrough and os.path.exists("/dev/dri"):
        argv.extend(["--dev-bind", "/dev/dri", "/dev/dri"])
    if drop_file and os.path.exists(drop_file):
        argv.extend(["--ro-bind", os.path.abspath(drop_file), f"/home/sandbox/{os.path.basename(drop_file)}"])
    argv.append("--")
    argv.extend(command_argv or ["/bin/bash"])
    return argv


# ---------- Installed .desktop App Scanner ----------
def scan_installed_apps(extra_dirs: Optional[List[Path]] = None) -> List[Dict[str, str]]:
    dirs = extra_dirs or [
        Path.home() / ".local/share/applications",
        Path("/usr/share/applications"),
        Path("/var/lib/flatpak/exports/share/applications"),
    ]
    seen, apps = set(), []
    for d in dirs:
        if not d.exists():
            continue
        for df in sorted(d.glob("*.desktop")):
            aid = df.stem
            if aid in seen or aid.startswith("vyom-atmos-clock"):
                continue
            try:
                txt = df.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            if re.search(r"^NoDisplay\s*=\s*true", txt, re.M | re.I) or re.search(r"^Hidden\s*=\s*true", txt, re.M | re.I):
                continue
            mn = re.search(r"^Name=(.+)$", txt, re.M)
            me = re.search(r"^Exec=(.+)$", txt, re.M)
            mi = re.search(r"^Icon=(.+)$", txt, re.M)
            if not (mn and me):
                continue
            seen.add(aid)
            apps.append({
                "id": aid,
                "name": mn.group(1).strip(),
                "exec": me.group(1).strip(),
                "icon": mi.group(1).strip() if mi else "",
            })
    apps.sort(key=lambda a: (0 if a["id"].startswith("vyom-") else 1, a["name"].lower()))
    return apps


def launch_app(entry: Dict[str, str]) -> bool:
    aid = entry.get("id", "")
    if aid and shutil.which("gtk-launch"):
        try:
            subprocess.Popen(["gtk-launch", aid], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
            return True
        except Exception:
            pass
    raw = entry.get("exec", "")
    if raw:
        cleaned = re.sub(r"%[fFuUdDnNickvm]", "", raw).strip()
        try:
            argv = shlex.split(cleaned)
            if argv:
                subprocess.Popen(argv, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
                return True
        except Exception:
            pass
    return False
