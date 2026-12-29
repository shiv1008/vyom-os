#!/usr/bin/env bash
set -euo pipefail

echo "================================================================"
echo "  Vyom OS v2.1.0 All-in-One Installer (Obsidian Glass & Amber)"
echo "================================================================"

mkdir -p /usr/lib/vyom /usr/share/vyom/assets /usr/share/applications
mkdir -p /usr/share/plymouth/themes/vyom /usr/share/sddm/themes/vyom-obsidian
mkdir -p /etc/plymouth /etc/sddm.conf.d /etc/xdg

# ------------------------------------------------------------------
# 1. Stamp Vyom OS v2.1.0 Release & Distro Branding
# ------------------------------------------------------------------
cat <<'EOF_RELEASE' > /etc/vyom-release
VYOM_NAME="Vyom OS"
VYOM_VERSION="2.1.0"
VYOM_CODENAME="Obsidian Glass"
VYOM_UI_REVISION="2026.12.29"
EOF_RELEASE

cat <<'EOF_ABOUT' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/vyom/assets/vyom-logo.png
Website=https://github.com/shiv1008/vyom-os
Variant=Obsidian Glass (v2.1.0)
EOF_ABOUT

cat <<'EOF_PLYMOUTH_CONF' > /etc/plymouth/plymouthd.conf
[Daemon]
Theme=vyom
ShowDelay=0
EOF_PLYMOUTH_CONF

cat <<'EOF_PLYMOUTH' > /usr/share/plymouth/themes/vyom/vyom.plymouth
[Plymouth Theme]
Name=Vyom OS
Description=Vyom OS Obsidian Glass Pure-Black Boot Splash
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/vyom
ScriptFile=/usr/share/plymouth/themes/vyom/vyom.script
EOF_PLYMOUTH

cat <<'EOF_PLYMOUTH_SCRIPT' > /usr/share/plymouth/themes/vyom/vyom.script
Window.SetBackgroundTopColor(0.0, 0.0, 0.0);
Window.SetBackgroundBottomColor(0.0, 0.0, 0.0);

logo.image = Image("logo.png");
logo.sprite = Sprite(logo.image);
logo.sprite.SetX(Window.GetWidth() / 2 - logo.image.GetWidth() / 2);
logo.sprite.SetY(Window.GetHeight() / 2 - logo.image.GetHeight() / 2);
logo.sprite.SetZ(10);

pulse = 0;
fun refresh_callback() {
    pulse += 0.05;
    opacity = 0.88 + 0.12 * Math.Sin(pulse);
    logo.sprite.SetOpacity(opacity);
}
Plymouth.SetRefreshFunction(refresh_callback);

message_sprite = Sprite();
message_sprite.SetPosition(10, 10, 10000);
fun message_callback(text) {
    my_image = Image.Text(text, 0.85, 0.72, 0.45);
    message_sprite.SetImage(my_image);
    message_sprite.SetX(Window.GetWidth() / 2 - my_image.GetWidth() / 2);
    message_sprite.SetY(Window.GetHeight() * 0.86);
}
Plymouth.SetMessageFunction(message_callback);
EOF_PLYMOUTH_SCRIPT

# ------------------------------------------------------------------
# 2. Process 32533.png Logo (Remove Watermark + Transparent Cutout)
# ------------------------------------------------------------------
cat <<'EOF_LOGO_PY' > /usr/lib/vyom/process_logo.py
#!/usr/bin/env python3
"""Process uploaded 32533.png (or fallback) into watermark-free transparent Vyom OS assets
and generate crisp Obsidian Glass & Amber dock icons for App Canopy, System Core, and Data Nexus."""
import os
import math
from collections import deque
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ASSETS_DIR = "/usr/share/vyom/assets"
os.makedirs(ASSETS_DIR, exist_ok=True)

CANDIDATES = [
    os.path.join(ASSETS_DIR, "32533.png"),
    os.path.join(ASSETS_DIR, "32533_2.png"),
    os.path.join(ASSETS_DIR, "vyom-emblem.png"),
    os.path.join(ASSETS_DIR, "vyom-logo.png"),
]

src_path = next((p for p in CANDIDATES if os.path.isfile(p)), None)


def process_emblem(path):
    im = Image.open(path).convert("RGB")
    arr = np.array(im, dtype=np.float32)
    h, w, _ = arr.shape

    # Remove bottom-right sparkle watermark cleanly (bottom-right 14% square)
    wm_y = int(h * 0.86)
    wm_x = int(w * 0.86)
    arr[wm_y:, wm_x:] = 0.0

    # Find emblem bounding box
    maxc = arr.max(axis=2)
    ys, xs = np.where(maxc > 18)
    if len(ys) < 100:
        x0, y0, x1, y1 = 0, 0, w - 1, h - 1
    else:
        x0, x1 = int(xs.min()), int(xs.max())
        y0, y1 = int(ys.min()), int(ys.max())

    cx = (x0 + x1) // 2
    cy = (y0 + y1) // 2
    half = max(x1 - x0, y1 - y0) // 2 + max(16, int(w * 0.02))

    # Pad into square canvas safely
    pad_size = half * 2
    square = np.zeros((pad_size, pad_size, 3), dtype=np.float32)
    sy0 = max(0, cy - half)
    sx0 = max(0, cx - half)
    sy1 = min(h, cy + half)
    sx1 = min(w, cx + half)
    dy0 = sy0 - (cy - half)
    dx0 = sx0 - (cx - half)
    square[dy0:dy0 + (sy1 - sy0), dx0:dx0 + (sx1 - sx0)] = arr[sy0:sy1, sx0:sx1]

    # Downscale to 768x768 first for fast exact flood-fill background cutout
    work_im = Image.fromarray(np.clip(square, 0, 255).astype(np.uint8), mode="RGB")
    work_im = work_im.resize((768, 768), Image.Resampling.LANCZOS)
    warr = np.array(work_im, dtype=np.float32)
    wmax = warr.max(axis=2)

    # Exterior flood-fill on dark background pixels (wmax < 20)
    dark = wmax < 20
    H, W = dark.shape
    bg = np.zeros((H, W), dtype=bool)
    q = deque()
    for bx in range(W):
        if dark[0, bx]:
            bg[0, bx] = True
            q.append((0, bx))
        if dark[H - 1, bx]:
            bg[H - 1, bx] = True
            q.append((H - 1, bx))
    for by in range(H):
        if dark[by, 0] and not bg[by, 0]:
            bg[by, 0] = True
            q.append((by, 0))
        if dark[by, W - 1] and not bg[by, W - 1]:
            bg[by, W - 1] = True
            q.append((by, W - 1))

    while q:
        r, c = q.popleft()
        for dr, dc in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            nr, nc = r + dr, c + dc
            if 0 <= nr < H and 0 <= nc < W and dark[nr, nc] and not bg[nr, nc]:
                bg[nr, nc] = True
                q.append((nr, nc))

    # Soft feathered alpha preserving warm amber outer glow
    alpha = np.where(bg, np.clip((wmax - 5.0) / 28.0, 0.0, 0.55), 1.0)
    # Force pure corners to 0
    alpha_im = Image.fromarray(np.clip(alpha * 255.0, 0, 255).astype(np.uint8), mode="L")
    alpha_im = alpha_im.filter(ImageFilter.GaussianBlur(radius=1.2))
    alpha_arr = np.array(alpha_im, dtype=np.float32) / 255.0
    # Keep solid interior strictly opaque & far dark exterior strictly transparent
    alpha_arr = np.where(~bg & (wmax >= 26), 1.0, alpha_arr)
    alpha_arr = np.where(bg & (wmax < 9), 0.0, alpha_arr)

    rgb_out = warr.copy()
    semi = (alpha_arr > 0.02) & (alpha_arr < 0.98)
    boost = np.where(semi, np.minimum(1.0 / np.maximum(alpha_arr, 0.30), 2.0), 1.0)
    for ch in range(3):
        rgb_out[:, :, ch] = np.clip(rgb_out[:, :, ch] * boost, 0, 255)
    rgb_out[alpha_arr <= 0.01] = 0.0

    rgba = np.dstack([rgb_out, np.clip(alpha_arr * 255.0, 0, 255)]).astype(np.uint8)
    full_rgba = Image.fromarray(rgba, mode="RGBA")
    # Tighter crop for dock start button
    m = 22
    start_rgba = full_rgba.crop((m, m, W - m, H - m))
    return full_rgba, start_rgba


def save_emblem_targets(full_rgba, start_rgba):
    targets = [
        ("/usr/share/vyom/assets/vyom-logo.png", full_rgba, 512),
        ("/usr/share/vyom/assets/vyom-emblem.png", full_rgba, 512),
        ("/usr/share/vyom/assets/vyom-logo-start.png", start_rgba, 256),
        ("/usr/share/vyom/assets/vyom-logo-boot.png", full_rgba, 360),
        ("/usr/share/plymouth/themes/vyom/logo.png", full_rgba, 360),
        ("/usr/share/plymouth/themes/vyom/vyom-logo.png", full_rgba, 360),
        ("/usr/share/sddm/themes/vyom-obsidian/logo.png", full_rgba, 512),
        ("/usr/share/sddm/themes/vyom-obsidian/vyom-logo.png", full_rgba, 512),
        ("/usr/share/pixmaps/vyom-logo.png", full_rgba, 512),
        ("/usr/share/icons/hicolor/256x256/apps/vyom-logo.png", start_rgba, 256),
        ("/usr/share/icons/hicolor/512x512/apps/vyom-logo.png", full_rgba, 512),
    ]
    for out_path, img, sz in targets:
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        img.resize((sz, sz), Image.Resampling.LANCZOS).save(out_path, format="PNG", optimize=True)


def generate_custom_dock_icons():
    # 1. 9-Dot Amber Grid icon for Vyom App Canopy
    im = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((18, 18, 238, 238), radius=54, fill=(24, 30, 44, 245), outline=(245, 158, 11, 240), width=8)
    for gx in (-52, 0, 52):
        for gy in (-52, 0, 52):
            cx, cy = 128 + gx, 128 + gy
            d.ellipse((cx - 16, cy - 16, cx + 16, cy + 16), fill=(251, 191, 36, 255))
    im.save("/usr/share/vyom/assets/vyom-app-canopy.png", format="PNG", optimize=True)

    # 2. System Core Gear icon
    im2 = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d2 = ImageDraw.Draw(im2)
    d2.rounded_rectangle((18, 18, 238, 238), radius=54, fill=(24, 30, 44, 245), outline=(148, 163, 184, 180), width=6)
    for ang in range(0, 360, 45):
        rad = math.radians(ang)
        tx, ty = 128 + int(64 * math.cos(rad)), 128 + int(64 * math.sin(rad))
        d2.ellipse((tx - 16, ty - 16, tx + 16, ty + 16), fill=(203, 213, 225, 255))
    d2.ellipse((70, 70, 186, 186), fill=(203, 213, 225, 255))
    d2.ellipse((96, 96, 160, 160), fill=(24, 30, 44, 255), outline=(245, 158, 11, 255), width=8)
    im2.save("/usr/share/vyom/assets/vyom-system-core.png", format="PNG", optimize=True)

    # 3. Data Nexus Folder icon
    im3 = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d3 = ImageDraw.Draw(im3)
    d3.rounded_rectangle((18, 18, 238, 238), radius=54, fill=(24, 30, 44, 245), outline=(148, 163, 184, 180), width=6)
    d3.rounded_rectangle((54, 72, 128, 112), radius=14, fill=(217, 119, 6, 255))
    d3.rounded_rectangle((54, 92, 202, 190), radius=18, fill=(245, 158, 11, 255), outline=(254, 240, 138, 220), width=4)
    d3.line((78, 140, 178, 140), fill=(24, 30, 44, 200), width=6)
    im3.save("/usr/share/vyom/assets/vyom-data-nexus.png", format="PNG", optimize=True)


if src_path:
    full_img, start_img = process_emblem(src_path)
    save_emblem_targets(full_img, start_img)
    print(f"[Vyom Logo] Processed {src_path} successfully.")
else:
    print("[Vyom Logo] Warning: 32533.png not found; keeping existing emblem if present.")

generate_custom_dock_icons()
print("[Vyom Icons] Generated custom dock icons.")

EOF_LOGO_PY
python3 /usr/lib/vyom/process_logo.py || true

# ------------------------------------------------------------------
# 3. Install Shared Vyom Python Library & 4 Qt6 Desktop Applications
# ------------------------------------------------------------------
cat <<'EOF_COMMON_PY' > /usr/lib/vyom/vyom_common.py
#!/usr/bin/env python3
"""Shared theme, telemetry, app discovery, and single-instance toggle helpers for Vyom OS v2.1.0."""
import configparser
import getpass
import json
import os
import shlex
import signal
import subprocess
import urllib.parse
import xml.etree.ElementTree as ET
from pathlib import Path

try:
    import psutil
except Exception:
    psutil = None

VYOM_VERSION = "2.1.0"
LOGO_PATH = "/usr/share/vyom/assets/vyom-logo.png"
START_LOGO_PATH = "/usr/share/vyom/assets/vyom-logo-start.png"
WALLPAPER_PATH = "/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"
STATE_DIR = Path.home() / ".config" / "vyom"
STATE_DIR.mkdir(parents=True, exist_ok=True)
SETTINGS_FILE = STATE_DIR / "ui_settings.json"
TAGS_FILE = STATE_DIR / "data_nexus_tags.json"
MARG_FILE = Path.home() / ".config" / "vyom-marg-mode"

DEFAULT_UI_SETTINGS = {
    "marg_mode": "kailash",
    "icon_theme": "Papirus-Dark",
    "accent": "#F59E0B",
    "glass_opacity": 82,
    "corner_radius": 14,
    "font_size": 10,
}

OBSIDIAN_QSS = """
QWidget {
    color: #F8FAFC;
    font-family: "Inter", "Noto Sans", "Segoe UI", sans-serif;
    font-size: 13px;
}
QScrollArea {
    background: transparent;
    border: none;
}
QScrollBar:vertical {
    background: rgba(15, 23, 42, 0.35);
    width: 8px;
    border-radius: 4px;
    margin: 2px;
}
QScrollBar::handle:vertical {
    background: rgba(245, 158, 11, 0.45);
    min-height: 28px;
    border-radius: 4px;
}
QScrollBar::handle:vertical:hover {
    background: rgba(245, 158, 11, 0.85);
}
QScrollBar::add-line:vertical, QScrollBar::sub-line:vertical {
    height: 0px;
}
QScrollBar:horizontal {
    background: rgba(15, 23, 42, 0.35);
    height: 8px;
    border-radius: 4px;
}
QScrollBar::handle:horizontal {
    background: rgba(245, 158, 11, 0.45);
    min-width: 28px;
    border-radius: 4px;
}
QScrollBar::add-line:horizontal, QScrollBar::sub-line:horizontal {
    width: 0px;
}
QLineEdit {
    background: rgba(18, 24, 36, 0.88);
    border: 1.5px solid rgba(245, 158, 11, 0.45);
    border-radius: 18px;
    padding: 8px 16px;
    color: #F8FAFC;
    selection-background-color: #F59E0B;
    selection-color: #0B0E14;
}
QLineEdit:focus {
    border: 1.5px solid #FBBF24;
    background: rgba(22, 30, 46, 0.96);
}
QPushButton {
    background: rgba(24, 32, 48, 0.82);
    border: 1px solid rgba(148, 163, 184, 0.25);
    border-radius: 12px;
    padding: 7px 14px;
    color: #E2E8F0;
}
QPushButton:hover {
    background: rgba(42, 36, 24, 0.88);
    border: 1px solid rgba(245, 158, 11, 0.75);
    color: #FFFFFF;
}
QPushButton:pressed {
    background: rgba(245, 158, 11, 0.32);
}
QPushButton[accent="true"] {
    background: qlineargradient(x1:0, y1:0, x2:1, y2:0, stop:0 #F59E0B, stop:1 #D97706);
    border: 1px solid #FCD34D;
    color: #0B0E14;
    font-weight: 700;
}
QPushButton[accent="true"]:hover {
    background: #FBBF24;
}
QPushButton[pill="true"] {
    border-radius: 16px;
    padding: 6px 16px;
    font-weight: 600;
    background: rgba(24, 31, 46, 0.78);
    border: 1px solid rgba(148, 163, 184, 0.25);
}
QPushButton[pill="true"][active="true"] {
    background: rgba(245, 158, 11, 0.22);
    border: 1.5px solid #F59E0B;
    color: #FCD34D;
}
QSlider::groove:horizontal {
    height: 6px;
    background: rgba(51, 65, 85, 0.8);
    border-radius: 3px;
}
QSlider::sub-page:horizontal {
    background: #F59E0B;
    border-radius: 3px;
}
QSlider::handle:horizontal {
    background: #FBBF24;
    border: 2px solid #0B0E14;
    width: 16px;
    height: 16px;
    margin: -6px 0;
    border-radius: 9px;
}
QComboBox {
    background: rgba(22, 30, 44, 0.9);
    border: 1px solid rgba(148, 163, 184, 0.3);
    border-radius: 10px;
    padding: 6px 12px;
    color: #F8FAFC;
}
QComboBox QAbstractItemView {
    background: #141A24;
    border: 1px solid #F59E0B;
    selection-background-color: #F59E0B;
    selection-color: #0B0E14;
}
"""


def toggle_single_instance(app_key: str) -> bool:
    """If an instance is already running, terminate it cleanly and return False (toggle close).
    Otherwise write our PID and return True (continue opening)."""
    pid_file = Path(f"/tmp/vyom-{app_key}-{os.getuid()}.pid")
    if pid_file.exists():
        try:
            old_pid = int(pid_file.read_text().strip())
            if old_pid != os.getpid():
                os.kill(old_pid, signal.SIGTERM)
                pid_file.unlink(missing_ok=True)
                return False
        except Exception:
            pid_file.unlink(missing_ok=True)
    pid_file.write_text(str(os.getpid()))
    return True


def cleanup_instance(app_key: str):
    pid_file = Path(f"/tmp/vyom-{app_key}-{os.getuid()}.pid")
    try:
        if pid_file.exists() and int(pid_file.read_text().strip()) == os.getpid():
            pid_file.unlink(missing_ok=True)
    except Exception:
        pass


def load_ui_settings() -> dict:
    data = dict(DEFAULT_UI_SETTINGS)
    try:
        if SETTINGS_FILE.exists():
            data.update(json.loads(SETTINGS_FILE.read_text()))
    except Exception:
        pass
    try:
        if MARG_FILE.exists():
            m = MARG_FILE.read_text().strip().lower()
            if m in ("kailash", "tapas", "dhyan"):
                data["marg_mode"] = m
    except Exception:
        pass
    return data


def save_ui_settings(data: dict):
    try:
        SETTINGS_FILE.write_text(json.dumps(data, indent=2))
        if "marg_mode" in data:
            MARG_FILE.write_text(data["marg_mode"])
    except Exception:
        pass


def get_username() -> str:
    try:
        return getpass.getuser().capitalize()
    except Exception:
        return "Shiv"


def get_telemetry() -> dict:
    cpu = 12
    ram = 30
    temp = 42
    disk_used_gb = 0.0
    disk_total_gb = 1.0
    disk_pct = 0
    cpu_model = "Vyom Workstation CPU"
    ram_total_gb = 8.0

    if psutil:
        try:
            cpu = int(round(psutil.cpu_percent(interval=None)))
            vm = psutil.virtual_memory()
            ram = int(round(vm.percent))
            ram_total_gb = round(vm.total / (1024 ** 3), 1)
            du = psutil.disk_usage("/")
            disk_used_gb = round(du.used / (1024 ** 3), 1)
            disk_total_gb = round(du.total / (1024 ** 3), 1)
            disk_pct = int(round(du.percent))
            temps = psutil.sensors_temperatures() or {}
            for _, entries in temps.items():
                if entries:
                    temp = int(round(entries[0].current))
                    break
        except Exception:
            pass
    try:
        with open("/proc/cpuinfo", "r", encoding="utf-8", errors="ignore") as f:
            for line in f:
                if line.lower().startswith("model name"):
                    cpu_model = line.split(":", 1)[1].strip()
                    break
    except Exception:
        pass

    return {
        "cpu": cpu,
        "ram": ram,
        "temp": temp,
        "disk_used_gb": disk_used_gb,
        "disk_total_gb": disk_total_gb,
        "disk_pct": disk_pct,
        "cpu_model": cpu_model,
        "ram_total_gb": ram_total_gb,
        "marg_mode": load_ui_settings().get("marg_mode", "kailash").upper(),
    }


def _map_vyom_category(cats: str, name: str) -> str:
    cl = (cats + " " + name).lower()
    if any(k in cl for k in ("development", "graphics", "office", "ide", "code", "blender", "gimp", "krita", "writer", "audio", "video", "multimedia")):
        if any(k in cl for k in ("audio", "video", "music", "photo", "player", "media")):
            return "Media"
        return "Creation"
    if any(k in cl for k in ("system", "settings", "monitor", "terminal", "konsole", "discover", "update", "vyom", "network")):
        return "System"
    if any(k in cl for k in ("browser", "firefox", "internet", "mail", "dolphin", "files", "nexus")):
        return "Workspace"
    return "Utilities"


def discover_desktop_apps() -> list:
    dirs = [
        Path("/usr/share/applications"),
        Path("/var/lib/flatpak/exports/share/applications"),
        Path.home() / ".local/share/applications",
        Path.home() / ".local/share/flatpak/exports/share/applications",
    ]
    seen = set()
    apps = []
    for d in dirs:
        if not d.is_dir():
            continue
        for desktop_file in sorted(d.glob("*.desktop")):
            if desktop_file.name in seen:
                continue
            cp = configparser.ConfigParser(interpolation=None)
            try:
                cp.read(desktop_file, encoding="utf-8")
                if "Desktop Entry" not in cp:
                    continue
                entry = cp["Desktop Entry"]
                if entry.get("Type", "Application") != "Application":
                    continue
                if entry.get("NoDisplay", "false").lower() == "true":
                    continue
                if entry.get("Hidden", "false").lower() == "true":
                    continue
                name = entry.get("Name", "").strip()
                exec_cmd = entry.get("Exec", "").strip()
                if not name or not exec_cmd:
                    continue
                icon = entry.get("Icon", "application-x-executable").strip()
                comment = entry.get("GenericName") or entry.get("Comment") or "Application"
                cats = entry.get("Categories", "")
                seen.add(desktop_file.name)
                apps.append({
                    "id": desktop_file.name,
                    "name": name,
                    "comment": comment[:42],
                    "exec": exec_cmd,
                    "icon": icon,
                    "category": _map_vyom_category(cats, name),
                })
            except Exception:
                continue
    apps.sort(key=lambda a: a["name"].lower())
    return apps


def launch_exec(exec_cmd: str):
    cleaned = []
    try:
        tokens = shlex.split(exec_cmd)
    except Exception:
        tokens = exec_cmd.split()
    for t in tokens:
        if t.startswith("%") and len(t) == 2:
            continue
        cleaned.append(t)
    if not cleaned:
        return
    try:
        subprocess.Popen(cleaned, start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        pass


def get_recent_files(limit: int = 6) -> list:
    items = []
    xbel = Path.home() / ".local/share/recently-used.xbel"
    if xbel.exists():
        try:
            tree = ET.parse(xbel)
            root = tree.getroot()
            for bm in reversed(root.findall("bookmark")):
                href = bm.attrib.get("href", "")
                if href.startswith("file://"):
                    p = Path(urllib.parse.unquote(href[7:]))
                    if p.exists():
                        items.append(p)
                        if len(items) >= limit:
                            break
        except Exception:
            pass
    if len(items) < limit:
        for folder in (Path.home() / "Documents", Path.home() / "Downloads", Path.home() / "Desktop", Path.home()):
            if folder.is_dir():
                for child in sorted(folder.iterdir(), key=lambda x: x.stat().st_mtime if x.exists() else 0, reverse=True):
                    if child.name.startswith(".") or child in items:
                        continue
                    items.append(child)
                    if len(items) >= limit:
                        break
            if len(items) >= limit:
                break
    return items[:limit]

EOF_COMMON_PY

cat <<'EOF_PORTAL_PY' > /usr/lib/vyom/vyom_nexus_portal.py
#!/usr/bin/env python3
"""Vyom Nexus Portal — Futuristic Obsidian Glass & Amber Start Menu for Vyom OS v2.1.0."""
import math
import os
import subprocess
import sys
from pathlib import Path

from PySide6.QtCore import Qt, QTimer, QPointF, QRectF, QSize
from PySide6.QtGui import QColor, QFont, QIcon, QLinearGradient, QPainter, QPen, QPixmap
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QGridLayout,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QPushButton,
    QSizePolicy,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    LOGO_PATH,
    OBSIDIAN_QSS,
    VYOM_VERSION,
    cleanup_instance,
    discover_desktop_apps,
    get_recent_files,
    get_telemetry,
    get_username,
    launch_exec,
    load_ui_settings,
    save_ui_settings,
    toggle_single_instance,
)


class RingGauge(QWidget):
    def __init__(self, title: str, value: int = 20, size: int = 68, parent=None):
        super().__init__(parent)
        self.title = title
        self.value = value
        self.setFixedSize(size, size + 20)

    def set_value(self, val: int):
        self.value = max(0, min(100, int(val)))
        self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        d = self.width() - 12
        rect = QRectF(6, 4, d, d)
        p.setPen(QPen(QColor(51, 65, 85, 190), 5))
        p.drawArc(rect, 0, 360 * 16)
        pen = QPen(QColor("#F59E0B"), 5)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        span = int(-360 * 16 * (self.value / 100.0))
        p.drawArc(rect, 90 * 16, span)
        p.setPen(QColor("#F8FAFC"))
        p.setFont(QFont("Inter", 10, QFont.Bold))
        p.drawText(rect, Qt.AlignCenter, f"{self.value}%")
        p.setPen(QColor("#94A3B8"))
        p.setFont(QFont("Inter", 8))
        p.drawText(QRectF(0, d + 4, self.width(), 18), Qt.AlignCenter, self.title)


class MargOrbWidget(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.angle = 0.0
        self.setFixedSize(116, 116)
        self.timer = QTimer(self)
        self.timer.timeout.connect(self._tick)
        self.timer.start(60)

    def _tick(self):
        self.angle = (self.angle + 1.8) % 360.0
        self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        cx, cy = self.width() / 2, self.height() / 2
        for r, alpha, w in ((48, 70, 2), (40, 140, 3), (31, 220, 4)):
            p.setPen(QPen(QColor(245, 158, 11, alpha), w))
            p.drawEllipse(QPointF(cx, cy), r, r)
        # Rotating amber arc highlight
        pen = QPen(QColor("#FCD34D"), 4)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        p.drawArc(QRectF(cx - 40, cy - 40, 80, 80), int(self.angle * 16), 95 * 16)
        # Soft center glow
        grad = QLinearGradient(cx - 20, cy - 20, cx + 20, cy + 20)
        grad.setColorAt(0, QColor(245, 158, 11, 80))
        grad.setColorAt(1, QColor(15, 23, 42, 40))
        p.setBrush(grad)
        p.setPen(Qt.NoPen)
        p.drawEllipse(QPointF(cx, cy), 22, 22)


class OrbitalCanvas(QWidget):
    """Paints glowing golden elliptical orbital rings behind the 8 core app tiles."""

    def __init__(self, parent=None):
        super().__init__(parent)
        self.setMinimumSize(420, 250)

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        w, h = self.width(), self.height()
        cx, cy = w / 2, h / 2
        for rx, ry, alpha, width in (
            (w * 0.43, h * 0.36, 75, 2.0),
            (w * 0.38, h * 0.29, 130, 2.2),
            (w * 0.29, h * 0.21, 55, 1.4),
        ):
            p.save()
            p.translate(cx, cy)
            p.rotate(-9)
            p.setPen(QPen(QColor(245, 158, 11, alpha), width))
            p.drawEllipse(QPointF(0, 0), rx, ry)
            p.restore()


class VyomNexusPortal(QWidget):
    MODES = ["WORKSPACE", "CREATION", "SYSTEM CORE", "TRANSIT", "MEDITATE"]

    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Nexus Portal")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(1040, 650)

        self.all_apps = discover_desktop_apps()
        self.active_mode = "WORKSPACE"
        self.mode_buttons = {}

        self._build_ui()
        self._center_above_dock()

        self.tel_timer = QTimer(self)
        self.tel_timer.timeout.connect(self._refresh_telemetry)
        self.tel_timer.start(2000)
        self._refresh_telemetry()

    def _center_above_dock(self):
        screen = QApplication.primaryScreen().availableGeometry()
        x = screen.x() + (screen.width() - self.width()) // 2
        y = screen.y() + screen.height() - self.height() - 82
        self.move(max(screen.x() + 16, x), max(screen.y() + 16, y))

    def keyPressEvent(self, event):
        if event.key() == Qt.Key_Escape:
            self.close()
        super().keyPressEvent(event)

    def _build_ui(self):
        root = QVBoxLayout(self)
        root.setContentsMargins(10, 10, 10, 10)

        shell = QFrame()
        shell.setObjectName("portalShell")
        shell.setStyleSheet("""
            #portalShell {
                background: rgba(15, 20, 30, 0.94);
                border: 1.5px solid rgba(245, 158, 11, 0.55);
                border-radius: 22px;
            }
        """)
        root.addWidget(shell)

        main = QVBoxLayout(shell)
        main.setContentsMargins(22, 18, 22, 16)
        main.setSpacing(14)

        # --- TOP HEADER ---
        header = QHBoxLayout()
        logo_lbl = QLabel()
        if os.path.isfile(LOGO_PATH):
            logo_lbl.setPixmap(QPixmap(LOGO_PATH).scaled(42, 42, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        header.addWidget(logo_lbl)

        title_col = QVBoxLayout()
        title_col.setSpacing(0)
        t1 = QLabel("VYOM NEXUS PORTAL")
        t1.setStyleSheet("font-size: 18px; font-weight: 800; color: #FBBF24; letter-spacing: 1px;")
        t2 = QLabel(f"OS v{VYOM_VERSION}  •  Intent & Gateway")
        t2.setStyleSheet("font-size: 11px; color: #94A3B8;")
        title_col.addWidget(t1)
        title_col.addWidget(t2)
        header.addLayout(title_col)
        header.addStretch()

        self.search = QLineEdit()
        self.search.setPlaceholderText("What do you want to create or find?")
        self.search.setFixedWidth(360)
        self.search.textChanged.connect(self._on_search)
        self.search.returnPressed.connect(self._launch_first_search)
        header.addWidget(self.search)
        main.addLayout(header)

        # Amber hairline separator
        sep = QFrame()
        sep.setFixedHeight(1)
        sep.setStyleSheet("background: qlineargradient(x1:0,y1:0,x2:1,y2:0,stop:0 rgba(245,158,11,0.05),stop:0.5 rgba(245,158,11,0.65),stop:1 rgba(245,158,11,0.05));")
        main.addWidget(sep)

        # --- MODE PILLS ---
        modes_row = QHBoxLayout()
        modes_row.addStretch()
        for m in self.MODES:
            btn = QPushButton(m)
            btn.setProperty("pill", True)
            btn.setProperty("active", m == self.active_mode)
            btn.clicked.connect(lambda _=False, mode=m: self._select_mode(mode))
            self.mode_buttons[m] = btn
            modes_row.addWidget(btn)
        modes_row.addStretch()
        main.addLayout(modes_row)

        # --- BODY (3 COLUMNS) ---
        body = QHBoxLayout()
        body.setSpacing(18)

        # Col 1: Intelligent Spheres
        left = QVBoxLayout()
        left.setSpacing(8)
        l_hdr = QLabel("Intelligent Spheres")
        l_hdr.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 13px;")
        left.addWidget(l_hdr)

        spheres = [
            ("CORE SYSTEM", [
                ("Vyom System Core", "vyom-system-core", "preferences-system"),
                ("Terminal (Konsole)", "konsole", "utilities-terminal"),
                ("System Monitor", "plasma-systemmonitor", "utilities-system-monitor"),
                ("Vyom Update", "vyom-updater", "system-software-update"),
            ]),
            ("EXPLORATION & APPS", [
                ("Vyom Data Nexus", "vyom-data-nexus", "system-file-manager"),
                ("Vyom App Canopy", "vyom-app-canopy", "view-app-grid-symbolic"),
                ("Firefox Browser", "flatpak run org.mozilla.firefox", "firefox"),
                ("Discover Store", "plasma-discover", "plasmadiscover"),
            ]),
        ]
        for group_title, entries in spheres:
            gl = QLabel(group_title)
            gl.setStyleSheet("color: #64748B; font-size: 10px; font-weight: 700; margin-top: 6px;")
            left.addWidget(gl)
            for label, cmd, icon_name in entries:
                b = QPushButton(f"  {label}")
                b.setIcon(QIcon.fromTheme(icon_name))
                b.setIconSize(QSize(18, 18))
                b.setStyleSheet("""
                    QPushButton { text-align: left; padding: 8px 12px; background: rgba(20,26,38,0.65); border: 1px solid rgba(148,163,184,0.14); border-radius: 10px; }
                    QPushButton:hover { background: rgba(245,158,11,0.16); border: 1px solid #F59E0B; }
                """)
                b.clicked.connect(lambda _=False, c=cmd: self._run_and_close(c))
                left.addWidget(b)
        left.addStretch()
        left_wrap = QWidget()
        left_wrap.setLayout(left)
        left_wrap.setFixedWidth(235)
        body.addWidget(left_wrap)

        # Col 2: Spatial Orbit & Active Stream
        center = QVBoxLayout()
        center.setSpacing(10)
        c_hdr = QLabel("Spatial Orbit & Quick Launch")
        c_hdr.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 13px;")
        center.addWidget(c_hdr)

        self.orbit_canvas = OrbitalCanvas()
        self.orbit_grid = QGridLayout(self.orbit_canvas)
        self.orbit_grid.setContentsMargins(16, 18, 16, 18)
        self.orbit_grid.setSpacing(14)
        center.addWidget(self.orbit_canvas, 1)

        # Active Stream (Recent Files)
        as_hdr = QLabel("ACTIVE STREAM")
        as_hdr.setStyleSheet("color: #94A3B8; font-size: 10.5px; font-weight: 700; letter-spacing: 0.8px;")
        center.addWidget(as_hdr)

        stream_row = QHBoxLayout()
        stream_row.setSpacing(10)
        recents = get_recent_files(3)
        for p in recents:
            card = QPushButton(f"{p.name[:20]}\n{p.parent.name}")
            card.setStyleSheet("""
                QPushButton { text-align: left; padding: 9px 12px; background: rgba(22,29,43,0.85); border: 1px solid rgba(148,163,184,0.22); border-radius: 12px; font-size: 11px; }
                QPushButton:hover { border: 1px solid #F59E0B; background: rgba(42,33,18,0.85); }
            """)
            card.clicked.connect(lambda _=False, fp=str(p): self._run_and_close(f"xdg-open '{fp}'"))
            stream_row.addWidget(card)
        if not recents:
            empty = QLabel("Open files or projects to see them in Active Stream")
            empty.setStyleSheet("color: #64748B; font-size: 11px;")
            stream_row.addWidget(empty)
        center.addLayout(stream_row)
        body.addLayout(center, 1)

        # Col 3: System Aura & Stats
        right_card = QFrame()
        right_card.setFixedWidth(215)
        right_card.setStyleSheet("QFrame { background: rgba(20, 26, 39, 0.86); border: 1px solid rgba(245, 158, 11, 0.30); border-radius: 16px; }")
        rl = QVBoxLayout(right_card)
        rl.setContentsMargins(14, 14, 14, 14)
        rl.setSpacing(8)

        rh = QLabel("System Aura & Stats")
        rh.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 12.5px; border: none;")
        rl.addWidget(rh, alignment=Qt.AlignCenter)

        self.marg_lbl = QLabel("MARG MODE:\nKAILASH")
        self.marg_lbl.setAlignment(Qt.AlignCenter)
        self.marg_lbl.setStyleSheet("color: #FCD34D; font-weight: 800; font-size: 12px; border: none;")
        rl.addWidget(self.marg_lbl)

        orb = MargOrbWidget()
        rl.addWidget(orb, alignment=Qt.AlignCenter)

        gauges = QHBoxLayout()
        self.cpu_gauge = RingGauge("CPU Aura", 15)
        self.ram_gauge = RingGauge("RAM Aura", 30)
        gauges.addWidget(self.cpu_gauge)
        gauges.addWidget(self.ram_gauge)
        rl.addLayout(gauges)

        # Quick Marg Mode buttons
        marg_row = QHBoxLayout()
        marg_row.setSpacing(6)
        for mkey, mlbl in (("kailash", "Kailash"), ("tapas", "Tapas"), ("dhyan", "Dhyan")):
            mb = QPushButton(mlbl)
            mb.setStyleSheet("QPushButton { padding: 5px 6px; font-size: 10.5px; border-radius: 8px; }")
            mb.clicked.connect(lambda _=False, mk=mkey: self._switch_marg(mk))
            marg_row.addWidget(mb)
        rl.addLayout(marg_row)
        rl.addStretch()
        body.addWidget(right_card)

        main.addLayout(body, 1)

        # --- BOTTOM FOOTER ---
        footer = QHBoxLayout()
        user_lbl = QLabel(f"●  {get_username()}  •  Administrator")
        user_lbl.setStyleSheet("color: #E2E8F0; font-weight: 600; font-size: 12.5px;")
        footer.addWidget(user_lbl)
        footer.addStretch()

        for text, cmd in (
            ("🔒 Lock", "loginctl lock-session"),
            ("⟳ Restart", "systemctl reboot"),
            ("⏻ Power Off", "systemctl poweroff"),
        ):
            pb = QPushButton(text)
            pb.setStyleSheet("QPushButton { padding: 6px 12px; font-size: 11.5px; border-radius: 10px; }")
            pb.clicked.connect(lambda _=False, c=cmd: self._run_and_close(c))
            footer.addWidget(pb)
        main.addLayout(footer)

        self._populate_orbit()

    def _populate_orbit(self, query: str = ""):
        while self.orbit_grid.count():
            item = self.orbit_grid.takeAt(0)
            if item.widget():
                item.widget().deleteLater()

        default_orbit = [
            ("Firefox", "flatpak run org.mozilla.firefox", "firefox"),
            ("Data Nexus", "vyom-data-nexus", "/usr/share/vyom/assets/vyom-data-nexus.png"),
            ("Konsole", "konsole", "utilities-terminal"),
            ("System Core", "vyom-system-core", "/usr/share/vyom/assets/vyom-system-core.png"),
            ("App Canopy", "vyom-app-canopy", "/usr/share/vyom/assets/vyom-app-canopy.png"),
            ("Vyom Update", "vyom-updater", "system-software-update"),
            ("Dolphin", "dolphin", "system-file-manager"),
            ("Settings", "systemsettings", "preferences-system"),
        ]

        q = query.strip().lower()
        tiles = []
        if q:
            for a in self.all_apps:
                if q in a["name"].lower() or q in a["comment"].lower():
                    tiles.append((a["name"][:14], a["exec"], a["icon"]))
                if len(tiles) >= 8:
                    break
        elif self.active_mode == "WORKSPACE":
            tiles = default_orbit
        else:
            mode_map = {
                "CREATION": "Creation",
                "SYSTEM CORE": "System",
                "TRANSIT": "Workspace",
                "MEDITATE": "Media",
            }
            want = mode_map.get(self.active_mode, "")
            for a in self.all_apps:
                if a["category"] == want:
                    tiles.append((a["name"][:14], a["exec"], a["icon"]))
                if len(tiles) >= 8:
                    break
            if len(tiles) < 8:
                for item in default_orbit:
                    if len(tiles) >= 8:
                        break
                    tiles.append(item)

        self._current_tiles = tiles
        for idx, (name, cmd, ic) in enumerate(tiles[:8]):
            r, c = divmod(idx, 4)
            btn = QPushButton(name)
            btn.setFixedSize(102, 92)
            icon = QIcon(ic) if os.path.isfile(ic) else QIcon.fromTheme(ic, QIcon.fromTheme("application-x-executable"))
            btn.setIcon(icon)
            btn.setIconSize(QSize(34, 34))
            border = "#F59E0B" if idx == 0 else "rgba(148,163,184,0.28)"
            btn.setStyleSheet(f"""
                QPushButton {{
                    background: rgba(24, 32, 48, 0.90);
                    border: 1.5px solid {border};
                    border-radius: 16px;
                    padding: 8px;
                    font-size: 11px;
                    font-weight: 600;
                }}
                QPushButton:hover {{
                    background: rgba(54, 40, 20, 0.95);
                    border: 1.5px solid #FBBF24;
                }}
            """)
            btn.clicked.connect(lambda _=False, command=cmd: self._run_and_close(command))
            self.orbit_grid.addWidget(btn, r, c, Qt.AlignCenter)

    def _select_mode(self, mode: str):
        self.active_mode = mode
        for m, b in self.mode_buttons.items():
            b.setProperty("active", m == mode)
            b.style().unpolish(b)
            b.style().polish(b)
        self._populate_orbit(self.search.text())

    def _on_search(self, text: str):
        self._populate_orbit(text)

    def _launch_first_search(self):
        if getattr(self, "_current_tiles", None):
            self._run_and_close(self._current_tiles[0][1])

    def _switch_marg(self, mode: str):
        s = load_ui_settings()
        s["marg_mode"] = mode
        save_ui_settings(s)
        subprocess.Popen(["vyom-marg", "mode", mode], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self._refresh_telemetry()

    def _refresh_telemetry(self):
        t = get_telemetry()
        self.cpu_gauge.set_value(t["cpu"])
        self.ram_gauge.set_value(t["ram"])
        self.marg_lbl.setText(f"MARG MODE:\n{t['marg_mode']}")

    def _run_and_close(self, cmd: str):
        launch_exec(cmd)
        self.close()


def main():
    if not toggle_single_instance("nexus-portal"):
        return
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomNexusPortal()
    win.show()
    try:
        app.exec()
    finally:
        cleanup_instance("nexus-portal")


if __name__ == "__main__":
    main()

EOF_PORTAL_PY

cat <<'EOF_CANOPY_PY' > /usr/lib/vyom/vyom_app_canopy.py
#!/usr/bin/env python3
"""Vyom App Canopy — Fullscreen Curved-Arc Application Launcher for Vyom OS v2.1.0."""
import math
import os
import sys

from PySide6.QtCore import Qt, QPointF, QRectF, QSize, Signal
from PySide6.QtGui import QColor, QFont, QIcon, QPainter, QPen
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QGridLayout,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QPushButton,
    QScrollArea,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    OBSIDIAN_QSS,
    cleanup_instance,
    discover_desktop_apps,
    launch_exec,
    toggle_single_instance,
)


class LeftCategoryArc(QWidget):
    categorySelected = Signal(str)

    NODES = [
        ("All", "★", "Most Used"),
        ("Creation", "</>", "Creation"),
        ("System", "⚙", "System Core"),
        ("Media", "♫", "Media"),
        ("Utilities", "🧭", "Utilities"),
    ]

    def __init__(self, parent=None):
        super().__init__(parent)
        self.active = "All"
        self.setFixedWidth(185)
        self._node_rects = []

    def set_active(self, cat: str):
        self.active = cat
        self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        w, h = self.width(), self.height()
        # Curved golden arc on left
        arc_rect = QRectF(-150, 30, 260, h - 60)
        p.setPen(QPen(QColor(245, 158, 11, 140), 2.5))
        p.drawArc(arc_rect, -68 * 16, 136 * 16)

        self._node_rects = []
        n = len(self.NODES)
        for i, (cat, sym, label) in enumerate(self.NODES):
            t = (i / max(1, n - 1)) - 0.5  # -0.5 .. 0.5
            ang = math.radians(t * 100.0)
            cx = -20 + 130 * math.cos(ang)
            cy = h / 2 + (h * 0.36) * math.sin(ang)
            is_act = (cat == self.active)
            r = 22 if is_act else 19
            p.setBrush(QColor(58, 40, 16, 235) if is_act else QColor(20, 26, 38, 225))
            p.setPen(QPen(QColor("#FBBF24") if is_act else QColor(245, 158, 11, 145), 2.5 if is_act else 1.5))
            p.drawEllipse(QPointF(cx, cy), r, r)
            p.setPen(QColor("#FCD34D") if is_act else QColor("#E2E8F0"))
            p.setFont(QFont("Inter", 11, QFont.Bold))
            p.drawText(QRectF(cx - r, cy - r, r * 2, r * 2), Qt.AlignCenter, sym)

            p.setFont(QFont("Inter", 10, QFont.Bold if is_act else QFont.Normal))
            p.setPen(QColor("#FBBF24") if is_act else QColor("#CBD5E1"))
            p.drawText(QRectF(cx + r + 10, cy - 14, 110, 28), Qt.AlignVCenter | Qt.AlignLeft, label)
            self._node_rects.append((cat, QRectF(cx - r - 6, cy - r - 6, 155, r * 2 + 12)))

    def mousePressEvent(self, event):
        pos = event.position()
        for cat, rect in self._node_rects:
            if rect.contains(pos):
                self.set_active(cat)
                self.categorySelected.emit(cat)
                break


class RightAZArc(QWidget):
    letterSelected = Signal(str)

    LETTERS = list("ABCDEFGHIJKLMNOPQRSTUVWXYZ")

    def __init__(self, parent=None):
        super().__init__(parent)
        self.active_letter = ""
        self.setFixedWidth(92)
        self._letter_rects = []

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        w, h = self.width(), self.height()
        arc_rect = QRectF(-130, 30, 210, h - 60)
        p.setPen(QPen(QColor(245, 158, 11, 130), 2.0))
        p.drawArc(arc_rect, -68 * 16, 136 * 16)

        self._letter_rects = []
        n = len(self.LETTERS)
        for i, ch in enumerate(self.LETTERS):
            t = (i / (n - 1)) - 0.5
            ang = math.radians(t * 116.0)
            cx = -25 + 102 * math.cos(ang)
            cy = h / 2 + (h * 0.41) * math.sin(ang)
            is_act = (ch == self.active_letter)
            if is_act:
                p.setBrush(QColor("#F59E0B"))
                p.setPen(Qt.NoPen)
                p.drawEllipse(QPointF(cx, cy), 11, 11)
                p.setPen(QColor("#0B0E14"))
                p.setFont(QFont("Inter", 8, QFont.Bold))
            else:
                p.setPen(QColor("#94A3B8"))
                p.setFont(QFont("Inter", 8))
            rect = QRectF(cx - 12, cy - 10, 24, 20)
            p.drawText(rect, Qt.AlignCenter, ch)
            self._letter_rects.append((ch, rect))

    def mousePressEvent(self, event):
        pos = event.position()
        for ch, rect in self._letter_rects:
            if rect.contains(pos):
                self.active_letter = "" if self.active_letter == ch else ch
                self.update()
                self.letterSelected.emit(self.active_letter)
                break


class VyomAppCanopy(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom App Canopy")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint)
        self.setAttribute(Qt.WA_TranslucentBackground)

        self.apps = discover_desktop_apps()
        self.active_cat = "All"
        self.active_letter = ""
        self.sort_az = True
        self.cat_pills = {}

        self._build_ui()
        self.showFullScreen()

    def keyPressEvent(self, event):
        if event.key() == Qt.Key_Escape:
            self.close()
        super().keyPressEvent(event)

    def paintEvent(self, event):
        p = QPainter(self)
        p.fillRect(self.rect(), QColor(11, 14, 22, 232))

    def _build_ui(self):
        root = QVBoxLayout(self)
        root.setContentsMargins(28, 22, 28, 22)
        root.setSpacing(14)

        # Top Glass Header Bar
        top_bar = QFrame()
        top_bar.setStyleSheet("QFrame { background: rgba(20, 26, 38, 0.90); border: 1px solid rgba(245, 158, 11, 0.45); border-radius: 18px; }")
        tl = QHBoxLayout(top_bar)
        tl.setContentsMargins(20, 12, 20, 12)

        tcol = QVBoxLayout()
        tcol.setSpacing(0)
        h1 = QLabel("VYOM APP CANOPY")
        h1.setStyleSheet("font-size: 18px; font-weight: 800; color: #FBBF24; border: none;")
        h2 = QLabel("All Applications  •  Nexus Core")
        h2.setStyleSheet("font-size: 11px; color: #94A3B8; border: none;")
        tcol.addWidget(h1)
        tcol.addWidget(h2)
        tl.addLayout(tcol)
        tl.addStretch()

        self.search = QLineEdit()
        self.search.setPlaceholderText("Find apps, commands, or tools...")
        self.search.setFixedWidth(440)
        self.search.textChanged.connect(self._render_grid)
        tl.addWidget(self.search)
        tl.addStretch()

        self.count_lbl = QLabel(f"[ {len(self.apps)} Apps Installed ]")
        self.count_lbl.setStyleSheet("color: #CBD5E1; font-size: 12px; border: none;")
        tl.addWidget(self.count_lbl)

        self.sort_btn = QPushButton("Sort: A–Z")
        self.sort_btn.clicked.connect(self._toggle_sort)
        tl.addWidget(self.sort_btn)

        close_btn = QPushButton("✕")
        close_btn.setFixedWidth(38)
        close_btn.clicked.connect(self.close)
        tl.addWidget(close_btn)
        root.addWidget(top_bar)

        # Category Filter Pills
        pill_row = QHBoxLayout()
        pill_row.addStretch()
        for cat in ("All", "Workspace", "Creation", "System", "Media", "Utilities"):
            b = QPushButton(cat)
            b.setProperty("pill", True)
            b.setProperty("active", cat == "All")
            b.clicked.connect(lambda _=False, c=cat: self._select_category(c))
            self.cat_pills[cat] = b
            pill_row.addWidget(b)
        pill_row.addStretch()
        root.addLayout(pill_row)

        # Main 3-Part Layout: Left Arc + Center Scrollable Cards + Right A-Z Arc
        mid = QHBoxLayout()
        mid.setSpacing(10)

        self.left_arc = LeftCategoryArc()
        self.left_arc.categorySelected.connect(self._select_category)
        mid.addWidget(self.left_arc)

        self.scroll = QScrollArea()
        self.scroll.setWidgetResizable(True)
        self.container = QWidget()
        self.container.setStyleSheet("background: transparent;")
        self.vbox = QVBoxLayout(self.container)
        self.vbox.setContentsMargins(12, 6, 12, 24)
        self.vbox.setSpacing(16)
        self.scroll.setWidget(self.container)
        mid.addWidget(self.scroll, 1)

        self.right_arc = RightAZArc()
        self.right_arc.letterSelected.connect(self._select_letter)
        mid.addWidget(self.right_arc)

        root.addLayout(mid, 1)

        # Bottom Resume Suggestion Strip
        bot = QHBoxLayout()
        hint = QLabel("Press Esc to close  •  Click any curved node or A–Z letter to filter instantly")
        hint.setStyleSheet("color: #64748B; font-size: 11px;")
        bot.addWidget(hint)
        bot.addStretch()
        resume_btn = QPushButton("🔔 Suggested: Resume Kailash Workspace (Terminal + Files)")
        resume_btn.setStyleSheet("QPushButton { background: rgba(24,31,46,0.92); border: 1px solid rgba(245,158,11,0.5); color: #FCD34D; padding: 8px 16px; border-radius: 12px; }")
        resume_btn.clicked.connect(self._resume_workspace)
        bot.addWidget(resume_btn)
        root.addLayout(bot)

        self._render_grid()

    def _toggle_sort(self):
        self.sort_az = not self.sort_az
        self.sort_btn.setText("Sort: A–Z" if self.sort_az else "Sort: Z–A")
        self._render_grid()

    def _select_category(self, cat: str):
        self.active_cat = cat
        self.left_arc.set_active(cat)
        for c, b in self.cat_pills.items():
            b.setProperty("active", c == cat)
            b.style().unpolish(b)
            b.style().polish(b)
        self._render_grid()

    def _select_letter(self, ch: str):
        self.active_letter = ch
        self._render_grid()

    def _resume_workspace(self):
        launch_exec("konsole")
        launch_exec("vyom-data-nexus")
        self.close()

    def _render_grid(self):
        while self.vbox.count():
            item = self.vbox.takeAt(0)
            if item.widget():
                item.widget().deleteLater()

        q = self.search.text().strip().lower()
        filtered = []
        for a in self.apps:
            if self.active_cat != "All" and a["category"] != self.active_cat:
                continue
            if self.active_letter and not a["name"].upper().startswith(self.active_letter):
                continue
            if q and q not in a["name"].lower() and q not in a["comment"].lower():
                continue
            filtered.append(a)

        filtered.sort(key=lambda a: a["name"].lower(), reverse=not self.sort_az)
        self.count_lbl.setText(f"[ {len(filtered)} Apps Shown ]")

        groups = [
            ("PRATHAM • WORKSPACE & CORE", [a for a in filtered if a["category"] == "Workspace"]),
            ("SRIJAN • CREATION & MEDIA", [a for a in filtered if a["category"] in ("Creation", "Media")]),
            ("YANTRA • SYSTEM CORE", [a for a in filtered if a["category"] == "System"]),
            ("VYĀPĀR • UTILITIES", [a for a in filtered if a["category"] == "Utilities"]),
        ]

        any_shown = False
        for gtitle, glist in groups:
            if not glist:
                continue
            any_shown = True
            sec = QWidget()
            sl = QVBoxLayout(sec)
            sl.setContentsMargins(0, 0, 0, 0)
            sl.setSpacing(8)
            lbl = QLabel(gtitle)
            lbl.setStyleSheet("color: #CBD5E1; font-size: 11.5px; font-weight: 700; letter-spacing: 1px;")
            sl.addWidget(lbl)

            grid = QGridLayout()
            grid.setSpacing(12)
            cols = 5
            for idx, app_item in enumerate(glist):
                r, c = divmod(idx, cols)
                card = QPushButton(f"{app_item['name'][:18]}\n{app_item['comment'][:22]}")
                card.setMinimumHeight(82)
                ic = app_item["icon"]
                icon = QIcon(ic) if os.path.isfile(ic) else QIcon.fromTheme(ic, QIcon.fromTheme("application-x-executable"))
                card.setIcon(icon)
                card.setIconSize(QSize(34, 34))
                card.setStyleSheet("""
                    QPushButton {
                        text-align: left;
                        padding: 10px 14px;
                        background: rgba(22, 29, 43, 0.86);
                        border: 1px solid rgba(148, 163, 184, 0.24);
                        border-radius: 16px;
                        font-size: 12px;
                    }
                    QPushButton:hover {
                        background: rgba(54, 39, 18, 0.92);
                        border: 1.5px solid #F59E0B;
                        color: #FFFFFF;
                    }
                """)
                card.clicked.connect(lambda _=False, cmd=app_item["exec"]: self._launch(cmd))
                grid.addWidget(card, r, c)
            sl.addLayout(grid)
            self.vbox.addWidget(sec)

        if not any_shown:
            empty = QLabel("No matching apps found. Clear search or letter filter to view all applications.")
            empty.setStyleSheet("color: #94A3B8; font-size: 14px; padding: 40px;")
            empty.setAlignment(Qt.AlignCenter)
            self.vbox.addWidget(empty)
        self.vbox.addStretch()

    def _launch(self, cmd: str):
        launch_exec(cmd)
        self.close()


def main():
    if not toggle_single_instance("app-canopy"):
        return
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomAppCanopy()
    win.show()
    try:
        app.exec()
    finally:
        cleanup_instance("app-canopy")


if __name__ == "__main__":
    main()

EOF_CANOPY_PY

cat <<'EOF_CORE_PY' > /usr/lib/vyom/vyom_system_core.py
#!/usr/bin/env python3
"""Vyom System Core — Unified Obsidian Glass & Amber Settings Hub for Vyom OS v2.1.0."""
import os
import subprocess
import sys

from PySide6.QtCore import Qt, QPointF, QRectF, QTimer
from PySide6.QtGui import QColor, QFont, QLinearGradient, QPainter, QPen, QPixmap
from PySide6.QtWidgets import (
    QApplication,
    QComboBox,
    QFrame,
    QGridLayout,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QProgressBar,
    QPushButton,
    QScrollArea,
    QSlider,
    QStackedWidget,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    LOGO_PATH,
    OBSIDIAN_QSS,
    VYOM_VERSION,
    WALLPAPER_PATH,
    get_telemetry,
    get_username,
    launch_exec,
    load_ui_settings,
    save_ui_settings,
)


class TelemetryMandalaOrb(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.phase = 0.0
        self.setFixedSize(134, 134)
        self.timer = QTimer(self)
        self.timer.timeout.connect(self._tick)
        self.timer.start(70)

    def _tick(self):
        self.phase = (self.phase + 2.0) % 360.0
        self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        cx, cy = self.width() / 2, self.height() / 2
        for r, alpha, w in ((60, 65, 1.5), (50, 120, 2.5), (38, 190, 3.0), (24, 230, 2.0)):
            p.setPen(QPen(QColor(245, 158, 11, alpha), w))
            p.drawEllipse(QPointF(cx, cy), r, r)
        pen = QPen(QColor("#FCD34D"), 4.0)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        p.drawArc(QRectF(cx - 50, cy - 50, 100, 100), int(self.phase * 16), 110 * 16)
        p.drawArc(QRectF(cx - 38, cy - 38, 76, 76), int(-self.phase * 16), 80 * 16)
        grad = QLinearGradient(cx - 18, cy - 18, cx + 18, cy + 18)
        grad.setColorAt(0, QColor("#FDE68A"))
        grad.setColorAt(1, QColor(245, 158, 11, 40))
        p.setBrush(grad)
        p.setPen(Qt.NoPen)
        p.drawEllipse(QPointF(cx, cy), 14, 14)


class LiveDesktopPreview(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.accent = "#F59E0B"
        self.opacity_pct = 82
        self.radius = 14
        self.setFixedSize(232, 152)
        self.wp = QPixmap(WALLPAPER_PATH) if os.path.isfile(WALLPAPER_PATH) else None

    def update_preview(self, accent: str, opacity_pct: int, radius: int):
        self.accent = accent
        self.opacity_pct = opacity_pct
        self.radius = radius
        self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        rect = QRectF(2, 2, self.width() - 4, self.height() - 4)
        # Background
        if self.wp and not self.wp.isNull():
            p.drawPixmap(rect.toRect(), self.wp.scaled(rect.size().toSize(), Qt.KeepAspectRatioByExpanding, Qt.SmoothTransformation))
        else:
            grad = QLinearGradient(0, 0, 0, self.height())
            grad.setColorAt(0, QColor("#1E293B"))
            grad.setColorAt(1, QColor("#0B0E14"))
            p.setBrush(grad)
            p.setPen(Qt.NoPen)
            p.drawRoundedRect(rect, 12, 12)

        # Mini Glass Window
        alpha = int(255 * max(0.35, min(0.95, self.opacity_pct / 100.0)))
        r = max(4, min(18, int(self.radius * 0.7)))
        p.setBrush(QColor(18, 24, 36, alpha))
        p.setPen(QPen(QColor(self.accent), 1.5))
        p.drawRoundedRect(QRectF(72, 24, 142, 86), r, r)
        # Mini Window Buttons (Windows 11 style right)
        p.setPen(QColor("#CBD5E1"))
        p.setFont(QFont("Inter", 7))
        p.drawText(QRectF(172, 28, 36, 14), Qt.AlignRight, "— ▢ ✕")

        # Mini Floating Dock Pill
        p.setBrush(QColor(18, 24, 36, 235))
        p.setPen(QPen(QColor(self.accent), 1.2))
        p.drawRoundedRect(QRectF(42, 124, 148, 20), 9, 9)
        for ix in range(56, 176, 20):
            p.setBrush(QColor(self.accent) if ix == 56 else QColor("#64748B"))
            p.setPen(Qt.NoPen)
            p.drawEllipse(QPointF(ix, 134), 4.5, 4.5)

        p.setBrush(Qt.NoBrush)
        p.setPen(QPen(QColor(148, 163, 184, 100), 1.2))
        p.drawRoundedRect(rect, 12, 12)


class VyomSystemCore(QWidget):
    REALMS = [
        ("01 • SYSTEM CORE", "System Info, Updates & Hardware"),
        ("02 • PRANA / AESTHETICS", "Theme Studio, Marg & Icons"),
        ("03 • VYŪHA / INTERFACE", "Dock, Workspaces & Gestures"),
        ("04 • AKASH / CONNECTIVITY", "Wi-Fi, Bluetooth & Devices"),
        ("05 • KARMA / PERFORMANCE", "Power, Storage & Monitor"),
        ("06 • IDENTITY & KEYS", "Account, Security & KDE Modules"),
    ]

    ACCENTS = [
        ("#F59E0B", "Vyom Amber"),
        ("#3B82F6", "Himalayan Blue"),
        ("#6366F1", "Indigo"),
        ("#A855F7", "Cosmic Violet"),
        ("#10B981", "Emerald"),
        ("#EF4444", "Crimson"),
        ("#E2E8F0", "Silver"),
    ]

    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom System Core")
        self.resize(1160, 710)
        self.settings = load_ui_settings()
        self.realm_btns = []
        self.marg_btns = {}

        self._build_ui()
        self.tel_timer = QTimer(self)
        self.tel_timer.timeout.connect(self._refresh_telemetry)
        self.tel_timer.start(2500)
        self._refresh_telemetry()

    def _build_ui(self):
        self.setStyleSheet(OBSIDIAN_QSS + "VyomSystemCore { background: #0B0E14; }")
        root = QVBoxLayout(self)
        root.setContentsMargins(18, 14, 18, 14)
        root.setSpacing(12)

        # Header
        hdr = QHBoxLayout()
        logo = QLabel()
        if os.path.isfile(LOGO_PATH):
            logo.setPixmap(QPixmap(LOGO_PATH).scaled(40, 40, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        hdr.addWidget(logo)
        tc = QVBoxLayout()
        tc.setSpacing(0)
        t1 = QLabel("VYOM SYSTEM CORE")
        t1.setStyleSheet("font-size: 18px; font-weight: 800; color: #FBBF24; letter-spacing: 1px;")
        t2 = QLabel(f"OS v{VYOM_VERSION}  •  Cosmic Mandala Settings")
        t2.setStyleSheet("font-size: 11px; color: #94A3B8;")
        tc.addWidget(t1)
        tc.addWidget(t2)
        hdr.addLayout(tc)
        hdr.addStretch()

        self.search = QLineEdit()
        self.search.setPlaceholderText("Search settings, toggles, hardware...")
        self.search.setFixedWidth(300)
        self.search.textChanged.connect(self._filter_realms)
        hdr.addWidget(self.search)
        root.addLayout(hdr)

        # Body: Left Sidebar + Center Stack + Right Live Preview
        body = QHBoxLayout()
        body.setSpacing(16)

        # Left Realms
        left = QVBoxLayout()
        left.setSpacing(8)
        lh = QLabel("Cosmic Realms")
        lh.setStyleSheet("color: #CBD5E1; font-weight: 700; font-size: 13px;")
        left.addWidget(lh)
        for idx, (rtitle, rsub) in enumerate(self.REALMS):
            b = QPushButton(f"{rtitle}\n{rsub}")
            b.setStyleSheet("""
                QPushButton { text-align: left; padding: 11px 13px; background: rgba(20,26,38,0.88); border: 1px solid rgba(148,163,184,0.2); border-radius: 13px; font-size: 11.5px; }
                QPushButton:hover { border: 1px solid #F59E0B; }
            """)
            b.clicked.connect(lambda _=False, i=idx: self._switch_realm(i))
            self.realm_btns.append(b)
            left.addWidget(b)
        left.addStretch()
        lw = QWidget()
        lw.setLayout(left)
        lw.setFixedWidth(250)
        body.addWidget(lw)

        # Center Stack
        center_col = QVBoxLayout()
        center_col.setSpacing(12)

        # Persistent Telemetry + Update Banner
        top_card = QFrame()
        top_card.setStyleSheet("QFrame { background: rgba(20, 26, 38, 0.92); border: 1px solid rgba(245, 158, 11, 0.35); border-radius: 16px; }")
        top_l = QHBoxLayout(top_card)
        top_l.setContentsMargins(16, 12, 16, 12)
        top_l.setSpacing(16)
        top_l.addWidget(TelemetryMandalaOrb())

        bars = QVBoxLayout()
        bars.setSpacing(6)
        self.cpu_lbl = QLabel("CPU: 14%")
        self.cpu_bar = QProgressBar()
        self.cpu_bar.setFixedHeight(8)
        self.cpu_bar.setTextVisible(False)
        self.cpu_bar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 4px; } QProgressBar::chunk { background: #F59E0B; border-radius: 4px; }")

        self.ram_lbl = QLabel("RAM: 32%")
        self.ram_bar = QProgressBar()
        self.ram_bar.setFixedHeight(8)
        self.ram_bar.setTextVisible(False)
        self.ram_bar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 4px; } QProgressBar::chunk { background: #FBBF24; border-radius: 4px; }")

        self.therm_lbl = QLabel("Thermal: 42°C  •  KAILASH MODE Active")
        self.therm_lbl.setStyleSheet("color: #FCD34D; font-size: 11.5px; font-weight: 600; border: none;")
        for w in (self.cpu_lbl, self.cpu_bar, self.ram_lbl, self.ram_bar, self.therm_lbl):
            w.setStyleSheet(w.styleSheet() + " border: none;") if isinstance(w, QLabel) else None
            bars.addWidget(w)
        top_l.addLayout(bars, 1)

        upd_box = QFrame()
        upd_box.setStyleSheet("QFrame { background: rgba(28, 36, 52, 0.85); border: 1px solid rgba(245, 158, 11, 0.45); border-radius: 14px; }")
        ul = QVBoxLayout(upd_box)
        ul.setContentsMargins(14, 12, 14, 12)
        ul1 = QLabel(f"✓  Vyom OS v{VYOM_VERSION}")
        ul1.setStyleSheet("color: #10B981; font-weight: 700; font-size: 13px; border: none;")
        ul2 = QLabel("Obsidian Glass • BlueBuild Ready")
        ul2.setStyleSheet("color: #94A3B8; font-size: 11px; border: none;")
        upd_btn = QPushButton("Check for Updates")
        upd_btn.setProperty("accent", True)
        upd_btn.clicked.connect(lambda: launch_exec("vyom-updater"))
        ul.addWidget(ul1)
        ul.addWidget(ul2)
        ul.addWidget(upd_btn)
        top_l.addWidget(upd_box)
        center_col.addWidget(top_card)

        self.stack = QStackedWidget()
        self.stack.addWidget(self._page_system_core())
        self.stack.addWidget(self._page_aesthetics())
        self.stack.addWidget(self._page_interface())
        self.stack.addWidget(self._page_connectivity())
        self.stack.addWidget(self._page_performance())
        self.stack.addWidget(self._page_identity())
        center_col.addWidget(self.stack, 1)

        # Bottom Hardware Strip
        hw_row = QHBoxLayout()
        hw_row.setSpacing(10)
        self.hw_cpu = QLabel("Processor\nDetecting...")
        self.hw_ram = QLabel("Memory\nDetecting...")
        self.hw_disk = QLabel("Storage Mandala\nDetecting...")
        for lbl in (self.hw_cpu, self.hw_ram, self.hw_disk):
            lbl.setStyleSheet("background: rgba(20, 26, 38, 0.88); border: 1px solid rgba(148,163,184,0.22); border-radius: 12px; padding: 10px 12px; font-size: 11px; color: #CBD5E1;")
            hw_row.addWidget(lbl)
        center_col.addLayout(hw_row)

        body.addLayout(center_col, 1)

        # Right Live Preview Panel
        right = QVBoxLayout()
        right.setSpacing(12)
        rh = QLabel("Live Customization Preview")
        rh.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 13px;")
        right.addWidget(rh)
        self.preview = LiveDesktopPreview()
        self.preview.update_preview(self.settings["accent"], self.settings["glass_opacity"], self.settings["corner_radius"])
        right.addWidget(self.preview)

        pnote = QLabel("Adjust Marg Modes, Accent Color, Glass Opacity, or Corner Radius to preview live.")
        pnote.setWordWrap(True)
        pnote.setStyleSheet("color: #94A3B8; font-size: 11px;")
        right.addWidget(pnote)

        apply_btn = QPushButton("Apply Visual Changes")
        apply_btn.setProperty("accent", True)
        apply_btn.clicked.connect(self._apply_visual_settings)
        right.addWidget(apply_btn)

        kde_btn = QPushButton("Open Full KDE Settings")
        kde_btn.clicked.connect(lambda: launch_exec("systemsettings"))
        right.addWidget(kde_btn)

        right.addStretch()
        uf = QLabel(f"User: {get_username()} • Administrator\nSecurity: Signed BlueBuild")
        uf.setStyleSheet("color: #64748B; font-size: 10.5px;")
        right.addWidget(uf)

        rw = QWidget()
        rw.setLayout(right)
        rw.setFixedWidth(244)
        body.addWidget(rw)

        root.addLayout(body, 1)
        self._switch_realm(1)  # Open directly on Prana / Aesthetics Studio

    def _card(self, title: str):
        frame = QFrame()
        frame.setStyleSheet("QFrame { background: rgba(20, 26, 38, 0.88); border: 1px solid rgba(148, 163, 184, 0.22); border-radius: 16px; }")
        lay = QVBoxLayout(frame)
        lay.setContentsMargins(16, 14, 16, 14)
        lay.setSpacing(10)
        tl = QLabel(title)
        tl.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 13px; border: none;")
        lay.addWidget(tl)
        return frame, lay

    def _page_system_core(self):
        f, l = self._card("01 • System Core — OS Info & Updates")
        info = QLabel(f"Vyom OS v{VYOM_VERSION} (Obsidian Glass & Amber)\nBase: Fedora Kinoite Atomic (bootc)\nDesktop Apps: Nexus Portal, App Canopy, System Core, Data Nexus")
        info.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(info)
        row = QHBoxLayout()
        for label, cmd in (
            ("Run One-Click Vyom Update", "vyom-updater"),
            ("Re-Apply Vyom UI & Dock", "vyom-apply-ui --force"),
            ("About This System (KDE)", "kcmshell6 kcm_about-distro"),
        ):
            b = QPushButton(label)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            row.addWidget(b)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_aesthetics(self):
        f, l = self._card("02 • Prana • Theme & Aesthetics Studio")
        split = QHBoxLayout()
        split.setSpacing(16)

        # Left: Marg Presets
        ml = QVBoxLayout()
        ml.setSpacing(8)
        mhdr = QLabel("MARG MODE PRESETS")
        mhdr.setStyleSheet("color: #94A3B8; font-size: 10.5px; font-weight: 700; border: none;")
        ml.addWidget(mhdr)
        for key, title, desc in (
            ("kailash", "⛰  Kailash Mode", "Full motion, deep blur, dynamic spatial glow"),
            ("tapas", "⚡  Tapas Mode", "Maximum efficiency, disabled blur, high speed"),
            ("dhyan", "🧘  Dhyan Mode", "Zen focus, silent, deep blur, Do Not Disturb"),
        ):
            b = QPushButton(f"{title}\n{desc}")
            b.clicked.connect(lambda _=False, k=key: self._set_marg(k))
            self.marg_btns[key] = b
            ml.addWidget(b)
        ml.addStretch()
        split.addLayout(ml, 1)

        # Right: Visual Customization Controls
        vl = QVBoxLayout()
        vl.setSpacing(10)
        vhdr = QLabel("VISUAL CUSTOMIZATION")
        vhdr.setStyleSheet("color: #94A3B8; font-size: 10.5px; font-weight: 700; border: none;")
        vl.addWidget(vhdr)

        # Icon Theme
        ir = QHBoxLayout()
        il = QLabel("Icon Theme:")
        il.setStyleSheet("border: none; color: #CBD5E1;")
        self.icon_combo = QComboBox()
        self.icon_combo.addItems(["Papirus-Dark", "breeze-dark", "breeze"])
        self.icon_combo.setCurrentText(self.settings.get("icon_theme", "Papirus-Dark"))
        ir.addWidget(il)
        ir.addWidget(self.icon_combo, 1)
        vl.addLayout(ir)

        # Accent Swatches
        al = QLabel("Accent Color:")
        al.setStyleSheet("border: none; color: #CBD5E1;")
        vl.addWidget(al)
        sw_row = QHBoxLayout()
        sw_row.setSpacing(8)
        for hx, name in self.ACCENTS:
            sb = QPushButton("")
            sb.setToolTip(name)
            sb.setFixedSize(28, 28)
            sb.setStyleSheet(f"QPushButton {{ background: {hx}; border: 2px solid #F8FAFC; border-radius: 7px; padding: 0; }}")
            sb.clicked.connect(lambda _=False, col=hx: self._set_accent(col))
            sw_row.addWidget(sb)
        sw_row.addStretch()
        vl.addLayout(sw_row)

        # Glass Opacity
        self.op_lbl = QLabel(f"Glass Translucency & Opacity: {self.settings['glass_opacity']}%")
        self.op_lbl.setStyleSheet("border: none; color: #CBD5E1;")
        self.op_slider = QSlider(Qt.Horizontal)
        self.op_slider.setRange(40, 96)
        self.op_slider.setValue(int(self.settings["glass_opacity"]))
        self.op_slider.valueChanged.connect(self._on_slider_change)
        vl.addWidget(self.op_lbl)
        vl.addWidget(self.op_slider)

        # Corner Rounding
        self.rad_lbl = QLabel(f"Corner Rounding: {self.settings['corner_radius']}px")
        self.rad_lbl.setStyleSheet("border: none; color: #CBD5E1;")
        self.rad_slider = QSlider(Qt.Horizontal)
        self.rad_slider.setRange(4, 24)
        self.rad_slider.setValue(int(self.settings["corner_radius"]))
        self.rad_slider.valueChanged.connect(self._on_slider_change)
        vl.addWidget(self.rad_lbl)
        vl.addWidget(self.rad_slider)

        # Typography Scale
        tr = QHBoxLayout()
        tl = QLabel("Typography Scale:")
        tl.setStyleSheet("border: none; color: #CBD5E1;")
        self.font_combo = QComboBox()
        self.font_combo.addItems(["Inter UI • 9pt", "Inter UI • 10pt", "Inter UI • 11pt", "Inter UI • 12pt"])
        self.font_combo.setCurrentIndex(1)
        tr.addWidget(tl)
        tr.addWidget(self.font_combo, 1)
        vl.addLayout(tr)

        vl.addStretch()
        split.addLayout(vl, 1)
        l.addLayout(split)
        self._highlight_marg()
        return f

    def _page_interface(self):
        f, l = self._card("03 • Vyūha • Interface, Dock & Workspaces")
        for label, cmd in (
            ("Restore Vyom Split Floating Dock", "vyom-apply-ui --force"),
            ("Display & Monitor Configuration", "kcmshell6 kcm_kscreen"),
            ("Window Behavior & Snapping", "kcmshell6 kcm_kwinoptions"),
            ("Keyboard Shortcuts & Gestures", "kcmshell6 kcm_keys"),
            ("Notifications & Do Not Disturb", "kcmshell6 kcm_notifications"),
        ):
            b = QPushButton(label)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            l.addWidget(b)
        l.addStretch()
        return f

    def _page_connectivity(self):
        f, l = self._card("04 • Akash • Wi-Fi, Bluetooth & Devices")
        for label, cmd in (
            ("Wi-Fi, Ethernet & VPN Connections", "kcmshell6 kcm_networkmanagement"),
            ("Bluetooth Pairing & Devices", "kcmshell6 kcm_bluetooth"),
            ("Audio Output & Microphone", "kcmshell6 kcm_pulseaudio"),
            ("Printers & Scanners", "kcmshell6 kcm_printer_manager"),
        ):
            b = QPushButton(label)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            l.addWidget(b)
        l.addStretch()
        return f

    def _page_performance(self):
        f, l = self._card("05 • Karma • Power, Storage & Telemetry")
        for label, cmd in (
            ("Open Live System Monitor", "plasma-systemmonitor"),
            ("Power & Battery Profiles", "kcmshell6 kcm_powerdevilprofilesconfig"),
            ("Startup Applications (Autostart)", "kcmshell6 kcm_autostart"),
            ("Disk & Storage Analyzer (Filelight)", "filelight"),
        ):
            b = QPushButton(label)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            l.addWidget(b)
        l.addStretch()
        return f

    def _page_identity(self):
        f, l = self._card("06 • Identity & Keys — Security & Account")
        for label, cmd in (
            ("User Account & Avatar", "kcmshell6 kcm_users"),
            ("Login Screen (SDDM Obsidian Theme)", "kcmshell6 kcm_sddm"),
            ("Screen Locking & Security", "kcmshell6 kcm_screenlocker"),
            ("Firewall & Permissions", "kcmshell6 kcm_firewall"),
        ):
            b = QPushButton(label)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            l.addWidget(b)
        l.addStretch()
        return f

    def _switch_realm(self, idx: int):
        self.stack.setCurrentIndex(idx)
        for i, b in enumerate(self.realm_btns):
            if i == idx:
                b.setStyleSheet("QPushButton { text-align: left; padding: 11px 13px; background: rgba(54,39,18,0.88); border: 1.5px solid #F59E0B; border-radius: 13px; color: #FCD34D; font-weight: 700; font-size: 11.5px; }")
            else:
                b.setStyleSheet("QPushButton { text-align: left; padding: 11px 13px; background: rgba(20,26,38,0.88); border: 1px solid rgba(148,163,184,0.2); border-radius: 13px; color: #CBD5E1; font-size: 11.5px; } QPushButton:hover { border: 1px solid #F59E0B; }")

    def _filter_realms(self, text: str):
        q = text.strip().lower()
        for i, (rt, rs) in enumerate(self.REALMS):
            self.realm_btns[i].setVisible(not q or q in rt.lower() or q in rs.lower())

    def _highlight_marg(self):
        cur = self.settings.get("marg_mode", "kailash")
        for k, b in self.marg_btns.items():
            if k == cur:
                b.setStyleSheet("QPushButton { text-align: left; padding: 11px 14px; background: rgba(54,39,18,0.92); border: 1.5px solid #F59E0B; border-radius: 12px; color: #FCD34D; font-weight: 700; }")
            else:
                b.setStyleSheet("QPushButton { text-align: left; padding: 11px 14px; background: rgba(16,22,34,0.85); border: 1px solid rgba(148,163,184,0.2); border-radius: 12px; color: #CBD5E1; } QPushButton:hover { border: 1px solid #F59E0B; }")

    def _set_marg(self, mode: str):
        self.settings["marg_mode"] = mode
        save_ui_settings(self.settings)
        self._highlight_marg()
        subprocess.Popen(["vyom-marg", "mode", mode], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self._refresh_telemetry()

    def _set_accent(self, color: str):
        self.settings["accent"] = color
        self.preview.update_preview(color, self.op_slider.value(), self.rad_slider.value())

    def _on_slider_change(self):
        op = self.op_slider.value()
        rad = self.rad_slider.value()
        self.op_lbl.setText(f"Glass Translucency & Opacity: {op}%")
        self.rad_lbl.setText(f"Corner Rounding: {rad}px")
        self.settings["glass_opacity"] = op
        self.settings["corner_radius"] = rad
        self.preview.update_preview(self.settings["accent"], op, rad)

    def _apply_visual_settings(self):
        self.settings["icon_theme"] = self.icon_combo.currentText()
        save_ui_settings(self.settings)
        blur_strength = max(2, min(15, int((100 - self.settings["glass_opacity"]) / 4 + 6)))
        cmds = [
            ["kwriteconfig6", "--file", "kdeglobals", "--group", "Icons", "--key", "Theme", self.settings["icon_theme"]],
            ["kwriteconfig6", "--file", "kwinrc", "--group", "Effect-blur", "--key", "BlurStrength", str(blur_strength)],
            ["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"],
        ]
        for c in cmds:
            try:
                subprocess.Popen(c, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            except Exception:
                pass

    def _refresh_telemetry(self):
        t = get_telemetry()
        self.cpu_lbl.setText(f"CPU: {t['cpu']}%")
        self.cpu_bar.setValue(t["cpu"])
        self.ram_lbl.setText(f"RAM: {t['ram']}%")
        self.ram_bar.setValue(t["ram"])
        self.therm_lbl.setText(f"Thermal: {t['temp']}°C  •  {t['marg_mode']} MODE Active")
        self.hw_cpu.setText(f"Processor\n{t['cpu_model'][:30]}")
        self.hw_ram.setText(f"Memory & RAM\n{t['ram_total_gb']} GB Total ({t['ram']}% Used)")
        self.hw_disk.setText(f"Storage Mandala\n{t['disk_used_gb']} / {t['disk_total_gb']} GB ({t['disk_pct']}% Used)")


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomSystemCore()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_CORE_PY

cat <<'EOF_DATA_PY' > /usr/lib/vyom/vyom_data_nexus.py
#!/usr/bin/env python3
"""Vyom Data Nexus — Spatial Visual File Explorer for Vyom OS v2.1.0."""
import hashlib
import json
import os
import pwd
import shutil
import subprocess
import sys
import time
from pathlib import Path

from PySide6.QtCore import Qt, QPointF, QRectF, QSize
from PySide6.QtGui import QColor, QFont, QIcon, QPainter, QPen, QPixmap
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QGridLayout,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QProgressBar,
    QPushButton,
    QScrollArea,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    LOGO_PATH,
    OBSIDIAN_QSS,
    TAGS_FILE,
    VYOM_VERSION,
    get_recent_files,
    get_telemetry,
    launch_exec,
)

IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".bmp", ".gif"}
CODE_EXTS = {".py", ".sh", ".yml", ".yaml", ".json", ".js", ".ts", ".html", ".css", ".md", ".txt", ".c", ".cpp", ".rs"}
DOC_EXTS = {".pdf", ".docx", ".pptx", ".xlsx", ".odt", ".csv", ".txt", ".md"}
MEDIA_EXTS = IMAGE_EXTS | {".mp3", ".wav", ".flac", ".mp4", ".mkv", ".webm", ".ogg"}
ARCH_EXTS = {".zip", ".tar", ".gz", ".xz", ".7z", ".rar", ".iso"}


def fmt_size(num: int) -> str:
    for unit in ("B", "KB", "MB", "GB", "TB"):
        if num < 1024:
            return f"{num:.1f} {unit}" if unit != "B" else f"{num} B"
        num /= 1024.0
    return f"{num:.1f} PB"


def load_tag_store() -> dict:
    try:
        if TAGS_FILE.exists():
            return json.loads(TAGS_FILE.read_text())
    except Exception:
        pass
    return {"starred": [], "tags": {}}


def save_tag_store(data: dict):
    try:
        TAGS_FILE.write_text(json.dumps(data, indent=2))
    except Exception:
        pass


class MiniNodeGraph(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.setFixedHeight(105)

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        w, h = self.width(), self.height()
        p.setBrush(QColor(15, 21, 33, 220))
        p.setPen(QPen(QColor(148, 163, 184, 60), 1))
        p.drawRoundedRect(QRectF(1, 1, w - 2, h - 2), 12, 12)
        center = QPointF(w * 0.5, h * 0.5)
        nodes = [QPointF(w * 0.22, h * 0.30), QPointF(w * 0.78, h * 0.26), QPointF(w * 0.28, h * 0.78), QPointF(w * 0.75, h * 0.75)]
        p.setPen(QPen(QColor(245, 158, 11, 160), 1.6))
        for n in nodes:
            p.drawLine(center, n)
        for n in nodes:
            p.setBrush(QColor(30, 41, 59))
            p.setPen(QPen(QColor("#CBD5E1"), 1.2))
            p.drawRoundedRect(QRectF(n.x() - 10, n.y() - 10, 20, 20), 5, 5)
        p.setBrush(QColor("#F59E0B"))
        p.setPen(QPen(QColor("#FDE68A"), 2))
        p.drawRoundedRect(QRectF(center.x() - 12, center.y() - 12, 24, 24), 6, 6)


class FileNodeCard(QFrame):
    def __init__(self, path: Path, on_select, on_open, selected: bool = False):
        super().__init__()
        self.path = path
        self.on_select = on_select
        self.on_open = on_open
        self.setFixedHeight(158)
        border = "#F59E0B" if selected else "rgba(148, 163, 184, 0.24)"
        bg = "rgba(44, 34, 18, 0.86)" if selected else "rgba(22, 29, 43, 0.88)"
        self.setStyleSheet(f"QFrame {{ background: {bg}; border: 1.5px solid {border}; border-radius: 14px; }}")

        lay = QVBoxLayout(self)
        lay.setContentsMargins(10, 8, 10, 8)
        lay.setSpacing(6)

        # Preview area
        prev = QLabel()
        prev.setFixedHeight(86)
        prev.setAlignment(Qt.AlignCenter)
        prev.setStyleSheet("background: rgba(11, 15, 24, 0.85); border: 1px solid rgba(148,163,184,0.14); border-radius: 10px; color: #94A3B8; font-family: monospace; font-size: 10px;")

        ext = path.suffix.lower()
        if path.is_dir():
            prev.setText("📁  FOLDER")
            prev.setStyleSheet(prev.styleSheet() + " color: #FBBF24; font-size: 14px; font-weight: 700;")
        elif ext in IMAGE_EXTS:
            px = QPixmap(str(path))
            if not px.isNull():
                prev.setPixmap(px.scaled(220, 82, Qt.KeepAspectRatioByExpanding, Qt.SmoothTransformation))
            else:
                prev.setText("🖼  IMAGE")
        elif ext in CODE_EXTS:
            try:
                snippet = path.read_text(encoding="utf-8", errors="ignore")[:140].strip()
                prev.setAlignment(Qt.AlignLeft | Qt.AlignTop)
                prev.setText(snippet or ext.upper())
            except Exception:
                prev.setText(ext.upper())
        else:
            prev.setText(f"📄  {(ext[1:] if ext else 'FILE').upper()}")
            prev.setStyleSheet(prev.styleSheet() + " color: #CBD5E1; font-size: 13px; font-weight: 700;")
        lay.addWidget(prev)

        name_lbl = QLabel(path.name[:24])
        name_lbl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 12px; border: none;")
        lay.addWidget(name_lbl)

        try:
            st = path.stat()
            meta = f"{'Folder' if path.is_dir() else fmt_size(st.st_size)}  •  {time.strftime('%b %d', time.localtime(st.st_mtime))}"
        except Exception:
            meta = "Item"
        meta_lbl = QLabel(meta)
        meta_lbl.setStyleSheet("color: #94A3B8; font-size: 10.5px; border: none;")
        lay.addWidget(meta_lbl)

    def mousePressEvent(self, event):
        self.on_select(self.path)

    def mouseDoubleClickEvent(self, event):
        self.on_open(self.path)


class VyomDataNexus(QWidget):
    def __init__(self, start_dir: str = None):
        super().__init__()
        self.setWindowTitle("Vyom Data Nexus")
        self.resize(1180, 720)
        self.current_dir = Path(start_dir) if start_dir and os.path.isdir(start_dir) else Path.home()
        self.view_mode = "folder"  # folder | recent | starred | tag:<name>
        self.active_filter = "All"
        self.selected_path = None
        self.store = load_tag_store()
        self.filter_pills = {}

        self._build_ui()
        self._load_directory()

    def _build_ui(self):
        self.setStyleSheet(OBSIDIAN_QSS + "VyomDataNexus { background: #0B0E14; }")
        root = QVBoxLayout(self)
        root.setContentsMargins(16, 12, 16, 12)
        root.setSpacing(10)

        # Top Title Bar
        hdr = QHBoxLayout()
        logo = QLabel()
        if os.path.isfile(LOGO_PATH):
            logo.setPixmap(QPixmap(LOGO_PATH).scaled(34, 34, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        hdr.addWidget(logo)
        title = QLabel(f"VYOM DATA NEXUS  •  Anveshan Vector v{VYOM_VERSION}")
        title.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 15px; letter-spacing: 0.6px;")
        hdr.addWidget(title)
        hdr.addStretch()

        up_btn = QPushButton("↑ Up")
        up_btn.clicked.connect(self._go_up)
        hdr.addWidget(up_btn)

        dolphin_btn = QPushButton("Open in Dolphin")
        dolphin_btn.clicked.connect(lambda: launch_exec(f"dolphin '{self.current_dir}'"))
        hdr.addWidget(dolphin_btn)
        root.addLayout(hdr)

        # Body: Left Anchors + Center Canvas + Right Inspector
        body = QHBoxLayout()
        body.setSpacing(14)

        # Left Sidebar
        left = QVBoxLayout()
        left.setSpacing(6)
        for sec_title, items in (
            ("SPHERES", [
                ("🏠 Home Workspace", Path.home()),
                ("📄 Documents", Path.home() / "Documents"),
                ("⬇ Downloads", Path.home() / "Downloads"),
                ("🖼 Pictures", Path.home() / "Pictures"),
                ("🖥 Desktop", Path.home() / "Desktop"),
            ]),
            ("VECTORS", [
                ("🕒 Recent Stream", "recent"),
                ("★ Starred Nodes", "starred"),
                ("🗑 Trash Orbit", Path.home() / ".local/share/Trash/files"),
            ]),
            ("TAGS", [
                ("#Kailash", "tag:#Kailash"),
                ("#System", "tag:#System"),
                ("#Media", "tag:#Media"),
                ("#Pending", "tag:#Pending"),
            ]),
        ):
            sl = QLabel(sec_title)
            sl.setStyleSheet("color: #64748B; font-size: 10px; font-weight: 700; margin-top: 6px;")
            left.addWidget(sl)
            for lbl, target in items:
                b = QPushButton(lbl)
                b.setStyleSheet("QPushButton { text-align: left; padding: 7px 11px; background: rgba(20,26,38,0.84); border: 1px solid rgba(148,163,184,0.16); border-radius: 10px; font-size: 11.5px; } QPushButton:hover { border: 1px solid #F59E0B; }")
                b.clicked.connect(lambda _=False, t=target: self._navigate_target(t))
                left.addWidget(b)
        left.addStretch()
        lw = QWidget()
        lw.setLayout(left)
        lw.setFixedWidth(210)
        body.addWidget(lw)

        # Center Canvas
        center = QVBoxLayout()
        center.setSpacing(10)

        nav_row = QHBoxLayout()
        self.crumb_lbl = QLabel(str(self.current_dir))
        self.crumb_lbl.setStyleSheet("background: rgba(20,26,38,0.88); border: 1px solid rgba(148,163,184,0.22); border-radius: 12px; padding: 7px 12px; color: #E2E8F0; font-size: 11.5px;")
        nav_row.addWidget(self.crumb_lbl, 1)

        self.search = QLineEdit()
        self.search.setPlaceholderText("Search metadata, tags, or file name...")
        self.search.setFixedWidth(260)
        self.search.textChanged.connect(self._load_directory)
        nav_row.addWidget(self.search)
        center.addLayout(nav_row)

        filt_row = QHBoxLayout()
        ch = QLabel("Spatial File Nodes & Canvas")
        ch.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 13px;")
        filt_row.addWidget(ch)
        filt_row.addStretch()
        for fcat in ("All", "Documents", "Media", "Code", "Archives"):
            b = QPushButton(fcat)
            b.setProperty("pill", True)
            b.setProperty("active", fcat == "All")
            b.clicked.connect(lambda _=False, fc=fcat: self._set_filter(fc))
            self.filter_pills[fcat] = b
            filt_row.addWidget(b)
        center.addLayout(filt_row)

        self.scroll = QScrollArea()
        self.scroll.setWidgetResizable(True)
        self.grid_host = QWidget()
        self.grid_host.setStyleSheet("background: transparent;")
        self.grid = QGridLayout(self.grid_host)
        self.grid.setSpacing(12)
        self.scroll.setWidget(self.grid_host)
        center.addWidget(self.scroll, 1)

        # Bottom Semantic Cluster Strip
        cl_hdr = QLabel("Section: Semantic Clusters (Recent Related Nodes)")
        cl_hdr.setStyleSheet("color: #94A3B8; font-size: 11px; font-weight: 700;")
        center.addWidget(cl_hdr)
        self.cluster_row = QHBoxLayout()
        self.cluster_row.setSpacing(10)
        center.addLayout(self.cluster_row)

        body.addLayout(center, 1)

        # Right Contextual Nexus Inspector
        insp = QFrame()
        insp.setFixedWidth(258)
        insp.setStyleSheet("QFrame { background: rgba(20, 26, 38, 0.90); border: 1px solid rgba(245, 158, 11, 0.35); border-radius: 16px; }")
        il = QVBoxLayout(insp)
        il.setContentsMargins(14, 14, 14, 14)
        il.setSpacing(8)

        ih = QLabel("Contextual Nexus Inspector")
        ih.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 13px; border: none;")
        il.addWidget(ih)

        self.insp_thumb = QLabel("Select a file\nor folder")
        self.insp_thumb.setFixedHeight(110)
        self.insp_thumb.setAlignment(Qt.AlignCenter)
        self.insp_thumb.setStyleSheet("background: rgba(11,15,24,0.88); border: 1px solid rgba(245,158,11,0.35); border-radius: 12px; color: #94A3B8;")
        il.addWidget(self.insp_thumb)

        self.insp_name = QLabel("No selection")
        self.insp_name.setWordWrap(True)
        self.insp_name.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 13px; border: none;")
        il.addWidget(self.insp_name)

        self.insp_meta = QLabel("Type: —\nSize: —\nOwner: —\nSHA-256: —\nTags: —")
        self.insp_meta.setWordWrap(True)
        self.insp_meta.setStyleSheet("color: #CBD5E1; font-size: 11px; border: none;")
        il.addWidget(self.insp_meta)

        il.addWidget(MiniNodeGraph())

        for label, cb in (
            ("↗ Open Selected Item", self._open_selected),
            ("★ Toggle Starred Node", self._toggle_star),
            ("🏷 Tag as #Kailash", lambda: self._toggle_tag("#Kailash")),
            ("📋 Copy Full Path", self._copy_path),
        ):
            b = QPushButton(label)
            b.clicked.connect(cb)
            il.addWidget(b)
        il.addStretch()
        body.addWidget(insp)

        root.addLayout(body, 1)

        # Bottom Storage Bar
        stat_row = QHBoxLayout()
        t = get_telemetry()
        self.storage_lbl = QLabel(f"Storage: {t['disk_used_gb']} GB / {t['disk_total_gb']} GB used ({t['disk_pct']}%)")
        self.storage_lbl.setStyleSheet("color: #94A3B8; font-size: 11px;")
        stat_row.addWidget(self.storage_lbl)
        sbar = QProgressBar()
        sbar.setFixedSize(180, 8)
        sbar.setTextVisible(False)
        sbar.setValue(t["disk_pct"])
        sbar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 4px; } QProgressBar::chunk { background: #F59E0B; border-radius: 4px; }")
        stat_row.addWidget(sbar)
        stat_row.addStretch()
        self.sel_count_lbl = QLabel("Ready")
        self.sel_count_lbl.setStyleSheet("color: #CBD5E1; font-size: 11px;")
        stat_row.addWidget(self.sel_count_lbl)
        root.addLayout(stat_row)

    def _navigate_target(self, target):
        if isinstance(target, Path):
            if target.is_dir():
                self.current_dir = target
                self.view_mode = "folder"
        else:
            self.view_mode = str(target)
        self._load_directory()

    def _go_up(self):
        self.view_mode = "folder"
        if self.current_dir.parent != self.current_dir:
            self.current_dir = self.current_dir.parent
        self._load_directory()

    def _set_filter(self, fcat: str):
        self.active_filter = fcat
        for k, b in self.filter_pills.items():
            b.setProperty("active", k == fcat)
            b.style().unpolish(b)
            b.style().polish(b)
        self._load_directory()

    def _matches_filter(self, p: Path) -> bool:
        if self.active_filter == "All" or p.is_dir():
            return True
        ext = p.suffix.lower()
        if self.active_filter == "Documents":
            return ext in DOC_EXTS
        if self.active_filter == "Media":
            return ext in MEDIA_EXTS
        if self.active_filter == "Code":
            return ext in CODE_EXTS
        if self.active_filter == "Archives":
            return ext in ARCH_EXTS
        return True

    def _load_directory(self):
        while self.grid.count():
            item = self.grid.takeAt(0)
            if item.widget():
                item.widget().deleteLater()
        while self.cluster_row.count():
            item = self.cluster_row.takeAt(0)
            if item.widget():
                item.widget().deleteLater()

        q = self.search.text().strip().lower()
        paths = []
        if self.view_mode == "recent":
            self.crumb_lbl.setText("Nexus  ›  Recent Stream")
            paths = get_recent_files(18)
        elif self.view_mode == "starred":
            self.crumb_lbl.setText("Nexus  ›  Starred Nodes")
            paths = [Path(p) for p in self.store.get("starred", []) if Path(p).exists()]
        elif self.view_mode.startswith("tag:"):
            tag = self.view_mode.split(":", 1)[1]
            self.crumb_lbl.setText(f"Nexus  ›  Tag  ›  {tag}")
            paths = [Path(p) for p, tlist in self.store.get("tags", {}).items() if tag in tlist and Path(p).exists()]
        else:
            self.crumb_lbl.setText("  ›  ".join(["Nexus"] + [x for x in self.current_dir.parts if x != "/"]))
            try:
                paths = sorted(
                    [p for p in self.current_dir.iterdir() if not p.name.startswith(".")],
                    key=lambda x: (not x.is_dir(), x.name.lower()),
                )
            except Exception:
                paths = []

        visible = [p for p in paths if self._matches_filter(p) and (not q or q in p.name.lower())]
        self.sel_count_lbl.setText(f"{len(visible)} items shown")

        for idx, p in enumerate(visible[:45]):
            r, c = divmod(idx, 3)
            card = FileNodeCard(p, self._select_item, self._open_item, selected=(p == self.selected_path))
            self.grid.addWidget(card, r, c)

        # Populate bottom Semantic Clusters with up to 4 related/recent items
        for cp in visible[:4]:
            cb = QPushButton(f"●  {cp.name[:20]}")
            cb.setStyleSheet("QPushButton { background: rgba(24,31,46,0.9); border: 1px solid rgba(245,158,11,0.45); border-radius: 10px; padding: 6px 12px; font-size: 11px; }")
            cb.clicked.connect(lambda _=False, x=cp: self._select_item(x))
            self.cluster_row.addWidget(cb)
        self.cluster_row.addStretch()

        if visible and (self.selected_path is None or self.selected_path not in visible):
            self._select_item(visible[0], refresh_cards=False)

    def _select_item(self, path: Path, refresh_cards: bool = True):
        self.selected_path = path
        self.insp_name.setText(path.name)
        ext = path.suffix.lower()
        if path.is_file() and ext in IMAGE_EXTS:
            px = QPixmap(str(path))
            if not px.isNull():
                self.insp_thumb.setPixmap(px.scaled(220, 102, Qt.KeepAspectRatio, Qt.SmoothTransformation))
            else:
                self.insp_thumb.setText("🖼 Image")
        else:
            self.insp_thumb.setPixmap(QPixmap())
            self.insp_thumb.setText("📁 Directory" if path.is_dir() else f"📄 {(ext[1:] if ext else 'File').upper()}")

        try:
            st = path.stat()
            owner = pwd.getpwuid(st.st_uid).pw_name
            sz = "Folder" if path.is_dir() else fmt_size(st.st_size)
        except Exception:
            owner, sz = "user", "—"

        sha = "—"
        if path.is_file() and path.stat().st_size < 50 * 1024 * 1024:
            try:
                h = hashlib.sha256()
                with open(path, "rb") as f:
                    for chunk in iter(lambda: f.read(65536), b""):
                        h.update(chunk)
                sha = h.hexdigest()[:14] + "..."
            except Exception:
                pass
        tags = ", ".join(self.store.get("tags", {}).get(str(path), [])) or "None"
        self.insp_meta.setText(f"Type: {'Folder' if path.is_dir() else (ext or 'File')}\nSize: {sz}\nOwner: {owner}\nSHA-256: {sha}\nTags: {tags}")
        if refresh_cards:
            self._load_directory()

    def _open_item(self, path: Path):
        if path.is_dir():
            self.current_dir = path
            self.view_mode = "folder"
            self.selected_path = None
            self._load_directory()
        else:
            launch_exec(f"xdg-open '{path}'")

    def _open_selected(self):
        if self.selected_path:
            self._open_item(self.selected_path)

    def _toggle_star(self):
        if not self.selected_path:
            return
        sp = str(self.selected_path)
        starred = self.store.setdefault("starred", [])
        if sp in starred:
            starred.remove(sp)
        else:
            starred.append(sp)
        save_tag_store(self.store)
        self._select_item(self.selected_path, refresh_cards=False)

    def _toggle_tag(self, tag: str):
        if not self.selected_path:
            return
        sp = str(self.selected_path)
        tmap = self.store.setdefault("tags", {})
        cur = tmap.setdefault(sp, [])
        if tag in cur:
            cur.remove(tag)
        else:
            cur.append(tag)
        save_tag_store(self.store)
        self._select_item(self.selected_path, refresh_cards=False)

    def _copy_path(self):
        if self.selected_path:
            QApplication.clipboard().setText(str(self.selected_path))


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    start_dir = sys.argv[1] if len(sys.argv) > 1 else None
    win = VyomDataNexus(start_dir)
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_DATA_PY

chmod +x /usr/lib/vyom/*.py

# Wrapper binaries in /usr/bin
cat <<'EOF_BIN1' > /usr/bin/vyom-nexus-portal
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_nexus_portal.py "$@"
EOF_BIN1

cat <<'EOF_BIN2' > /usr/bin/vyom-app-canopy
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_app_canopy.py "$@"
EOF_BIN2

cat <<'EOF_BIN3' > /usr/bin/vyom-system-core
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_system_core.py "$@"
EOF_BIN3

cat <<'EOF_BIN4' > /usr/bin/vyom-data-nexus
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_data_nexus.py "$@"
EOF_BIN4

chmod +x /usr/bin/vyom-nexus-portal /usr/bin/vyom-app-canopy /usr/bin/vyom-system-core /usr/bin/vyom-data-nexus

# ------------------------------------------------------------------
# 4. Install Desktop Entries for All 4 Vyom OS Surfaces
# ------------------------------------------------------------------
cat <<'EOF_DESK1' > /usr/share/applications/vyom-nexus-portal.desktop
[Desktop Entry]
Type=Application
Name=Vyom Nexus Portal
GenericName=Start Menu & OS Hub
Comment=Vyom OS Intent Gateway, Orbital Launcher & Live Aura
Exec=/usr/bin/vyom-nexus-portal
Icon=/usr/share/vyom/assets/vyom-logo-start.png
Categories=System;
StartupNotify=false
EOF_DESK1

cat <<'EOF_DESK2' > /usr/share/applications/vyom-app-canopy.desktop
[Desktop Entry]
Type=Application
Name=Vyom App Canopy
GenericName=All Applications Drawer
Comment=Fullscreen Curved-Arc Application Launcher
Exec=/usr/bin/vyom-app-canopy
Icon=/usr/share/vyom/assets/vyom-app-canopy.png
Categories=System;
StartupNotify=false
EOF_DESK2

cat <<'EOF_DESK3' > /usr/share/applications/vyom-system-core.desktop
[Desktop Entry]
Type=Application
Name=Vyom System Core
GenericName=Settings & Customization Hub
Comment=Cosmic Mandala Settings, Marg Modes, Themes & Updates
Exec=/usr/bin/vyom-system-core
Icon=/usr/share/vyom/assets/vyom-system-core.png
Categories=Settings;System;
EOF_DESK3

cat <<'EOF_DESK4' > /usr/share/applications/vyom-data-nexus.desktop
[Desktop Entry]
Type=Application
Name=Vyom Data Nexus
GenericName=Spatial File Explorer
Comment=Visual File Manager with Preview Cards, Tags & Inspector
Exec=/usr/bin/vyom-data-nexus %u
Icon=/usr/share/vyom/assets/vyom-data-nexus.png
Categories=System;FileManager;
EOF_DESK4

# ------------------------------------------------------------------
# 5. Upgrade vyom-apply-ui to v2.1.0 (Dual-Role Floating Split Dock)
# ------------------------------------------------------------------
cat <<'EOF_APPLY_UI' > /usr/bin/vyom-apply-ui
#!/usr/bin/env bash
set -euo pipefail

TARGET_REV="2.1.0"
STATE_FILE="$HOME/.config/vyom-ui-version"
FORCE="${1:-}"

if [[ "$FORCE" != "--force" && -f "$STATE_FILE" ]]; then
    CURRENT_REV="$(cat "$STATE_FILE" 2>/dev/null || true)"
    if [[ "$CURRENT_REV" == "$TARGET_REV" ]]; then
        exit 0
    fi
fi

# Wait briefly for Plasma Shell DBus service
for _ in $(seq 1 25); do
    if busctl --user status org.kde.plasmashell >/dev/null 2>&1; then
        break
    fi
    sleep 1
done

# Clear KDE icon cache so the new Shiva & Trishul emblem renders immediately
rm -f "$HOME/.cache/icon-cache.kcache" 2>/dev/null || true

# 1. Apply Vyom Obsidian Amber color scheme, wallpaper & clean fonts
plasma-apply-colorscheme VyomObsidianAmber >/dev/null 2>&1 || true
plasma-apply-wallpaperimage /usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png >/dev/null 2>&1 || true

kwriteconfig6 --file kdeglobals --group General --key font "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key menuFont "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key toolBarFont "Inter,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group WM --key activeFont "Inter,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1"

if [[ -d /usr/share/icons/Papirus-Dark ]]; then
    kwriteconfig6 --file kdeglobals --group Icons --key Theme "Papirus-Dark"
fi

# 2. Disable Shake Cursor & accidental hot-corner triggers; keep deep Blur
kwriteconfig6 --file kwinrc --group Plugins --key shakecursorEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 11
kwriteconfig6 --file kwinrc --group ElectricBorders --key TopLeft None
kwriteconfig6 --file kwinrc --group ElectricBorders --key TopRight None
kwriteconfig6 --file kwinrc --group ElectricBorders --key BottomLeft None
kwriteconfig6 --file kwinrc --group ElectricBorders --key BottomRight None

# 3. Windows 11-style (Redmond) titlebar buttons via Klassy if present
if command -v klassy-settings >/dev/null 2>&1 ||    [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration3/org.kde.klassy.so ]] ||    [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration2/org.kde.klassy.so ]]; then
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library "org.kde.klassy"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "Klassy"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"
    mkdir -p "$HOME/.config/klassy"
    cp -f /etc/xdg/klassy/klassyrc "$HOME/.config/klassy/klassyrc" 2>/dev/null || true
fi

# 4. Build Dual-Role Floating Split Dock via Plasma scripting
PLASMA_JS='
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png");
    d.writeConfig("FillMode", 2);
}

var oldPanels = panels();
for (var p = 0; p < oldPanels.length; p++) {
    oldPanels[p].remove();
}

// --- Pill 1: Centered Dual-Role Floating Dock ---
var dock = new Panel();
dock.location = "bottom";
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = true;
dock.height = 54;
dock.hiding = "none";

// Far-Left: Vyom Emblem -> Vyom Nexus Portal (Start Menu)
var portalBtn = dock.addWidget("org.kde.plasma.icon");
portalBtn.currentConfigGroup = ["General"];
portalBtn.writeConfig("url", "file:///usr/share/applications/vyom-nexus-portal.desktop");

// Middle: Core Pinned Apps & Running Tasks
var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "preferred://browser",
    "applications:vyom-data-nexus.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:vyom-system-core.desktop",
    "applications:vyom-updater.desktop"
]);
tasks.writeConfig("groupingStrategy", 1);

// Far-Right: 9-Dot Grid -> Vyom App Canopy (All-Apps Launcher)
var canopyBtn = dock.addWidget("org.kde.plasma.icon");
canopyBtn.currentConfigGroup = ["General"];
canopyBtn.writeConfig("url", "file:///usr/share/applications/vyom-app-canopy.desktop");

// --- Pill 2: Detached Bottom-Right Floating Status Pill ---
var statusPill = new Panel();
statusPill.location = "bottom";
statusPill.alignment = "right";
statusPill.lengthMode = "fit";
statusPill.floating = true;
statusPill.height = 44;
statusPill.hiding = "none";

statusPill.addWidget("org.kde.plasma.systemtray");
statusPill.addWidget("org.vyom.controlcenter");

var clock = statusPill.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateFormat", "shortDate");
'

busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$PLASMA_JS" >/dev/null 2>&1 || true
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true

mkdir -p "$(dirname "$STATE_FILE")"
echo "$TARGET_REV" > "$STATE_FILE"
EOF_APPLY_UI

chmod +x /usr/bin/vyom-apply-ui

# Ensure plymouth default theme is registered before initramfs module runs
if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme vyom || true
fi

# Refresh icon & desktop caches
gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
update-desktop-database /usr/share/applications >/dev/null 2>&1 || true

echo "================================================================"
echo "  Vyom OS v2.1.0 installation completed cleanly!"
echo "================================================================"
