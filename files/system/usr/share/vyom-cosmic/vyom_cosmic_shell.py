#!/usr/bin/env python3
"""Vyom OS v1.1 — Cosmic Edition Dual-Mode Desktop Shell (PySide6)."""

from __future__ import annotations

import json
import math
import os
import shutil
import subprocess
import sys
import time
from collections import deque
from pathlib import Path

try:
    import psutil
except ImportError:
    psutil = None

from PySide6.QtCore import Qt, QTimer, QRectF, QPointF
from PySide6.QtGui import (
    QColor,
    QConicalGradient,
    QFont,
    QLinearGradient,
    QPainter,
    QPainterPath,
    QPen,
)
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QPushButton,
    QSlider,
    QVBoxLayout,
    QWidget,
)

WORLDS_DIR = Path("/usr/share/vyom-cosmic/worlds")
STATE_DIR = Path(os.environ.get("XDG_STATE_HOME", Path.home() / ".local" / "state")) / "vyom-os"
WORLD_STATE_FILE = STATE_DIR / "active_world.json"

WORLDS = {
    "cosmic": {
        "name": "COSMIC LINUX",
        "subtitle": "Native Wayland • Creation & Dev Universe",
        "accent1": "#A47CFF",
        "accent2": "#F6C684",
        "border": "rgba(176, 158, 245, 95)",
        "bg": "rgba(16, 20, 38, 214)",
        "wallpaper": str(WORLDS_DIR / "world_cosmic.png"),
        "apps": [
            ("Files", ["dolphin"]),
            ("Browser", ["xdg-open", "https://"]),
            ("Terminal", ["konsole"]),
            ("App Hub", ["plasma-discover"]),
            ("Bottles (.exe)", ["flatpak", "run", "com.usebottles.bottles"]),
            ("Waydroid (.apk)", ["waydroid", "show-full-ui"]),
            ("Settings", ["systemsettings"]),
        ],
    },
    "windows": {
        "name": "WINDOWS REALM",
        "subtitle": "Bottles / Wine / Proton • .EXE & PC Apps",
        "accent1": "#56B2FF",
        "accent2": "#B8E4FF",
        "border": "rgba(86, 178, 255, 115)",
        "bg": "rgba(12, 22, 44, 218)",
        "wallpaper": str(WORLDS_DIR / "world_windows.png"),
        "apps": [
            ("Bottles Hub", ["flatpak", "run", "com.usebottles.bottles"]),
            ("Files (.exe)", ["dolphin"]),
            ("Terminal", ["konsole"]),
            ("Sleep Wine (0MB)", ["/usr/bin/vyom-reaper", "--force"]),
            ("Browser", ["xdg-open", "https://"]),
        ],
    },
    "android": {
        "name": "ANDROID REALM",
        "subtitle": "Waydroid Container • Mobile & .APK Apps",
        "accent1": "#52E0A4",
        "accent2": "#C6FFD8",
        "border": "rgba(82, 224, 164, 115)",
        "bg": "rgba(10, 28, 26, 218)",
        "wallpaper": str(WORLDS_DIR / "world_android.png"),
        "apps": [
            ("Waydroid UI", ["waydroid", "show-full-ui"]),
            ("Files (.apk)", ["dolphin"]),
            ("Terminal", ["konsole"]),
            ("Sleep Android", ["/usr/bin/vyom-reaper", "--force"]),
            ("Doctor", ["konsole", "-e", "/usr/bin/vyom-doctor"]),
        ],
    },
    "studio": {
        "name": "FOCUS STUDIO",
        "subtitle": "Distraction-Free • Deep Work & Study Realm",
        "accent1": "#F6C684",
        "accent2": "#E0A868",
        "border": "rgba(246, 198, 132, 115)",
        "bg": "rgba(22, 22, 30, 220)",
        "wallpaper": str(WORLDS_DIR / "world_studio.png"),
        "apps": [
            ("Files", ["dolphin"]),
            ("Browser", ["xdg-open", "https://"]),
            ("Terminal", ["konsole"]),
            ("Privacy Curtain", ["/usr/bin/vyom-privacy-curtain"]),
            ("Settings", ["systemsettings"]),
        ],
    },
}


def launch_cmd(cmd: list[str]) -> None:
    try:
        subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    except Exception:
        pass


def detect_hw_tier() -> str:
    env_tier = os.environ.get("VYOM_HW_TIER", "").strip()
    if env_tier:
        return env_tier
    if shutil.which("vyom-hw-tune"):
        try:
            out = subprocess.check_output(["vyom-hw-tune", "--print"], text=True, timeout=2).strip()
            if out:
                return out
        except Exception:
            pass
    return "balanced"


def get_now_playing() -> str:
    if not shutil.which("playerctl"):
        return ""
    try:
        status = subprocess.check_output(["playerctl", "status"], stderr=subprocess.DEVNULL, text=True, timeout=1).strip()
        if status.lower() != "playing":
            return ""
        meta = subprocess.check_output(
            ["playerctl", "metadata", "--format", "{{ title }} — {{ artist }}"],
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=1,
        ).strip()
        return meta[:38]
    except Exception:
        return ""


def set_system_volume(percent: int) -> None:
    pct = max(0, min(100, int(percent)))
    if shutil.which("wpctl"):
        launch_cmd(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{pct}%"])
    elif shutil.which("pactl"):
        launch_cmd(["pactl", "set-sink-volume", "@DEFAULT_SINK@", f"{pct}%"])


def apply_plasma_wallpaper(image_path: str) -> None:
    if not Path(image_path).exists() or not shutil.which("qdbus6"):
        return
    js = (
        "var allDesktops = desktops();"
        "for (i=0;i<allDesktops.length;i++) {"
        "  d = allDesktops[i];"
        "  d.wallpaperPlugin = 'org.kde.image';"
        "  d.currentConfigGroup = Array('Wallpaper', 'org.kde.image', 'General');"
        f"  d.writeConfig('Image', 'file://{image_path}');"
        "}"
    )
    launch_cmd(["qdbus6", "org.kde.plasmashell", "/PlasmaShell", "org.kde.PlasmaShell.evaluateScript", js])


class CosmicWarpOverlay(QWidget):
    def __init__(self, world_name: str, subtitle: str, c1: str, c2: str) -> None:
        super().__init__()
        self.world_name = world_name
        self.subtitle = subtitle
        self.c1 = QColor(c1)
        self.c2 = QColor(c2)
        self.progress = 0.0
        self.setWindowFlags(
            Qt.WindowType.FramelessWindowHint
            | Qt.WindowType.WindowStaysOnTopHint
            | Qt.WindowType.Tool
        )
        self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)
        self.setAttribute(Qt.WidgetAttribute.WA_TransparentForMouseEvents, True)
        self.setGeometry(QApplication.primaryScreen().geometry())
        self.timer = QTimer(self)
        self.timer.timeout.connect(self._step)
        self.timer.start(28)

    def _step(self) -> None:
        self.progress += 0.075
        if self.progress >= 1.0:
            self.timer.stop()
            self.close()
            self.deleteLater()
            return
        self.update()

    def paintEvent(self, _event) -> None:
        p = QPainter(self)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)
        w, h = self.width(), self.height()
        cx, cy = w / 2.0, h / 2.0
        alpha_env = math.sin(self.progress * math.pi)
        p.fillRect(0, 0, w, h, QColor(7, 9, 20, int(195 * alpha_env)))
        max_r = math.hypot(w, h) * 0.52
        for idx, offset in enumerate((0.0, 0.14, 0.28)):
            t = max(0.0, min(1.0, self.progress - offset))
            if t <= 0.0:
                continue
            r = 45 + t * max_r
            col = QColor(self.c1 if idx % 2 == 0 else self.c2)
            col.setAlpha(int(210 * (1.0 - t) * alpha_env))
            p.setPen(QPen(col, 3.0 - idx * 0.6))
            p.setBrush(Qt.BrushStyle.NoBrush)
            p.drawEllipse(QPointF(cx, cy), r, r)
        p.setPen(QColor(245, 247, 255, int(255 * alpha_env)))
        p.setFont(QFont("Inter", 26, QFont.Weight.Bold))
        p.drawText(QRectF(0, cy - 36, w, 40), Qt.AlignmentFlag.AlignCenter, f"✦  {self.world_name}")
        sub_col = QColor(self.c2)
        sub_col.setAlpha(int(235 * alpha_env))
        p.setPen(sub_col)
        p.setFont(QFont("Inter", 11, QFont.Weight.Medium))
        p.drawText(QRectF(0, cy + 12, w, 24), Qt.AlignmentFlag.AlignCenter, self.subtitle)


class PrivacyCurtainOverlay(QWidget):
    def __init__(self) -> None:
        super().__init__()
        self.setWindowTitle("Vyom Privacy Curtain")
        self.setWindowFlags(Qt.WindowType.FramelessWindowHint | Qt.WindowType.WindowStaysOnTopHint)
        self.setGeometry(QApplication.primaryScreen().geometry())
        self.setCursor(Qt.CursorShape.PointingHandCursor)

    def paintEvent(self, _event) -> None:
        p = QPainter(self)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)
        w, h = self.width(), self.height()
        grad = QLinearGradient(0, 0, w, h)
        grad.setColorAt(0.0, QColor(7, 9, 20, 252))
        grad.setColorAt(0.5, QColor(18, 21, 46, 252))
        grad.setColorAt(1.0, QColor(12, 14, 30, 252))
        p.fillRect(0, 0, w, h, grad)
        cx, cy = w / 2.0, h / 2.0
        p.setPen(QPen(QColor(164, 124, 255, 130), 2.0))
        p.drawEllipse(QPointF(cx, cy), 92, 92)
        p.setPen(QPen(QColor(246, 198, 132, 165), 2.0))
        p.drawEllipse(QPointF(cx, cy), 68, 68)
        p.setPen(QColor(246, 198, 132))
        p.setFont(QFont("Inter", 20, QFont.Weight.Bold))
        p.drawText(QRectF(0, cy - 18, w, 36), Qt.AlignmentFlag.AlignCenter, "✦  VYOM PRIVACY CURTAIN")
        p.setPen(QColor(175, 184, 222))
        p.setFont(QFont("Inter", 11))
        p.drawText(QRectF(0, cy + 112, w, 26), Qt.AlignmentFlag.AlignCenter, "Click anywhere or press ESC to return to your workspace")

    def mousePressEvent(self, _event) -> None:
        self.close()

    def keyPressEvent(self, event) -> None:
        if event.key() in (Qt.Key.Key_Escape, Qt.Key.Key_Return, Qt.Key.Key_Space):
            self.close()


class CosmicCard(QFrame):
    def __init__(self, title: str, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self.setObjectName("CosmicCard")
        self.vbox = QVBoxLayout(self)
        self.vbox.setContentsMargins(13, 9, 13, 11)
        self.vbox.setSpacing(6)
        self.hdr = QLabel(title)
        self.hdr.setStyleSheet("color: #B4BCE0; font-size: 10px; font-weight: 700; letter-spacing: 1.4px;")
        self.vbox.addWidget(self.hdr)
        self.apply_theme("rgba(16, 20, 38, 214)", "rgba(176, 158, 245, 95)", "#F6C684")

    def apply_theme(self, bg: str, border: str, hover_accent: str) -> None:
        self.setStyleSheet(f"""
            #CosmicCard {{
                background-color: {bg};
                border: 1px solid {border};
                border-radius: 14px;
            }}
            QLabel {{ color: #F2F4FF; background: transparent; }}
            QPushButton {{
                background-color: rgba(34, 40, 74, 210);
                color: #F2F4FF;
                border: 1px solid {border};
                border-radius: 8px;
                padding: 5px 9px;
                font-size: 11px;
                font-weight: 600;
            }}
            QPushButton:hover {{
                background-color: rgba(66, 56, 118, 232);
                border-color: {hover_accent};
            }}
        """)


class OrbitalGauge(QWidget):
    def __init__(self, label_sub: str = "LOAD", parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self.setMinimumSize(124, 102)
        self.percent = 0.0
        self.primary_text = "0%"
        self.sub_text = label_sub
        self.phase = 0.0
        self.c1 = QColor("#A47CFF")
        self.c2 = QColor("#F6C684")

    def set_colors(self, c1: str, c2: str) -> None:
        self.c1 = QColor(c1)
        self.c2 = QColor(c2)
        self.update()

    def set_value(self, percent: float, primary_text: str, sub_text: str | None = None, animate: bool = True) -> None:
        self.percent = max(0.0, min(100.0, percent))
        self.primary_text = primary_text
        if sub_text is not None:
            self.sub_text = sub_text
        if animate:
            self.phase = (self.phase + 0.09) % (2 * math.pi)
        self.update()

    def paintEvent(self, _event) -> None:
        p = QPainter(self)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)
        w, h = self.width(), self.height()
        cx, cy = w / 2.0, h / 2.0
        r = min(w, h) * 0.40
        p.setPen(QPen(QColor(150, 160, 215, 45), 1.4))
        p.drawEllipse(QPointF(cx, cy), r + 6, r + 6)
        rect = QRectF(cx - r, cy - r, r * 2, r * 2)
        p.setPen(QPen(QColor(46, 52, 92, 160), 6.5, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap))
        p.drawArc(rect, 0, 360 * 16)
        grad = QConicalGradient(QPointF(cx, cy), 90)
        grad.setColorAt(0.0, self.c2)
        grad.setColorAt(0.5, self.c1)
        grad.setColorAt(1.0, self.c2)
        p.setPen(QPen(grad, 6.5, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap))
        p.drawArc(rect, 90 * 16, int(-360 * 16 * (self.percent / 100.0)))
        sx = cx + (r + 6) * math.cos(self.phase)
        sy = cy + (r + 6) * math.sin(self.phase)
        p.setBrush(self.c2)
        p.setPen(Qt.PenStyle.NoPen)
        p.drawEllipse(QPointF(sx, sy), 3.0, 3.0)
        p.setPen(QColor("#F2F4FF"))
        p.setFont(QFont("Inter", 14, QFont.Weight.Bold))
        p.drawText(QRectF(cx - r, cy - 15, r * 2, 20), Qt.AlignmentFlag.AlignCenter, self.primary_text)
        p.setPen(QColor("#A2AACE"))
        p.setFont(QFont("Inter", 8, QFont.Weight.Medium))
        p.drawText(QRectF(cx - r, cy + 6, r * 2, 16), Qt.AlignmentFlag.AlignCenter, self.sub_text)


class NebulaWaveWidget(QWidget):
    def __init__(self, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self.setMinimumSize(180, 58)
        self.t = 0.0
        self.amp = 0.35
        self.c1 = QColor("#A47CFF")
        self.c2 = QColor("#F6C684")

    def set_colors(self, c1: str, c2: str) -> None:
        self.c1 = QColor(c1)
        self.c2 = QColor(c2)
        self.update()

    def tick(self, active: bool = False) -> None:
        self.t += 0.14 if active else 0.07
        target = 0.85 if active else 0.30
        self.amp += (target - self.amp) * 0.15
        self.update()

    def paintEvent(self, _event) -> None:
        p = QPainter(self)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)
        w, h = self.width(), self.height()
        mid = h / 2.0
        c1 = QColor(self.c1); c1.setAlpha(195)
        c2 = QColor(self.c2); c2.setAlpha(210)
        for col, freq, speed, scale in [(c1, 0.045, 1.0, 1.0), (c2, 0.062, -1.35, 0.72)]:
            path = QPainterPath()
            for x in range(0, w, 3):
                env = math.sin((x / max(1, w)) * math.pi)
                y = mid + math.sin(x * freq + self.t * speed) * (h * 0.36 * self.amp * scale) * env
                if x == 0:
                    path.moveTo(x, y)
                else:
                    path.lineTo(x, y)
            p.setPen(QPen(col, 2.1))
            p.drawPath(path)


class NetworkSparkline(QWidget):
    def __init__(self, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self.setMinimumSize(180, 42)
        self.samples: deque[float] = deque([0.0] * 36, maxlen=36)
        self.c1 = QColor("#A47CFF")
        self.c2 = QColor("#F6C684")

    def set_colors(self, c1: str, c2: str) -> None:
        self.c1 = QColor(c1)
        self.c2 = QColor(c2)
        self.update()

    def push(self, kbps: float) -> None:
        self.samples.append(kbps)
        self.update()

    def paintEvent(self, _event) -> None:
        p = QPainter(self)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)
        w, h = self.width(), self.height()
        peak = max(max(self.samples), 10.0)
        path = QPainterPath()
        n = len(self.samples)
        for i, val in enumerate(self.samples):
            x = (i / max(1, n - 1)) * (w - 4) + 2
            y = h - 4 - (val / peak) * (h - 10)
            if i == 0:
                path.moveTo(x, y)
            else:
                path.lineTo(x, y)
        grad = QLinearGradient(0, 0, w, 0)
        grad.setColorAt(0.0, self.c1)
        grad.setColorAt(1.0, self.c2)
        p.setPen(QPen(grad, 2.0))
        p.drawPath(path)


class VyomCosmicDesktop(QWidget):
    def __init__(self) -> None:
        super().__init__()
        self.setWindowTitle("Vyom OS v1.1 — Cosmic Dual Mode")
        self.setWindowFlags(
            Qt.WindowType.FramelessWindowHint
            | Qt.WindowType.WindowStaysOnBottomHint
            | Qt.WindowType.Tool
        )
        self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)
        self.setGeometry(QApplication.primaryScreen().availableGeometry())

        self.hw_tier = detect_hw_tier()
        self.dual_mode = "unified"
        self.active_world = "cosmic"
        self.animations_paused = False
        self.focus_seconds = 25 * 60
        self.focus_running = False
        self.prev_net = psutil.net_io_counters() if psutil else None
        self.prev_time = time.monotonic()
        self.clip_history: deque[str] = deque(maxlen=4)
        self.last_clip = ""
        self._overlays: list[QWidget] = []
        self._cards: list[CosmicCard] = []

        self._build_ui()
        self._apply_world_style("cosmic", transition=False)

        self.stats_timer = QTimer(self)
        self.stats_timer.timeout.connect(self._update_telemetry)
        self.stats_timer.start(1000)

        wave_ms = 110 if self.hw_tier == "vm-fast" else 55
        self.wave_timer = QTimer(self)
        self.wave_timer.timeout.connect(self._tick_wave)
        self.wave_timer.start(wave_ms)
        self._update_telemetry()

    def _build_ui(self) -> None:
        root = QVBoxLayout(self)
        root.setContentsMargins(18, 12, 18, 16)
        root.setSpacing(10)

        self.island = QFrame()
        self.island.setStyleSheet("""
            QFrame {
                background-color: rgba(14, 18, 36, 228);
                border: 1px solid rgba(176, 158, 245, 110);
                border-radius: 16px;
            }
            QLabel { color: #F2F4FF; background: transparent; font-size: 12px; }
            QPushButton {
                background-color: rgba(34, 40, 74, 215);
                color: #F2F4FF;
                border: 1px solid rgba(176, 158, 245, 95);
                border-radius: 10px;
                padding: 4px 10px;
                font-size: 11px;
                font-weight: 600;
            }
            QPushButton:hover {
                background-color: rgba(74, 58, 134, 235);
                border-color: #F6C684;
            }
        """)
        island_lay = QHBoxLayout(self.island)
        island_lay.setContentsMargins(14, 6, 14, 6)
        island_lay.setSpacing(10)

        self.lbl_brand = QLabel("✦  VYOM OS v1.1")
        self.lbl_brand.setStyleSheet("font-weight: 700; letter-spacing: 1.1px; color: #F6C684;")
        self.btn_mode = QPushButton("MODE: UNIFIED")
        self.btn_mode.clicked.connect(self._toggle_dual_mode)
        self.lbl_island_center = QLabel("--:--  •  ORBITAL SYNC")
        self.lbl_island_center.setStyleSheet("font-weight: 700; font-size: 12px;")
        self.lbl_tier = QLabel(f"TIER: {self.hw_tier.upper()}")
        self.lbl_tier.setStyleSheet("color: #70E8BA; font-size: 10px; font-weight: 700;")
        self.btn_cc = QPushButton("Control Center ▾")
        self.btn_cc.clicked.connect(self._toggle_control_center)
        self.btn_curtain = QPushButton("Privacy Curtain")
        self.btn_curtain.clicked.connect(self._open_privacy_curtain)

        island_lay.addWidget(self.lbl_brand)
        island_lay.addWidget(self.btn_mode)
        island_lay.addStretch(1)
        island_lay.addWidget(self.lbl_island_center)
        island_lay.addStretch(1)
        island_lay.addWidget(self.lbl_tier)
        island_lay.addWidget(self.btn_cc)
        island_lay.addWidget(self.btn_curtain)
        root.addWidget(self.island)

        self.cc_drawer = CosmicCard("COSMIC CONTROL CENTER // QUICK ACTIONS")
        self.cc_drawer.setVisible(False)
        cc_row = QHBoxLayout()
        cc_row.setSpacing(10)
        lbl_vol = QLabel("Volume:")
        self.vol_slider = QSlider(Qt.Orientation.Horizontal)
        self.vol_slider.setRange(0, 100)
        self.vol_slider.setValue(70)
        self.vol_slider.setFixedWidth(130)
        self.vol_slider.valueChanged.connect(set_system_volume)
        self.btn_pause_anim = QPushButton("Pause Animations")
        self.btn_pause_anim.clicked.connect(self._toggle_animations)
        btn_reap = QPushButton("Sleep Idle Apps (0 MB)")
        btn_reap.clicked.connect(lambda: launch_cmd(["/usr/bin/vyom-reaper", "--force"]))
        btn_doc = QPushButton("Run Vyom Doctor")
        btn_doc.clicked.connect(lambda: launch_cmd(["konsole", "-e", "bash", "-c", "/usr/bin/vyom-doctor; read -p 'Press Enter to close...'"]))
        for w in (lbl_vol, self.vol_slider, self.btn_pause_anim, btn_reap, btn_doc):
            cc_row.addWidget(w)
        cc_row.addStretch(1)
        self.cc_drawer.vbox.addLayout(cc_row)
        self._cards.append(self.cc_drawer)
        root.addWidget(self.cc_drawer)

        mid = QHBoxLayout()
        mid.setSpacing(14)

        left_col = QVBoxLayout()
        left_col.setSpacing(10)
        cpu_card = CosmicCard("CELESTIAL CPU"); self.cpu_gauge = OrbitalGauge("LOAD"); cpu_card.vbox.addWidget(self.cpu_gauge); self._cards.append(cpu_card); left_col.addWidget(cpu_card)
        ram_card = CosmicCard("STELLAR RAM"); self.ram_gauge = OrbitalGauge("MEM"); ram_card.vbox.addWidget(self.ram_gauge); self._cards.append(ram_card); left_col.addWidget(ram_card)
        net_card = CosmicCard("ORBITAL NETWORK"); self.net_graph = NetworkSparkline(); self.lbl_net = QLabel("0 KB/s"); self.lbl_net.setStyleSheet("font-size: 12px; font-weight: 700; color: #F6C684;"); net_card.vbox.addWidget(self.net_graph); net_card.vbox.addWidget(self.lbl_net); self._cards.append(net_card); left_col.addWidget(net_card)
        disk_card = CosmicCard("STORAGE SPHERE"); self.disk_gauge = OrbitalGauge("ROOT"); disk_card.vbox.addWidget(self.disk_gauge); self._cards.append(disk_card); left_col.addWidget(disk_card)
        left_wrap = QWidget(); left_wrap.setFixedWidth(212); left_wrap.setLayout(left_col); mid.addWidget(left_wrap)

        center_col = QVBoxLayout()
        center_col.addStretch(1)
        self.lbl_world_banner = QLabel("UNIFIED COSMIC SPACE — ALL ECOSYSTEMS SIDE-BY-SIDE")
        self.lbl_world_banner.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self.lbl_world_banner.setStyleSheet("color: #F6C684; font-size: 11px; font-weight: 700; letter-spacing: 1.5px;")
        center_col.addWidget(self.lbl_world_banner)

        self.search_box = QLineEdit()
        self.search_box.setPlaceholderText("✦  VYOM // DISCOVER & LAUNCH (app, .exe/.apk path, or 'timer 10')...")
        self.search_box.setFixedWidth(480)
        self.search_box.setFixedHeight(44)
        self.search_box.setStyleSheet("""
            QLineEdit {
                background-color: rgba(18, 22, 42, 228);
                color: #F2F4FF;
                border: 1px solid rgba(246, 198, 132, 155);
                border-radius: 12px;
                padding: 0 16px;
                font-size: 13px;
            }
            QLineEdit:focus { border: 1.5px solid #F6C684; }
        """)
        self.search_box.returnPressed.connect(self._run_search)
        center_col.addWidget(self.search_box, alignment=Qt.AlignmentFlag.AlignCenter)

        world_bar = QHBoxLayout()
        world_bar.setSpacing(8)
        self.world_btns: dict[str, QPushButton] = {}
        for key, label in [
            ("cosmic", "✦ Cosmic Linux"),
            ("windows", "⊞ Windows Realm"),
            ("android", "◈ Android Realm"),
            ("studio", "◐ Focus Studio"),
        ]:
            b = QPushButton(label)
            b.setStyleSheet("""
                QPushButton {
                    background-color: rgba(18, 22, 44, 215);
                    color: #F2F4FF;
                    border: 1px solid rgba(176, 158, 245, 95);
                    border-radius: 10px;
                    padding: 6px 12px;
                    font-size: 11px;
                    font-weight: 600;
                }
                QPushButton:hover {
                    background-color: rgba(74, 58, 134, 235);
                    border-color: #F6C684;
                }
            """)
            b.clicked.connect(lambda _=False, k=key: self.switch_world(k))
            self.world_btns[key] = b
            world_bar.addWidget(b)
        center_col.addLayout(world_bar)
        center_col.addStretch(1)
        mid.addLayout(center_col, stretch=1)

        right_col = QVBoxLayout()
        right_col.setSpacing(10)
        audio_card = CosmicCard("NEBULA AUDIO"); self.nebula_wave = NebulaWaveWidget(); audio_card.vbox.addWidget(self.nebula_wave); self._cards.append(audio_card); right_col.addWidget(audio_card)
        focus_card = CosmicCard("ORBITAL FOCUS"); self.lbl_focus = QLabel("25:00"); self.lbl_focus.setAlignment(Qt.AlignmentFlag.AlignCenter); self.lbl_focus.setStyleSheet("font-size: 26px; font-weight: 700; color: #F2F4FF;"); focus_card.vbox.addWidget(self.lbl_focus)
        btn_row = QHBoxLayout()
        b_orbit = QPushButton("Orbit"); b_rest = QPushButton("Rest"); b_reset = QPushButton("Reset")
        b_orbit.clicked.connect(self._toggle_focus); b_rest.clicked.connect(lambda: self._set_focus(5 * 60)); b_reset.clicked.connect(lambda: self._set_focus(25 * 60))
        for b in (b_orbit, b_rest, b_reset): btn_row.addWidget(b)
        focus_card.vbox.addLayout(btn_row); self._cards.append(focus_card); right_col.addWidget(focus_card)

        shelf_card = CosmicCard("COSMIC SHELF // CLIPBOARD")
        self.shelf_btns: list[QPushButton] = []
        for idx in range(3):
            sb = QPushButton(f"Slot {idx + 1} (empty)")
            sb.clicked.connect(lambda _=False, i=idx: self._restore_clip(i))
            self.shelf_btns.append(sb)
            shelf_card.vbox.addWidget(sb)
        self._cards.append(shelf_card); right_col.addWidget(shelf_card)

        eco_card = CosmicCard("ALL-IN-ONE ECOSYSTEMS")
        self.btn_linux = QPushButton("[ LINUX ]  ●  NATIVE")
        self.btn_win = QPushButton("[ WINDOWS ]  ●  BOTTLES")
        self.btn_and = QPushButton("[ ANDROID ]  ●  WAYDROID")
        self.btn_linux.clicked.connect(lambda: launch_cmd(["plasma-discover"]))
        self.btn_win.clicked.connect(lambda: launch_cmd(["flatpak", "run", "com.usebottles.bottles"]))
        self.btn_and.clicked.connect(lambda: launch_cmd(["waydroid", "show-full-ui"]))
        for b in (self.btn_linux, self.btn_win, self.btn_and): eco_card.vbox.addWidget(b)
        self._cards.append(eco_card); right_col.addWidget(eco_card); right_col.addStretch(1)
        right_wrap = QWidget(); right_wrap.setFixedWidth(235); right_wrap.setLayout(right_col); mid.addWidget(right_wrap)
        root.addLayout(mid, stretch=1)

        self.dock = QFrame()
        self.dock.setStyleSheet("""
            QFrame {
                background-color: rgba(16, 20, 38, 228);
                border: 1px solid rgba(246, 198, 132, 115);
                border-radius: 16px;
            }
            QPushButton {
                background-color: rgba(32, 38, 70, 210);
                color: #F2F4FF;
                border: 1px solid rgba(166, 144, 245, 95);
                border-radius: 10px;
                padding: 8px 14px;
                font-size: 12px;
                font-weight: 600;
            }
            QPushButton:hover {
                background-color: rgba(74, 58, 134, 240);
                border-color: #F6C684;
            }
        """)
        self.dock_lay = QHBoxLayout(self.dock)
        self.dock_lay.setContentsMargins(16, 9, 16, 9)
        self.dock_lay.setSpacing(10)
        root.addWidget(self.dock, alignment=Qt.AlignmentFlag.AlignCenter)

    def _populate_dock(self, items: list[tuple[str, list[str]]]) -> None:
        while self.dock_lay.count():
            child = self.dock_lay.takeAt(0)
            if child.widget():
                child.widget().deleteLater()
        for label, cmd in items:
            btn = QPushButton(label)
            btn.clicked.connect(lambda _=False, c=cmd: launch_cmd(c))
            self.dock_lay.addWidget(btn)

    def _toggle_dual_mode(self) -> None:
        if self.dual_mode == "unified":
            self.dual_mode = "worlds"
            self.btn_mode.setText("MODE: WORLDS")
            self._apply_world_style(self.active_world, transition=True)
        else:
            self.dual_mode = "unified"
            self.btn_mode.setText("MODE: UNIFIED")
            self.lbl_world_banner.setText("UNIFIED COSMIC SPACE — ALL ECOSYSTEMS SIDE-BY-SIDE")
            self._populate_dock(WORLDS["cosmic"]["apps"])

    def switch_world(self, world_key: str) -> None:
        if world_key not in WORLDS:
            return
        self.dual_mode = "worlds"
        self.btn_mode.setText("MODE: WORLDS")
        self.active_world = world_key
        self._apply_world_style(world_key, transition=True)

    def _apply_world_style(self, world_key: str, transition: bool = True) -> None:
        w = WORLDS[world_key]
        if transition:
            warp = CosmicWarpOverlay(w["name"], w["subtitle"], w["accent1"], w["accent2"])
            warp.show()
            self._overlays.append(warp)
            apply_plasma_wallpaper(w["wallpaper"])
        for card in self._cards:
            card.apply_theme(w["bg"], w["border"], w["accent2"])
        for g in (self.cpu_gauge, self.ram_gauge, self.disk_gauge):
            g.set_colors(w["accent1"], w["accent2"])
        self.nebula_wave.set_colors(w["accent1"], w["accent2"])
        self.net_graph.set_colors(w["accent1"], w["accent2"])
        if self.dual_mode == "worlds":
            self.lbl_world_banner.setText(f"WORLD: {w['name']}  —  {w['subtitle']}")
            self._populate_dock(w["apps"])
        else:
            self.lbl_world_banner.setText("UNIFIED COSMIC SPACE — ALL ECOSYSTEMS SIDE-BY-SIDE")
            self._populate_dock(WORLDS["cosmic"]["apps"])
        try:
            STATE_DIR.mkdir(parents=True, exist_ok=True)
            WORLD_STATE_FILE.write_text(json.dumps({"mode": self.dual_mode, "world": world_key}), encoding="utf-8")
        except OSError:
            pass

    def _toggle_control_center(self) -> None:
        vis = not self.cc_drawer.isVisible()
        self.cc_drawer.setVisible(vis)
        self.btn_cc.setText("Control Center ▴" if vis else "Control Center ▾")

    def _toggle_animations(self) -> None:
        self.animations_paused = not self.animations_paused
        self.btn_pause_anim.setText("Resume Animations" if self.animations_paused else "Pause Animations")

    def _open_privacy_curtain(self) -> None:
        curtain = PrivacyCurtainOverlay()
        curtain.showFullScreen()
        self._overlays.append(curtain)

    def _run_search(self) -> None:
        query = self.search_box.text().strip()
        if not query:
            return
        self.search_box.clear()
        low = query.lower()
        if low.startswith("timer "):
            try:
                mins = max(1, int(low.split()[1]))
                self._set_focus(mins * 60)
                self.focus_running = True
                return
            except ValueError:
                pass
        if low.startswith("world "):
            target_w = low.split()[1]
            if target_w in WORLDS:
                self.switch_world(target_w)
                return
        if low in {"curtain", "privacy"}:
            self._open_privacy_curtain()
            return
        if low == "doctor":
            launch_cmd(["konsole", "-e", "bash", "-c", "/usr/bin/vyom-doctor; read -p 'Press Enter...'"])
            return
        p = Path(query).expanduser()
        if p.exists():
            launch_cmd(["/usr/bin/vyom-open", str(p)])
        else:
            launch_cmd(query.split())

    def _toggle_focus(self) -> None:
        self.focus_running = not self.focus_running

    def _set_focus(self, seconds: int) -> None:
        self.focus_running = False
        self.focus_seconds = seconds
        self.lbl_focus.setText(f"{seconds // 60:02d}:{seconds % 60:02d}")

    def _poll_clipboard(self) -> None:
        cb = QApplication.clipboard()
        if not cb:
            return
        txt = cb.text().strip()
        if txt and txt != self.last_clip:
            self.last_clip = txt
            if txt not in self.clip_history:
                self.clip_history.appendleft(txt)
            for idx, btn in enumerate(self.shelf_btns):
                if idx < len(self.clip_history):
                    preview = self.clip_history[idx].replace("\n", " ")[:22]
                    btn.setText(f"📋 {preview}")

    def _restore_clip(self, idx: int) -> None:
        if idx < len(self.clip_history):
            cb = QApplication.clipboard()
            if cb:
                cb.setText(self.clip_history[idx])

    def _tick_wave(self) -> None:
        if not self.animations_paused:
            self.nebula_wave.tick(active=self.focus_running)

    def _update_telemetry(self) -> None:
        clock = time.strftime("%I:%M %p")
        track = get_now_playing()
        if self.focus_running:
            island_txt = f"{clock}  •  FOCUS {self.focus_seconds // 60:02d}:{self.focus_seconds % 60:02d}"
        elif track:
            island_txt = f"{clock}  •  ♪ {track}"
        else:
            mode_tag = f"WORLD: {WORLDS[self.active_world]['name']}" if self.dual_mode == "worlds" else "UNIFIED SYNC"
            island_txt = f"{clock}  •  {mode_tag}"
        self.lbl_island_center.setText(island_txt)

        if self.focus_running and self.focus_seconds > 0:
            self.focus_seconds -= 1
            self.lbl_focus.setText(f"{self.focus_seconds // 60:02d}:{self.focus_seconds % 60:02d}")

        self._poll_clipboard()

        if psutil:
            anim = not self.animations_paused
            cpu = psutil.cpu_percent(interval=None)
            self.cpu_gauge.set_value(cpu, f"{int(round(cpu))}%", "LOAD", animate=anim)
            mem = psutil.virtual_memory()
            self.ram_gauge.set_value(mem.percent, f"{mem.used / (1024 ** 3):.1f} GB", f"/ {mem.total / (1024 ** 3):.0f} GB", animate=anim)
            disk = psutil.disk_usage("/")
            self.disk_gauge.set_value(disk.percent, f"{disk.used / (1024 ** 3):.0f} GB", f"/ {disk.total / (1024 ** 3):.0f} GB", animate=anim)
            now = time.monotonic()
            cur_net = psutil.net_io_counters()
            if self.prev_net is not None:
                dt = max(0.2, now - self.prev_time)
                delta = (cur_net.bytes_recv - self.prev_net.bytes_recv) + (cur_net.bytes_sent - self.prev_net.bytes_sent)
                kbps = max(0.0, delta / 1024.0 / dt)
                self.net_graph.push(kbps)
                self.lbl_net.setText(f"{kbps / 1024.0:.1f} MB/s" if kbps >= 1024 else f"{kbps:.0f} KB/s")
            self.prev_net = cur_net
            self.prev_time = now


def main(argv: list[str] | None = None) -> int:
    args = argv if argv is not None else sys.argv[1:]
    app = QApplication(sys.argv)
    if "--privacy-curtain" in args:
        c = PrivacyCurtainOverlay()
        c.showFullScreen()
        return app.exec()
    win = VyomCosmicDesktop()
    win.show()
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())
