"""Vyom OS v5.0 (Living Atmosphere) — Shared Glass Engine, Palette & Helpers."""
import math
import os
import shutil
import subprocess
from pathlib import Path
from typing import Optional, Tuple

VYOM_VERSION = "5.0.1-atmosphere"
VYOM_EDITION = "Organic & Living Atmosphere"

USER_CONFIG_DIR = Path.home() / ".config" / "vyom"
USER_LOCAL_SHARE = Path.home() / ".local" / "share" / "vyom-atmosphere"
SYS_SHARE = Path("/usr/share/vyom-atmosphere")
USER_SOUNDS = Path.home() / ".local" / "share" / "sounds" / "vyom-atmosphere"
SYS_SOUNDS = Path("/usr/share/sounds/vyom-atmosphere")


def resolve_asset(rel: str) -> Path:
    """Look in user-space Phase 1 dir first, then system Phase 2 dir."""
    u = USER_LOCAL_SHARE / rel
    if u.exists():
        return u
    return SYS_SHARE / rel


def resolve_sound(filename: str) -> Path:
    u = USER_SOUNDS / filename
    if u.exists():
        return u
    return SYS_SOUNDS / filename


def get_wallpaper_path() -> Path:
    return resolve_asset("wallpapers/atmosphere-forest.jpg")


def get_icon_path(name: str) -> Path:
    return resolve_asset(f"icons/{name}.png")


# Sampled directly from Family 06 Organic & Living Atmosphere (32769.png)
PALETTE = {
    "sky_slate": "#4C6066",
    "dawn_gold": "#E2BC80",
    "warm_ivory": "#FAF6EA",
    "sun_glow": "#F2D49B",
    "sage_dark": "#222925",
    "sage_mid": "#35403A",
    "sage_glass": "#48544E",
    "pine_deep": "#1E261A",
    "cyan_sandbox": "#7CCBE2",
    "text": "#F4F1EA",
    "text_muted": "#D2D4CA",
    "danger": "#E2766C",
}

ATMOS_QSS = """
QWidget {
    background-color: #202824;
    color: #F4F1EA;
    font-family: "Inter", "Noto Sans", "DejaVu Sans", sans-serif;
    font-size: 10pt;
}
QFrame#Card {
    background-color: rgba(68, 78, 72, 165);
    border: 1px solid rgba(242, 224, 186, 95);
    border-radius: 14px;
}
QLabel#Title {
    font-size: 14.5pt;
    font-weight: 700;
    color: #FAF6EC;
    background: transparent;
}
QLabel#Subtitle {
    font-size: 9.2pt;
    color: #D2D5C8;
    background: transparent;
}
QLabel#SectionHeader {
    font-size: 8.2pt;
    font-weight: 700;
    letter-spacing: 1px;
    color: #E8C486;
    background: transparent;
}
QPushButton {
    background-color: rgba(92, 102, 94, 140);
    color: #FAF6EC;
    border: 1px solid rgba(244, 232, 206, 90);
    border-radius: 9px;
    padding: 7px 14px;
    font-weight: 600;
}
QPushButton:hover {
    border-color: #EED096;
    background-color: rgba(122, 130, 114, 185);
}
QPushButton#Primary {
    background-color: #E2BC80;
    color: #1D241E;
    border: 1px solid #FAF0D4;
}
QPushButton#Primary:hover { background-color: #F0CFA0; }
QPushButton#CyanBtn {
    background-color: rgba(38, 74, 88, 195);
    color: #DDF6FF;
    border: 1px solid #7CCBE2;
}
QPushButton#CyanBtn:hover { background-color: rgba(54, 98, 114, 220); }
QPushButton#Danger {
    background-color: rgba(96, 48, 44, 185);
    color: #FCE2DF;
    border: 1px solid #E2766C;
}
QLineEdit, QPlainTextEdit {
    background-color: rgba(24, 30, 27, 175);
    color: #F4F1EA;
    border: 1px solid rgba(232, 214, 178, 70);
    border-radius: 9px;
    padding: 6px 9px;
}
QPlainTextEdit {
    font-family: "JetBrains Mono", "DejaVu Sans Mono", monospace;
    font-size: 9pt;
}
QCheckBox { background: transparent; color: #F4F1EA; spacing: 8px; }
"""


def play_audio(name: str, non_blocking: bool = True) -> None:
    wav = resolve_sound(f"{name}.wav")
    if not wav.exists():
        return
    player = shutil.which("pw-play") or shutil.which("paplay") or shutil.which("aplay")
    if not player:
        return
    try:
        if non_blocking:
            subprocess.Popen([player, str(wav)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        else:
            subprocess.run([player, str(wav)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=3, check=False)
    except Exception:
        pass


def bind_identity(app, desktop_id: str, icon_name: str) -> None:
    app.setDesktopFileName(desktop_id)
    ic = get_icon_path(icon_name)
    if ic.exists():
        from PySide6.QtGui import QIcon
        app.setWindowIcon(QIcon(str(ic)))


def try_enable_kwin_blur(widget) -> bool:
    """Ask KWin X11/XWayland for true real-time Kawase GPU blur behind a window."""
    xprop = shutil.which("xprop")
    if not xprop:
        return False
    plat = os.environ.get("QT_QPA_PLATFORM", "")
    # xprop only works on X11/XWayland window IDs
    if plat == "wayland":
        return False
    try:
        wid = int(widget.winId())
        r = subprocess.run(
            [xprop, "-id", str(wid), "-f", "_KDE_NET_WM_BLUR_BEHIND_REGION", "32c",
             "-set", "_KDE_NET_WM_BLUR_BEHIND_REGION", "0"],
            capture_output=True, text=True, timeout=1.0, check=False,
        )
        return r.returncode == 0
    except Exception:
        return False


class GlassBackdrop:
    """Screen-matched blurred forest backdrop cache so widgets show frosted refraction even under pure Wayland / VBox."""
    def __init__(self, screen_w: int = 1920, screen_h: int = 1080):
        self.sw = max(320, int(screen_w))
        self.sh = max(240, int(screen_h))
        self._blurred = None
        self._wall_key = ""

    def _ensure_loaded(self, sw: int, sh: int):
        wp = get_wallpaper_path()
        key = f"{wp}|{sw}x{sh}|{wp.stat().st_mtime if wp.exists() else 0}"
        if self._blurred is not None and self._wall_key == key:
            return
        self.sw, self.sh = sw, sh
        self._wall_key = key
        if not wp.exists():
            self._blurred = None
            return
        try:
            from PIL import Image, ImageFilter
            from PySide6.QtGui import QImage
            # Load, aspect-fill crop to screen geometry, downscale for fast silky Gaussian blur, upscale back
            with Image.open(wp) as src:
                src = src.convert("RGBA")
                iw, ih = src.size
                scale = max(sw / iw, sh / ih)
                nw, nh = max(sw, int(iw * scale)), max(sh, int(ih * scale))
                resized = src.resize((nw, nh), Image.Resampling.BILINEAR)
                lx = (nw - sw) // 2
                ly = (nh - sh) // 2
                cropped = resized.crop((lx, ly, lx + sw, ly + sh))
                small = cropped.resize((max(64, sw // 4), max(64, sh // 4)), Image.Resampling.BILINEAR)
                blurred = small.filter(ImageFilter.GaussianBlur(radius=6.0)).resize((sw, sh), Image.Resampling.BILINEAR)
                raw = blurred.tobytes("raw", "RGBA")
                self._blurred = QImage(raw, sw, sh, sw * 4, QImage.Format_RGBA8888).copy()
        except Exception:
            self._blurred = None

    def get_crop(self, gx: int, gy: int, w: int, h: int, screen_w: int, screen_h: int):
        self._ensure_loaded(screen_w, screen_h)
        if self._blurred is None:
            return None
        from PySide6.QtCore import QRect
        r = QRect(int(gx), int(gy), int(w), int(h)).intersected(self._blurred.rect())
        if r.isEmpty():
            return None
        return self._blurred.copy(r)


def draw_glass_surface(painter, path, win_x: int, win_y: int, w: int, h: int,
                       screen_w: int, screen_h: int, backdrop: Optional[GlassBackdrop],
                       warm_bias: float = 0.25, droplet_seed: int = 1):
    """Paint frosted sage-dawn glass clipped to `path` with real backdrop refraction + condensation + rim."""
    from PySide6.QtCore import QPointF, QRectF
    from PySide6.QtGui import QBrush, QColor, QLinearGradient, QPen, QRadialGradient

    painter.save()
    painter.setClipPath(path)

    # 1. Sampled blurred forest refraction behind the exact window coordinates
    if backdrop is not None:
        crop = backdrop.get_crop(win_x, win_y, w, h, screen_w, screen_h)
        if crop is not None:
            painter.setOpacity(0.84)
            painter.drawImage(QRectF(0, 0, w, h), crop)
            painter.setOpacity(1.0)

    # 2. Translucent frosted mist tint (cool left -> warm dawn right)
    tint = QLinearGradient(0, 0, w, h)
    tint.setColorAt(0.0, QColor(148, 160, 152, int(86 + 22 * (1 - warm_bias))))
    tint.setColorAt(0.45, QColor(124, 128, 114, 72))
    tint.setColorAt(1.0, QColor(226, 200, 152, int(74 + 48 * warm_bias)))
    painter.fillRect(QRectF(0, 0, w, h), QBrush(tint))

    # 3. Diagonal sunlit glass sheen from upper-right
    beam = QRadialGradient(QPointF(w * 0.88, h * 0.08), max(w, h) * 0.92)
    beam.setColorAt(0.0, QColor(255, 236, 192, int(78 + 46 * warm_bias)))
    beam.setColorAt(0.45, QColor(246, 224, 178, 22))
    beam.setColorAt(1.0, QColor(246, 224, 178, 0))
    painter.fillRect(QRectF(0, 0, w, h), QBrush(beam))

    # 4. Subtle condensation micro-droplets near glass edge
    if droplet_seed > 0:
        for i in range(9):
            ang = (i * 2.399 + droplet_seed * 1.1)
            rx = w * (0.08 + 0.84 * (0.5 + 0.5 * math.sin(ang * 1.7)))
            ry = h * (0.06 + 0.88 * (0.5 + 0.5 * math.cos(ang * 2.1)))
            rad = 2.0 + (i % 3) * 1.6
            # Keep droplets near edges so they don't clutter inner text
            if 0.22 * w < rx < 0.78 * w and 0.14 * h < ry < 0.86 * h:
                rx = w * (0.93 if (i % 2 == 0) else 0.06)
            dg = QRadialGradient(QPointF(rx - rad * 0.3, ry - rad * 0.3), rad * 1.3)
            dg.setColorAt(0.0, QColor(255, 252, 240, 150))
            dg.setColorAt(0.6, QColor(220, 214, 194, 48))
            dg.setColorAt(1.0, QColor(42, 48, 42, 62))
            painter.setPen(QPen(QColor(255, 248, 230, 80), 0.7))
            painter.setBrush(QBrush(dg))
            painter.drawEllipse(QPointF(rx, ry), rad, rad * 1.12)

    painter.restore()

    # 5. Crisp double specular glass rim (warm white top-left -> dawn gold right/bottom)
    rim = QLinearGradient(0, 0, w, h)
    rim.setColorAt(0.0, QColor(255, 250, 236, 175))
    rim.setColorAt(0.45, QColor(232, 224, 200, 95))
    rim.setColorAt(1.0, QColor(246, 208, 138, 165))
    from PySide6.QtCore import Qt as _Qt
    painter.setBrush(_Qt.NoBrush)
    painter.setPen(QPen(QBrush(rim), 1.6))
    painter.drawPath(path)


def draw_three_glass_dots(painter, x0: int = 18, y0: int = 18, spacing: int = 22, hover_idx: int = -1):
    """Draw the signature 3 circular frosted glass dots on the top-left of every window."""
    from PySide6.QtCore import QPointF
    from PySide6.QtGui import QBrush, QColor, QPen, QRadialGradient
    hover_cols = (QColor(232, 182, 122, 220), QColor(230, 208, 158, 220), QColor(178, 216, 188, 220))
    for idx in range(3):
        cx = x0 + idx * spacing
        cy = y0
        r = 6.2
        if idx == hover_idx:
            painter.setBrush(QBrush(hover_cols[idx]))
            painter.setPen(QPen(QColor(255, 248, 230, 230), 1.0))
        else:
            g = QRadialGradient(QPointF(cx - 1.8, cy - 1.8), r * 1.4)
            g.setColorAt(0.0, QColor(255, 252, 244, 210))
            g.setColorAt(0.65, QColor(220, 222, 212, 125))
            g.setColorAt(1.0, QColor(156, 162, 154, 92))
            painter.setBrush(QBrush(g))
            painter.setPen(QPen(QColor(255, 248, 234, 155), 0.9))
        painter.drawEllipse(QPointF(cx, cy), r, r)


def hit_test_glass_dots(px: float, py: float, x0: int = 18, y0: int = 18, spacing: int = 22) -> int:
    for idx in range(3):
        cx = x0 + idx * spacing
        if (px - cx) ** 2 + (py - y0) ** 2 <= 9.5 ** 2:
            return idx
    return -1
