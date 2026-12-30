#!/usr/bin/env bash
# ==============================================================================
# VYOM OS v4.0.0 — STAGE 2: BEDROCK + UNIFIED COMMAND HUB
# Atomic Fedora Kinoite (KDE Plasma 6 / Wayland / PipeWire / BlueBuild)
# Place this file at: files/scripts/install-vyom-v2.sh
# ==============================================================================
set -euo pipefail

# Optional sandbox root for offline CI testing (empty = real system root "/")
R="${VYOM_ROOT:-}"
VYOM_VERSION="4.1.0-stage2"

echo "=================================================================="
echo "  VYOM OS ${VYOM_VERSION} — Stage 1 + Stage 2 Unified Hub Installer"
echo "  Target root: ${R:-/}"
echo "=================================================================="

# ------------------------------------------------------------------------------
# 0. DIRECTORY SKELETON
# ------------------------------------------------------------------------------
mkdir -p \
  "${R}/usr/bin" \
  "${R}/usr/libexec" \
  "${R}/usr/lib/vyom" \
  "${R}/usr/lib/systemd/zram-generator.conf.d" \
  "${R}/usr/share/vyom/assets" \
  "${R}/usr/share/vyom/wallpapers" \
  "${R}/usr/share/vyom/icons" \
  "${R}/usr/share/vyom/custom" \
  "${R}/usr/share/plymouth/themes/vyom-bedrock" \
  "${R}/usr/share/sddm/themes/vyom-obsidian" \
  "${R}/usr/share/icons/Vyom-Obsidian-Cursor/cursors" \
  "${R}/usr/share/sounds/vyom-nada" \
  "${R}/usr/share/color-schemes" \
  "${R}/usr/share/applications" \
  "${R}/etc/plymouth" \
  "${R}/etc/sddm.conf.d" \
  "${R}/etc/sysctl.d" \
  "${R}/etc/xdg/autostart"

# ------------------------------------------------------------------------------
# 1. ATOMIC BEDROCK TUNING (ZRAM + VM MEMORY + ZERO KDE GEAR SPLASH)
# ------------------------------------------------------------------------------
echo "[1/9] Writing ZRAM, memory tuning, and zero-splash system config..."

cat > "${R}/usr/lib/systemd/zram-generator.conf.d/99-vyom-zram.conf" <<'EOF'
[zram0]
zram-size = min(ram, 8192)
compression-algorithm = zstd
swap-priority = 100
EOF

cat > "${R}/etc/sysctl.d/99-vyom-memory.conf" <<'EOF'
# Vyom OS Stage 1 — Responsive compressed ZRAM desktop tuning
vm.swappiness = 150
vm.page-cluster = 0
vm.vfs_cache_pressure = 50
EOF

# Permanently disable stock KDE Plasma gear splash (prevents splash flash)
cat > "${R}/etc/xdg/ksplashrc" <<'EOF'
[KSplash]
Engine=none
Theme=None
EOF

# ------------------------------------------------------------------------------
# 2. SHARED PYTHON LIBRARY (/usr/lib/vyom/vyom_common.py)
#    Single source of truth for paths, palette, audio, and Wayland App-ID
# ------------------------------------------------------------------------------
echo "[2/9] Installing shared Python library (/usr/lib/vyom/vyom_common.py)..."

cat > "${R}/usr/lib/vyom/vyom_common.py" <<'EOF'
"""Shared constants, palette, styling, and helpers for Vyom OS Stage 1 apps."""
import os
import shutil
import subprocess
from pathlib import Path

VYOM_VERSION = "4.1.0-stage2"
VYOM_EDITION = "Unified Sovereign — Stage 2 Unified Hub"

SHARE_DIR = Path("/usr/share/vyom")
ASSETS_DIR = SHARE_DIR / "assets"
WALLPAPERS_DIR = SHARE_DIR / "wallpapers"
ICONS_DIR = SHARE_DIR / "icons"
CUSTOM_DIR = SHARE_DIR / "custom"
SOUNDS_DIR = Path("/usr/share/sounds/vyom-nada")

USER_CONFIG_DIR = Path.home() / ".config" / "vyom"
SOUND_MODE_FILE = USER_CONFIG_DIR / "sound_mode"

# Unified Sovereign Palette (Obsidian, Brushed Titanium, Dawn Copper, Lunar Silver)
PALETTE = {
    "bg_void": "#080B12",
    "bg_panel": "#111622",
    "bg_card": "#171D2B",
    "border": "#2C364A",
    "titanium": "#64748B",
    "copper": "#E2A952",
    "silver": "#93C5FD",
    "emerald": "#10B981",
    "crimson": "#EF4444",
    "text": "#F1F5F9",
    "text_muted": "#94A3B8",
}

OBSIDIAN_QSS = f"""
QWidget {{
    background-color: {PALETTE['bg_void']};
    color: {PALETTE['text']};
    font-family: "Inter", "Noto Sans", "DejaVu Sans", sans-serif;
    font-size: 10pt;
}}
QFrame#Card {{
    background-color: {PALETTE['bg_panel']};
    border: 1px solid {PALETTE['border']};
    border-radius: 10px;
}}
QLabel#Title {{
    font-size: 15pt;
    font-weight: 700;
    color: {PALETTE['text']};
    background: transparent;
}}
QLabel#Subtitle {{
    font-size: 9.5pt;
    color: {PALETTE['text_muted']};
    background: transparent;
}}
QLabel#SectionHeader {{
    font-size: 8.5pt;
    font-weight: 700;
    letter-spacing: 1px;
    color: {PALETTE['copper']};
    background: transparent;
}}
QPushButton {{
    background-color: {PALETTE['bg_card']};
    color: {PALETTE['text']};
    border: 1px solid {PALETTE['border']};
    border-radius: 7px;
    padding: 8px 14px;
    font-weight: 600;
}}
QPushButton:hover {{
    border-color: {PALETTE['copper']};
    background-color: #1E2638;
}}
QPushButton:pressed {{
    background-color: #141A26;
}}
QPushButton#Primary {{
    background-color: {PALETTE['copper']};
    color: {PALETTE['bg_void']};
    border: 1px solid {PALETTE['copper']};
}}
QPushButton#Primary:hover {{
    background-color: #EBB86A;
}}
QPushButton#Danger {{
    background-color: #2B1519;
    color: #FCA5A5;
    border: 1px solid {PALETTE['crimson']};
}}
QPushButton#Danger:hover {{
    background-color: #3D1B21;
}}
QComboBox {{
    background-color: {PALETTE['bg_card']};
    color: {PALETTE['text']};
    border: 1px solid {PALETTE['border']};
    border-radius: 6px;
    padding: 6px 10px;
}}
QPlainTextEdit {{
    background-color: #05070C;
    color: #CBD5E1;
    border: 1px solid {PALETTE['border']};
    border-radius: 8px;
    font-family: "JetBrains Mono", "DejaVu Sans Mono", monospace;
    font-size: 9pt;
    padding: 8px;
}}
QScrollArea {{
    border: none;
    background: transparent;
}}
"""


def get_sound_mode() -> str:
    try:
        if SOUND_MODE_FILE.exists():
            mode = SOUND_MODE_FILE.read_text(encoding="utf-8").strip().lower()
            if mode in ("full", "quiet", "mauna"):
                return mode
    except OSError:
        pass
    return "full"


def play_sound(event_name: str, non_blocking: bool = True) -> None:
    """Play a 48 kHz Nada Brahma WAV event respecting Full / Quiet / Mauna mode."""
    mode = get_sound_mode()
    if mode == "mauna":
        return
    if mode == "quiet" and event_name in ("click_soft", "shankha_breath"):
        return
    wav = SOUNDS_DIR / f"{event_name}.wav"
    if not wav.exists():
        return
    player = shutil.which("pw-play") or shutil.which("paplay") or shutil.which("aplay")
    if not player:
        return
    try:
        if non_blocking:
            subprocess.Popen(
                [player, str(wav)],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
        else:
            subprocess.run(
                [player, str(wav)],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                timeout=4,
                check=False,
            )
    except Exception:
        pass


def bind_wayland_identity(app, desktop_id: str, icon_name: str) -> None:
    """Bind desktopFileName & window icon so Wayland never shows an orange 'W'."""
    app.setDesktopFileName(desktop_id)
    icon_path = ICONS_DIR / f"{icon_name}.png"
    if icon_path.exists():
        from PySide6.QtGui import QIcon
        app.setWindowIcon(QIcon(str(icon_path)))
EOF

# ------------------------------------------------------------------------------
# 3. PROCEDURAL + CUSTOM ASSET GENERATOR (Wallpapers, Icons, Plymouth Sprites)
# ------------------------------------------------------------------------------
echo "[3/9] Generating 4K wallpapers, sculpted icons, and Plymouth VFX sprites..."

python3 - "${R}" <<'PYEOF'
import math
import os
import shutil
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1] else Path("/")
WALL_DIR = ROOT / "usr/share/vyom/wallpapers"
ICON_DIR = ROOT / "usr/share/vyom/icons"
ASSET_DIR = ROOT / "usr/share/vyom/assets"
CUSTOM_DIR = ROOT / "usr/share/vyom/custom"
PLY_DIR = ROOT / "usr/share/plymouth/themes/vyom-bedrock"
SDDM_DIR = ROOT / "usr/share/sddm/themes/vyom-obsidian"


def load_font(size: int):
    for p in (
        "/usr/share/fonts/rsms-inter-fonts/Inter-Bold.otf",
        "/usr/share/fonts/rsms-inter-fonts/Inter-SemiBold.otf",
        "/usr/share/fonts/dejavu-sans-fonts/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ):
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def generate_alpine_wallpaper(path: Path, dark: bool = True, w: int = 3840, h: int = 2160):
    """Render a crisp, low-noise 4K Himalayan horizon wallpaper (dark or daybreak)."""
    # Render at 1920x1080 and Lanczos-upscale to 3840x2160 for fast clean builds
    rw, rh = 1920, 1080
    yy = np.linspace(0.0, 1.0, rh, dtype=np.float32)[:, None, None]
    xx = np.linspace(0.0, 1.0, rw, dtype=np.float32)[None, :, None]

    if dark:
        top = np.array([7, 10, 18], dtype=np.float32)
        mid = np.array([18, 26, 42], dtype=np.float32)
        hor = np.array([48, 39, 36], dtype=np.float32)
        sky = np.where(
            yy < 0.58,
            top + (mid - top) * (yy / 0.58),
            mid + (hor - mid) * ((yy - 0.58) / 0.42),
        )
        # Soft dawn-copper horizon glow right of center
        glow = np.exp(-(((xx - 0.72) / 0.34) ** 2 + ((yy - 0.62) / 0.16) ** 2))
        sky = sky + glow * np.array([92, 54, 24], dtype=np.float32)
    else:
        top = np.array([165, 198, 228], dtype=np.float32)
        mid = np.array([218, 232, 244], dtype=np.float32)
        hor = np.array([246, 236, 222], dtype=np.float32)
        sky = np.where(
            yy < 0.60,
            top + (mid - top) * (yy / 0.60),
            mid + (hor - mid) * ((yy - 0.60) / 0.40),
        )
        sky = np.broadcast_to(sky, (rh, rw, 3)).copy()

    img_arr = np.clip(sky, 0, 255).astype(np.uint8)
    img = Image.fromarray(img_arr, mode="RGB")
    draw = ImageDraw.Draw(img, "RGBA")

    # Subtle starfield on dark sky
    if dark:
        rng = np.random.default_rng(108)
        for _ in range(180):
            sx = int(rng.integers(0, rw))
            sy = int(rng.integers(0, int(rh * 0.52)))
            a = int(rng.integers(45, 165))
            r = 1 if rng.random() < 0.85 else 2
            draw.ellipse((sx - r, sy - r, sx + r, sy + r), fill=(235, 242, 255, a))

    # Layered Himalayan ridges
    ridges = [
        (0.68, 0.17, 1.3, 0.2, (24, 32, 48, 255) if dark else (150, 175, 198, 255)),
        (0.74, 0.14, 2.2, 1.7, (16, 21, 32, 255) if dark else (112, 138, 164, 255)),
        (0.82, 0.10, 3.1, 3.4, (10, 13, 20, 255) if dark else (78, 98, 122, 255)),
        (0.89, 0.06, 4.4, 5.1, (7, 9, 14, 255) if dark else (52, 68, 86, 255)),
    ]
    xs = np.linspace(0, 1, 240)
    for base_y, amp, freq, phase, col in ridges:
        pts = [(0, rh)]
        for x in xs:
            # Sharp alpine peaks
            peak = (
                abs(math.sin(x * math.pi * freq + phase)) * 0.55
                + abs(math.sin(x * math.pi * (freq * 2.1) + phase * 1.3)) * 0.30
                + math.exp(-((x - 0.50) / 0.13) ** 2) * 0.72
            )
            py = int((base_y - amp * peak) * rh)
            pts.append((int(x * rw), py))
        pts.append((rw, rh))
        draw.polygon(pts, fill=col)

    # Soft valley mist band
    mist = Image.new("RGBA", (rw, rh), (0, 0, 0, 0))
    md = ImageDraw.Draw(mist)
    mcol = (190, 205, 228, 28) if dark else (255, 255, 255, 58)
    md.ellipse((-200, int(rh * 0.72), rw + 200, int(rh * 0.96)), fill=mcol)
    mist = mist.filter(ImageFilter.GaussianBlur(42))
    img = Image.alpha_composite(img.convert("RGBA"), mist).convert("RGB")

    img = img.resize((w, h), Image.Resampling.LANCZOS)
    img.save(path, format="PNG", optimize=True)


def draw_vyom_emblem(size: int = 512, framed: bool = False) -> Image.Image:
    """Sculpted split solar-gold & lunar-silver V-Aperture Sovereign Emblem."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img, "RGBA")
    cx, cy = size / 2.0, size / 2.0
    s = size / 512.0

    if framed:
        pad = int(28 * s)
        d.rounded_rectangle(
            (pad, pad, size - pad, size - pad),
            radius=int(96 * s),
            fill=(14, 18, 28, 245),
            outline=(100, 116, 139, 175),
            width=max(2, int(8 * s)),
        )

    # Outer orbital halo ring
    r_out = 188 * s
    d.ellipse(
        (cx - r_out, cy - r_out, cx + r_out, cy + r_out),
        outline=(226, 169, 82, 115),
        width=max(2, int(4 * s)),
    )
    r_in = 160 * s
    d.ellipse(
        (cx - r_in, cy - r_in, cx + r_in, cy + r_in),
        outline=(147, 197, 253, 85),
        width=max(1, int(3 * s)),
    )

    # Left V blade (Solar Dawn-Copper / Shiva)
    left_blade = [
        (cx - 128 * s, cy - 118 * s),
        (cx - 72 * s, cy - 118 * s),
        (cx, cy + 78 * s),
        (cx, cy + 148 * s),
    ]
    d.polygon(left_blade, fill=(226, 169, 82, 255), outline=(255, 224, 160, 235))

    # Right V blade (Lunar Brushed Silver-Cyan / Shakti)
    right_blade = [
        (cx + 128 * s, cy - 118 * s),
        (cx + 72 * s, cy - 118 * s),
        (cx, cy + 78 * s),
        (cx, cy + 148 * s),
    ]
    d.polygon(right_blade, fill=(186, 214, 245, 255), outline=(240, 248, 255, 240))

    # Central Bindu diamond aperture
    b = 26 * s
    d.polygon(
        [(cx, cy - 26 * s - b), (cx + b * 0.72, cy - 26 * s), (cx, cy - 26 * s + b), (cx - b * 0.72, cy - 26 * s)],
        fill=(255, 246, 214, 255),
    )

    # Subtle glowing bloom around Bindu
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gb = 44 * s
    gd.ellipse((cx - gb, cy - 26 * s - gb, cx + gb, cy - 26 * s + gb), fill=(242, 194, 110, 150))
    glow = glow.filter(ImageFilter.GaussianBlur(max(2, int(18 * s))))
    return Image.alpha_composite(glow, img)


def draw_centered_text(draw_obj, xy, text, fill, font):
    """Center text safely across both TrueType and Pillow fallback bitmap fonts."""
    try:
        draw_obj.text(xy, text, fill=fill, font=font, anchor="mm")
    except ValueError:
        bbox = draw_obj.textbbox((0, 0), text, font=font)
        tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
        draw_obj.text((xy[0] - tw / 2, xy[1] - th / 2), text, fill=fill, font=font)


def draw_app_icon(path: Path, glyph: str, accent=(226, 169, 82, 255), size: int = 256):
    """Distinct machined obsidian-titanium squircle icon for each Stage 1 app."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img, "RGBA")
    pad = 16
    d.rounded_rectangle(
        (pad, pad, size - pad, size - pad),
        radius=52,
        fill=(15, 20, 31, 250),
        outline=(92, 108, 132, 200),
        width=6,
    )
    d.rounded_rectangle(
        (pad + 6, pad + 6, size - pad - 6, size - pad - 6),
        radius=46,
        outline=(accent[0], accent[1], accent[2], 90),
        width=2,
    )
    cx, cy = size // 2, size // 2
    lw = 10
    if glyph == "display":
        d.rounded_rectangle((cx - 64, cy - 48, cx + 64, cy + 28), radius=10, outline=accent, width=lw)
        d.line((cx - 28, cy + 52, cx + 28, cy + 52), fill=(220, 232, 248, 255), width=lw)
        d.line((cx, cy + 28, cx, cy + 52), fill=(220, 232, 248, 255), width=lw)
        fnt = load_font(34)
        draw_centered_text(d, (cx, cy - 10), "4K", (241, 245, 249, 255), fnt)
    elif glyph == "updater":
        d.arc((cx - 54, cy - 54, cx + 54, cy + 54), start=35, end=325, fill=accent, width=lw)
        d.polygon([(cx + 34, cy - 48), (cx + 62, cy - 44), (cx + 46, cy - 18)], fill=accent)
        d.ellipse((cx - 12, cy - 12, cx + 12, cy + 12), fill=(147, 197, 253, 255))
    elif glyph == "power":
        d.arc((cx - 50, cy - 46, cx + 50, cy + 54), start=-55, end=235, fill=accent, width=lw)
        d.line((cx, cy - 60, cx, cy - 4), fill=(241, 245, 249, 255), width=lw)
    elif glyph == "selftest":
        pts = [(cx, cy - 62), (cx + 54, cy - 36), (cx + 44, cy + 28), (cx, cy + 62), (cx - 44, cy + 28), (cx - 54, cy - 36)]
        d.polygon(pts, outline=accent, fill=(22, 34, 48, 220))
        d.line([(cx - 24, cy + 2), (cx - 6, cy + 22), (cx + 28, cy - 20)], fill=(16, 185, 129, 255), width=11)
    elif glyph == "hub":
        d.ellipse((cx - 56, cy - 56, cx + 56, cy + 56), outline=accent, width=lw)
        d.ellipse((cx - 26, cy - 26, cx + 26, cy + 26), outline=(147, 197, 253, 255), width=7)
        d.polygon([(cx, cy - 14), (cx + 12, cy), (cx, cy + 14), (cx - 12, cy)], fill=(255, 246, 214, 255))
        d.line((cx - 72, cy, cx - 44, cy), fill=(147, 197, 253, 220), width=6)
        d.line((cx + 44, cy, cx + 72, cy), fill=(147, 197, 253, 220), width=6)
    img.save(path, format="PNG")


# 1) Wallpapers (prefer user-supplied custom assets if present in custom/)
custom_dark = next((CUSTOM_DIR / n for n in ("32534.png", "32465.png", "midnight.png") if (CUSTOM_DIR / n).exists()), None)
custom_light = next((CUSTOM_DIR / n for n in ("32466.png", "daybreak.png") if (CUSTOM_DIR / n).exists()), None)
custom_hero = next((CUSTOM_DIR / n for n in ("32577.png", "32665.png", "32533.png", "emblem.png") if (CUSTOM_DIR / n).exists()), None)

if custom_dark:
    shutil.copy2(custom_dark, WALL_DIR / "vyom-midnight.png")
else:
    generate_alpine_wallpaper(WALL_DIR / "vyom-midnight.png", dark=True)

if custom_light:
    shutil.copy2(custom_light, WALL_DIR / "vyom-daybreak.png")
else:
    generate_alpine_wallpaper(WALL_DIR / "vyom-daybreak.png", dark=False)

# Darkened SDDM backdrop for crisp login contrast
sddm_bg = Image.open(WALL_DIR / "vyom-midnight.png").convert("RGB").resize((1920, 1080), Image.Resampling.LANCZOS)
dark_overlay = Image.new("RGBA", sddm_bg.size, (5, 7, 12, 115))
sddm_bg = Image.alpha_composite(sddm_bg.convert("RGBA"), dark_overlay).convert("RGB")
sddm_bg.save(SDDM_DIR / "background.png", format="PNG", optimize=True)

# 2) Master Emblem + Distinct App Icons
emblem_512 = draw_vyom_emblem(512, framed=False)
emblem_512.save(ASSET_DIR / "vyom-emblem.png", format="PNG")
emblem_512.resize((160, 160), Image.Resampling.LANCZOS).save(SDDM_DIR / "emblem.png", format="PNG")
draw_vyom_emblem(256, framed=True).save(ICON_DIR / "vyom-logo.png", format="PNG")

draw_app_icon(ICON_DIR / "vyom-display.png", "display", accent=(98, 200, 242, 255))
draw_app_icon(ICON_DIR / "vyom-updater.png", "updater", accent=(226, 169, 82, 255))
draw_app_icon(ICON_DIR / "vyom-power.png", "power", accent=(239, 128, 86, 255))
draw_app_icon(ICON_DIR / "vyom-selftest.png", "selftest", accent=(16, 185, 129, 255))
draw_app_icon(ICON_DIR / "vyom-hub.png", "hub", accent=(226, 169, 82, 255))

# 3) Plymouth 3D VFX Sprites
if custom_hero:
    hero = Image.open(custom_hero).convert("RGBA")
    hero.thumbnail((340, 340), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (340, 340), (0, 0, 0, 0))
    canvas.paste(hero, ((340 - hero.width) // 2, (340 - hero.height) // 2), hero)
    canvas.save(PLY_DIR / "emblem.png", format="PNG")
else:
    emblem_512.resize((320, 320), Image.Resampling.LANCZOS).save(PLY_DIR / "emblem.png", format="PNG")

# Jyotirlinga Pillar of Light sprite (vertical luminous beam)
pillar = Image.new("RGBA", (96, 720), (0, 0, 0, 0))
pd = ImageDraw.Draw(pillar)
pd.rectangle((45, 0, 51, 720), fill=(255, 244, 210, 255))
pd.rectangle((38, 0, 58, 720), fill=(226, 169, 82, 160))
pillar = pillar.filter(ImageFilter.GaussianBlur(10))
pd2 = ImageDraw.Draw(pillar)
pd2.rectangle((46, 0, 50, 720), fill=(255, 252, 238, 255))
pillar.save(PLY_DIR / "pillar.png", format="PNG")

# Golden Halo Ring (Startup)
halo = Image.new("RGBA", (420, 420), (0, 0, 0, 0))
hd = ImageDraw.Draw(halo)
hd.ellipse((28, 28, 392, 392), outline=(226, 169, 82, 220), width=7)
halo = halo.filter(ImageFilter.GaussianBlur(4))
halo.save(PLY_DIR / "halo_gold.png", format="PNG")

# Cyan Tandava Ring (Restart)
cring = Image.new("RGBA", (440, 440), (0, 0, 0, 0))
cd = ImageDraw.Draw(cring)
cd.arc((24, 24, 416, 416), start=0, end=140, fill=(78, 201, 230, 235), width=7)
cd.arc((24, 24, 416, 416), start=180, end=320, fill=(226, 169, 82, 235), width=7)
cring = cring.filter(ImageFilter.GaussianBlur(2))
cring.save(PLY_DIR / "ring_cyan.png", format="PNG")

# Quiet Bindu Star (Shutdown)
bindu = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
bd = ImageDraw.Draw(bindu)
bd.ellipse((32, 32, 96, 96), fill=(226, 169, 82, 180))
bindu = bindu.filter(ImageFilter.GaussianBlur(14))
bd2 = ImageDraw.Draw(bindu)
bd2.ellipse((56, 56, 72, 72), fill=(255, 250, 232, 255))
bindu.save(PLY_DIR / "bindu.png", format="PNG")

# Clean crisp wordmark sprites (zero Plymouth font-renderer dependency)
for fname, label in (
    ("wordmark_boot.png", "AWAKENING VYOM OS"),
    ("wordmark_restart.png", "REINITIALIZING VYOM CORE"),
    ("wordmark_shutdown.png", "ENTERING SAMADHI SLUMBER"),
):
    wm = Image.new("RGBA", (540, 48), (0, 0, 0, 0))
    wd = ImageDraw.Draw(wm)
    draw_centered_text(wd, (270, 24), label, (226, 194, 138, 230), load_font(20))
    wm.save(PLY_DIR / fname, format="PNG")

print("Assets, wallpapers, icons, and Plymouth sprites generated cleanly.")
PYEOF

# ------------------------------------------------------------------------------
# 4. BULLETPROOF PLYMOUTH 3D BOOT / RESTART / SHUTDOWN VFX
#    Strict if/else syntax (ZERO '? :' ternary bugs!) + dynamic re-centering
# ------------------------------------------------------------------------------
echo "[4/9] Installing Plymouth theme (vyom-bedrock)..."

cat > "${R}/usr/share/plymouth/themes/vyom-bedrock/vyom-bedrock.plymouth" <<'EOF'
[Plymouth Theme]
Name=Vyom OS Bedrock
Description=Vyom OS Stage 1 — Jyotirlinga Startup, Tandava Restart & Samadhi Shutdown
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/vyom-bedrock
ScriptFile=/usr/share/plymouth/themes/vyom-bedrock/vyom-bedrock.script
EOF

cat > "${R}/usr/share/plymouth/themes/vyom-bedrock/vyom-bedrock.script" <<'EOF'
// Vyom OS Stage 1 — Plymouth Animation Script
// Strictly valid Plymouth syntax: NO C-style ternary operators, dynamic centering

Window.SetBackgroundTopColor(0.02, 0.03, 0.05);
Window.SetBackgroundBottomColor(0.01, 0.02, 0.03);

mode = Plymouth.GetMode();
if (mode != "boot" && mode != "reboot" && mode != "shutdown") {
    mode = "boot";
}

img_pillar   = Image("pillar.png");
img_emblem   = Image("emblem.png");
img_halo     = Image("halo_gold.png");
img_cyan     = Image("ring_cyan.png");
img_bindu    = Image("bindu.png");

if (mode == "reboot") {
    img_wordmark = Image("wordmark_restart.png");
} else if (mode == "shutdown") {
    img_wordmark = Image("wordmark_shutdown.png");
} else {
    img_wordmark = Image("wordmark_boot.png");
}

sp_pillar   = Sprite(img_pillar);
sp_halo     = Sprite(img_halo);
sp_cyan     = Sprite(img_cyan);
sp_emblem   = Sprite(img_emblem);
sp_bindu    = Sprite(img_bindu);
sp_wordmark = Sprite(img_wordmark);

sp_pillar.SetZ(10);
sp_halo.SetZ(20);
sp_cyan.SetZ(25);
sp_emblem.SetZ(30);
sp_bindu.SetZ(35);
sp_wordmark.SetZ(40);

sp_pillar.SetOpacity(0.0);
sp_halo.SetOpacity(0.0);
sp_cyan.SetOpacity(0.0);
sp_emblem.SetOpacity(0.0);
sp_bindu.SetOpacity(0.0);
sp_wordmark.SetOpacity(0.0);

tick = 0;

fun center_sprite(sp, img, y_offset) {
    sw = Window.GetWidth();
    sh = Window.GetHeight();
    sp.SetX(Math.Int((sw - img.GetWidth()) / 2));
    sp.SetY(Math.Int((sh - img.GetHeight()) / 2) + y_offset);
}

fun refresh_callback() {
    tick = tick + 1;
    t = tick * 0.04;

    center_sprite(sp_pillar, img_pillar, 0);
    center_sprite(sp_emblem, img_emblem, -24);
    center_sprite(sp_bindu, img_bindu, -24);
    center_sprite(sp_wordmark, img_wordmark, 198);

    if (mode == "reboot") {
        rot_img = img_cyan.Rotate(t * 1.4);
        sp_cyan.SetImage(rot_img);
        center_sprite(sp_cyan, rot_img, -24);
        pulse = 0.65 + 0.30 * Math.Sin(t * 2.4);
        sp_cyan.SetOpacity(pulse);
        sp_emblem.SetOpacity(0.95);
        sp_wordmark.SetOpacity(0.85);
        sp_pillar.SetOpacity(0.0);
        sp_halo.SetOpacity(0.0);
        sp_bindu.SetOpacity(0.0);
    } else if (mode == "shutdown") {
        fade = 1.0 - (tick / 90.0);
        if (fade < 0.0) {
            fade = 0.0;
        }
        sp_emblem.SetOpacity(fade * 0.85);
        sp_wordmark.SetOpacity(fade * 0.85);
        b_op = 0.35 + 0.60 * Math.Sin(t * 1.5);
        if (b_op < 0.0) {
            b_op = 0.0;
        }
        sp_bindu.SetOpacity(b_op);
        sp_pillar.SetOpacity(0.0);
        sp_halo.SetOpacity(0.0);
        sp_cyan.SetOpacity(0.0);
    } else {
        // Cold boot: Jyotirlinga Pillar ignition -> Emblem Awakening
        if (tick < 35) {
            p_op = tick / 35.0;
            sp_pillar.SetOpacity(p_op);
            sp_emblem.SetOpacity(p_op * 0.55);
            sp_halo.SetOpacity(0.0);
            sp_wordmark.SetOpacity(p_op * 0.65);
        } else {
            p_fade = 1.0 - ((tick - 35) / 45.0);
            if (p_fade < 0.12) {
                p_fade = 0.12;
            }
            sp_pillar.SetOpacity(p_fade);
            sp_emblem.SetOpacity(1.0);
            h_rot = img_halo.Rotate(t * 0.35);
            sp_halo.SetImage(h_rot);
            center_sprite(sp_halo, h_rot, -24);
            h_op = 0.45 + 0.35 * Math.Sin(t * 1.6);
            sp_halo.SetOpacity(h_op);
            sp_wordmark.SetOpacity(0.92);
        }
        sp_cyan.SetOpacity(0.0);
        sp_bindu.SetOpacity(0.0);
    }
}

Plymouth.SetRefreshFunction(refresh_callback);

// Clean LUKS disk password prompt handler (if user enables disk encryption)
pass_prompt_sprite = Sprite();
pass_bullets_sprite = Sprite();

fun password_callback(prompt_text, bullets) {
    sw = Window.GetWidth();
    sh = Window.GetHeight();
    prompt_img = Image.Text(prompt_text, 0.92, 0.94, 0.97, 1.0, "Inter 13");
    pass_prompt_sprite.SetImage(prompt_img);
    pass_prompt_sprite.SetX(Math.Int((sw - prompt_img.GetWidth()) / 2));
    pass_prompt_sprite.SetY(Math.Int(sh * 0.78));
    pass_prompt_sprite.SetZ(60);

    dots = "";
    i = 0;
    while (i < bullets) {
        dots = dots + "*";
        i = i + 1;
    }
    bullet_img = Image.Text(dots, 0.89, 0.66, 0.32, 1.0, "Inter 16");
    pass_bullets_sprite.SetImage(bullet_img);
    pass_bullets_sprite.SetX(Math.Int((sw - bullet_img.GetWidth()) / 2));
    pass_bullets_sprite.SetY(Math.Int(sh * 0.83));
    pass_bullets_sprite.SetZ(60);
}

fun normal_callback() {
    pass_prompt_sprite.SetOpacity(0.0);
    pass_bullets_sprite.SetOpacity(0.0);
}

Plymouth.SetDisplayPasswordFunction(password_callback);
Plymouth.SetDisplayNormalFunction(normal_callback);
EOF

cat > "${R}/etc/plymouth/plymouthd.conf" <<'EOF'
[Daemon]
Theme=vyom-bedrock
ShowDelay=0
DeviceTimeout=8
EOF

if [ -z "${R}" ] && command -v plymouth-set-default-theme >/dev/null 2>&1; then
  plymouth-set-default-theme vyom-bedrock
fi

# ------------------------------------------------------------------------------
# 5. BULLETPROOF QT6 SDDM LOGIN CURTAIN (ZERO BREEZE FALLBACK)
# ------------------------------------------------------------------------------
echo "[5/9] Installing Qt6 SDDM Login Curtain (vyom-obsidian)..."

cat > "${R}/usr/share/sddm/themes/vyom-obsidian/metadata.desktop" <<'EOF'
[SddmGreeterTheme]
Name=Vyom Obsidian
Description=Vyom OS Stage 1 — Pure Qt6 Frosted Obsidian Login Curtain
Author=Vyom OS
License=MIT
Type=sddm-theme
Version=4.0.0
MainScript=Main.qml
ConfigFile=theme.conf
Theme-Id=vyom-obsidian
Theme-API=2.0
QtVersion=6
EOF

cat > "${R}/usr/share/sddm/themes/vyom-obsidian/theme.conf" <<'EOF'
[General]
background=background.png
emblem=emblem.png
EOF

cat > "${R}/usr/share/sddm/themes/vyom-obsidian/Main.qml" <<'EOF'
import QtQuick 2.15
import QtQuick.Layouts 1.15

Item {
    id: root
    width: 1920
    height: 1080

    property int currentUserIdx: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int currentSessionIdx: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorMessage: ""
    property bool loggingIn: false

    // Safe QAbstractListModel readers (never call undefined .get() on C++ models)
    ListView {
        id: userReader
        width: 1
        height: 1
        visible: false
        model: userModel
        currentIndex: root.currentUserIdx
        delegate: Item {
            property string loginName: model.name || ""
            property string displayName: (model.realName && model.realName.length > 0) ? model.realName : (model.name || "User")
        }
    }

    ListView {
        id: sessionReader
        width: 1
        height: 1
        visible: false
        model: sessionModel
        currentIndex: root.currentSessionIdx
        delegate: Item {
            property string sessionName: model.name || "Plasma (Wayland)"
        }
    }

    function activeUsername() {
        if (userReader.currentItem && userReader.currentItem.loginName.length > 0) {
            return userReader.currentItem.loginName
        }
        return userModel.lastUser || ""
    }

    function activeDisplayName() {
        if (userReader.currentItem && userReader.currentItem.displayName.length > 0) {
            return userReader.currentItem.displayName
        }
        return userModel.lastUser || "Vyom User"
    }

    function activeSessionName() {
        if (sessionReader.currentItem && sessionReader.currentItem.sessionName.length > 0) {
            return sessionReader.currentItem.sessionName
        }
        return "Plasma (Wayland)"
    }

    function attemptLogin() {
        if (root.loggingIn) return
        root.loggingIn = true
        root.errorMessage = ""
        sddm.login(activeUsername(), passwordInput.text, root.currentSessionIdx)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.loggingIn = false
            root.errorMessage = "Incorrect password — please try again."
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
        function onLoginSucceeded() {
            root.loggingIn = false
            root.errorMessage = ""
        }
    }

    // Full-bleed Himalayan Midnight backdrop
    Image {
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // Subtle atmospheric vignette
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#4405070C" }
            GradientStop { position: 0.5; color: "#2205070C" }
            GradientStop { position: 1.0; color: "#8805070C" }
        }
    }

    // Top live clock
    Column {
        anchors.top: parent.top
        anchors.topMargin: 54
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4

        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#F8FAFC"
            font.family: "Inter"
            font.pixelSize: 54
            font.weight: Font.Light
            text: Qt.formatTime(new Date(), "hh:mm")
        }
        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#B4C2D6"
            font.family: "Inter"
            font.pixelSize: 15
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            var now = new Date()
            clockText.text = Qt.formatTime(now, "hh:mm")
            dateText.text = Qt.formatDate(now, "dddd, MMMM d")
        }
    }

    // Center Frosted Obsidian Login Card
    Rectangle {
        id: loginCard
        width: 390
        height: 360
        radius: 16
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 26
        color: "#CC0B0F18"
        border.width: 1
        border.color: passwordInput.activeFocus ? "#CCE2A952" : "#5564748B"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 14

            Image {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 88
                Layout.preferredHeight: 88
                source: "emblem.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            // Clickable User Pill (cycles users cleanly if >1 user exists)
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredHeight: 34
                Layout.preferredWidth: userLabel.implicitWidth + 30
                radius: 17
                color: "#22FFFFFF"
                border.width: 1
                border.color: "#33E2A952"

                Text {
                    id: userLabel
                    anchors.centerIn: parent
                    text: root.activeDisplayName()
                    color: "#F8FAFC"
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (userModel.count > 1) {
                            root.currentUserIdx = (root.currentUserIdx + 1) % userModel.count
                        }
                        passwordInput.forceActiveFocus()
                    }
                }
            }

            // Frosted Password Capsule
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                radius: 10
                color: "#DD131926"
                border.width: 1
                border.color: passwordInput.activeFocus ? "#E2A952" : "#4464748B"

                TextInput {
                    id: passwordInput
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 48
                    verticalAlignment: TextInput.AlignVCenter
                    color: "#F8FAFC"
                    selectionColor: "#E2A952"
                    echoMode: TextInput.Password
                    font.family: "Inter"
                    font.pixelSize: 15
                    focus: true
                    Keys.onReturnPressed: root.attemptLogin()
                    Keys.onEnterPressed: root.attemptLogin()

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: root.loggingIn ? "Unlocking..." : "Enter password"
                        color: "#64748B"
                        font.family: "Inter"
                        font.pixelSize: 14
                        visible: passwordInput.text.length === 0
                    }
                }

                Rectangle {
                    width: 34
                    height: 34
                    radius: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#E2A952"

                    Text {
                        anchors.centerIn: parent
                        text: ">"
                        color: "#080B12"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.attemptLogin()
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.errorMessage
                color: "#F87171"
                font.family: "Inter"
                font.pixelSize: 12
                visible: root.errorMessage.length > 0
            }

            Item { Layout.fillHeight: true }

            // Session selector pill
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredHeight: 28
                Layout.preferredWidth: sessionText.implicitWidth + 24
                radius: 14
                color: "#18FFFFFF"
                border.width: 1
                border.color: "#3394A3B8"

                Text {
                    id: sessionText
                    anchors.centerIn: parent
                    text: root.activeSessionName()
                    color: "#CBD5E1"
                    font.family: "Inter"
                    font.pixelSize: 11
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (sessionModel.count > 1) {
                            root.currentSessionIdx = (root.currentSessionIdx + 1) % sessionModel.count
                        }
                    }
                }
            }
        }
    }

    // Bottom-Right Power Controls
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 28
        spacing: 12

        Repeater {
            model: [
                { label: "Sleep", action: "suspend" },
                { label: "Restart", action: "reboot" },
                { label: "Shut Down", action: "poweroff" }
            ]
            delegate: Rectangle {
                width: btnLabel.implicitWidth + 28
                height: 36
                radius: 18
                color: btnMa.containsMouse ? "#44E2A952" : "#AA0B0F18"
                border.width: 1
                border.color: btnMa.containsMouse ? "#E2A952" : "#4464748B"

                Text {
                    id: btnLabel
                    anchors.centerIn: parent
                    text: modelData.label
                    color: "#E2E8F0"
                    font.family: "Inter"
                    font.pixelSize: 12
                }

                MouseArea {
                    id: btnMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData.action === "suspend" && sddm.canSuspend) sddm.suspend()
                        else if (modelData.action === "reboot" && sddm.canReboot) sddm.reboot()
                        else if (modelData.action === "poweroff" && sddm.canPowerOff) sddm.powerOff()
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        passwordInput.forceActiveFocus()
    }
}
EOF

# High-precedence SDDM drop-in (sorts after Fedora's kde_settings.conf)
cat > "${R}/etc/sddm.conf.d/zz-vyom.conf" <<'EOF'
[Theme]
Current=vyom-obsidian
CursorTheme=Vyom-Obsidian-Cursor
CursorSize=24
Font=Inter,10,-1,5,50,0,0,0,0,0
EOF

# ------------------------------------------------------------------------------
# 6. NATIVE MULTI-DPI XCURSOR COMPILER (Vyom-Obsidian-Cursor)
#    Real spec-compliant Xcur binaries (24/32/48px) + 12-frame Orbital Spinner
# ------------------------------------------------------------------------------
echo "[6/9] Compiling native Vyom-Obsidian-Cursor Xcur binaries..."

cat > "${R}/usr/share/icons/Vyom-Obsidian-Cursor/index.theme" <<'EOF'
[Icon Theme]
Name=Vyom-Obsidian-Cursor
Comment=Vyom OS Hardware-Sculpted Matte Obsidian & Dawn Copper Cursor Suite
Inherits=breeze_cursors
EOF

python3 - "${R}" <<'PYEOF'
import math
import os
import struct
import sys
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1] else Path("/")
CUR_DIR = ROOT / "usr/share/icons/Vyom-Obsidian-Cursor/cursors"

XCUR_MAGIC = b"Xcur"
XCUR_HEADER_SIZE = 16
XCUR_VERSION = 0x00010000
XCUR_IMAGE_TYPE = 0xFFFD0002
XCUR_IMAGE_VERSION = 1


def write_xcur(path: Path, frames):
    """Write a real Xcursor binary file. frames = list of (PIL.Image RGBA, hx, hy, delay_ms)."""
    ntoc = len(frames)
    header_and_toc = XCUR_HEADER_SIZE + ntoc * 12
    chunks = []
    toc_entries = []
    offset = header_and_toc

    for img, hx, hy, delay in frames:
        rgba = img.convert("RGBA")
        w, h = rgba.size
        raw = rgba.tobytes()
        # Premultiplied ARGB stored as little-endian BGRA
        buf = bytearray(w * h * 4)
        for i in range(0, len(raw), 4):
            r, g, b, a = raw[i], raw[i + 1], raw[i + 2], raw[i + 3]
            if a == 0:
                buf[i:i + 4] = b"\x00\x00\x00\x00"
            else:
                buf[i] = (b * a) // 255
                buf[i + 1] = (g * a) // 255
                buf[i + 2] = (r * a) // 255
                buf[i + 3] = a
        chunk_hdr = struct.pack(
            "<IIIIIIIII",
            36, XCUR_IMAGE_TYPE, w, XCUR_IMAGE_VERSION, w, h, hx, hy, delay
        )
        toc_entries.append(struct.pack("<III", XCUR_IMAGE_TYPE, w, offset))
        chunk = chunk_hdr + bytes(buf)
        chunks.append(chunk)
        offset += len(chunk)

    with open(path, "wb") as f:
        f.write(struct.pack("<4sIII", XCUR_MAGIC, XCUR_HEADER_SIZE, XCUR_VERSION, ntoc))
        for entry in toc_entries:
            f.write(entry)
        for chunk in chunks:
            f.write(chunk)


def _down(img: Image.Image, sz: int) -> Image.Image:
    return img.resize((sz, sz), Image.Resampling.LANCZOS)


def render_pointer(sz: int):
    hi = 128
    img = Image.new("RGBA", (hi, hi), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    pts = [(12, 8), (12, 104), (38, 82), (54, 112), (68, 106), (52, 76), (84, 74)]
    d.polygon(pts, fill=(14, 18, 28, 252))
    d.line(pts + [pts[0]], fill=(226, 232, 240, 255), width=5)
    # Golden apex hotspot glint
    d.ellipse((6, 3, 24, 21), fill=(226, 169, 82, 255))
    s = sz / 32.0
    return _down(img, sz), max(1, int(round(3 * s))), max(1, int(round(2 * s)))


def render_hand(sz: int):
    hi = 128
    img = Image.new("RGBA", (hi, hi), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Palm + pointing finger at 128px supersampled resolution (zero float-rounding bugs)
    d.rounded_rectangle((32, 48, 96, 108), radius=16, fill=(14, 18, 28, 252), outline=(226, 232, 240, 255), width=5)
    d.rounded_rectangle((40, 12, 62, 68), radius=10, fill=(14, 18, 28, 252), outline=(226, 169, 82, 255), width=5)
    d.ellipse((45, 16, 57, 28), fill=(226, 169, 82, 255))
    s = sz / 32.0
    return _down(img, sz), max(1, int(round(12.5 * s))), max(1, int(round(3 * s)))


def render_ibeam(sz: int):
    hi = 128
    img = Image.new("RGBA", (hi, hi), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = hi // 2
    d.line((c, 16, c, hi - 16), fill=(241, 245, 249, 255), width=8)
    d.line((c - 22, 16, c + 22, 16), fill=(226, 169, 82, 255), width=8)
    d.line((c - 22, hi - 16, c + 22, hi - 16), fill=(226, 169, 82, 255), width=8)
    return _down(img, sz), sz // 2, sz // 2


def render_crosshair(sz: int):
    hi = 128
    img = Image.new("RGBA", (hi, hi), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = hi // 2
    r = 42
    d.ellipse((c - r, c - r, c + r, c + r), outline=(226, 232, 240, 240), width=6)
    d.line((10, c, hi - 10, c), fill=(226, 232, 240, 225), width=5)
    d.line((c, 10, c, hi - 10), fill=(226, 232, 240, 225), width=5)
    d.ellipse((c - 9, c - 9, c + 9, c + 9), fill=(226, 169, 82, 255))
    return _down(img, sz), sz // 2, sz // 2


def render_orbital_wait(sz: int, frame_idx: int, total: int = 12):
    hi = 128
    img = Image.new("RGBA", (hi, hi), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = hi // 2
    r = 46
    a0 = int((frame_idx / total) * 360)
    d.arc((c - r, c - r, c + r, c + r), start=a0, end=a0 + 135, fill=(226, 169, 82, 255), width=11)
    d.arc((c - r, c - r, c + r, c + r), start=a0 + 180, end=a0 + 305, fill=(147, 197, 253, 245), width=11)
    d.ellipse((c - 8, c - 8, c + 8, c + 8), fill=(248, 250, 252, 255))
    return _down(img, sz), sz // 2, sz // 2


def render_resize(sz: int, angle_deg: int):
    hi = 128
    img = Image.new("RGBA", (hi, hi), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = hi // 2
    rad = math.radians(angle_deg)
    dx, dy = int(round(math.cos(rad) * 44)), int(round(math.sin(rad) * 44))
    d.line((c - dx, c - dy, c + dx, c + dy), fill=(226, 169, 82, 255), width=9)
    d.ellipse((c - dx - 11, c - dy - 11, c - dx + 11, c - dy + 11), fill=(241, 245, 249, 255))
    d.ellipse((c + dx - 11, c + dy - 11, c + dx + 11, c + dy + 11), fill=(241, 245, 249, 255))
    return _down(img, sz), sz // 2, sz // 2


SIZES = (24, 32, 48)
static_specs = {
    "default": render_pointer,
    "pointer": render_hand,
    "text": render_ibeam,
    "crosshair": render_crosshair,
    "size_hor": lambda s: render_resize(s, 0),
    "size_ver": lambda s: render_resize(s, 90),
    "size_fdiag": lambda s: render_resize(s, 45),
    "size_bdiag": lambda s: render_resize(s, 135),
}

for name, fn in static_specs.items():
    frames = []
    for sz in SIZES:
        im, hx, hy = fn(sz)
        frames.append((im, hx, hy, 50))
    write_xcur(CUR_DIR / name, frames)

# 12-frame animated orbital spinner across all 3 DPI sizes
wait_frames = []
for sz in SIZES:
    for i in range(12):
        im, hx, hy = render_orbital_wait(sz, i, 12)
        wait_frames.append((im, hx, hy, 65))
write_xcur(CUR_DIR / "wait", wait_frames)

# Standard Wayland/X11 cursor aliases
aliases = {
    "default": ["left_ptr", "arrow", "top_left_arrow"],
    "pointer": ["hand1", "hand2", "pointing_hand"],
    "text": ["xterm", "ibeam"],
    "crosshair": ["cross", "tcross", "move", "fleur", "grab", "grabbing"],
    "wait": ["watch", "progress", "left_ptr_watch", "half-busy"],
    "size_hor": ["ew-resize", "col-resize", "sb_h_double_arrow"],
    "size_ver": ["ns-resize", "row-resize", "sb_v_double_arrow"],
    "size_fdiag": ["nwse-resize"],
    "size_bdiag": ["nesw-resize"],
}
for target, links in aliases.items():
    for lk in links:
        lp = CUR_DIR / lk
        if lp.exists() or lp.is_symlink():
            lp.unlink()
        os.symlink(target, lp)

print("Compiled Vyom-Obsidian-Cursor binaries + aliases cleanly.")
PYEOF

# ------------------------------------------------------------------------------
# 7. 48 KHZ NADA BRAHMA SYSTEM AUDIO PACK + PIPEWIRE PLAYER
# ------------------------------------------------------------------------------
echo "[7/9] Synthesizing 9 48 kHz stereo Nada Brahma WAV files..."

python3 - "${R}" <<'PYEOF'
import math
import sys
import wave
from pathlib import Path
import numpy as np

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1] else Path("/")
OUT = ROOT / "usr/share/sounds/vyom-nada"
SR = 48000


def write_wav(name: str, stereo: np.ndarray):
    # Remove DC offset, apply tiny edge fade, normalize safely to -10 dBFS
    stereo = stereo.astype(np.float64)
    stereo -= np.mean(stereo, axis=0, keepdims=True)
    peak = np.max(np.abs(stereo))
    if peak > 1e-9:
        stereo = stereo * (0.316 / peak)
    fade = min(240, stereo.shape[0] // 8)
    if fade > 0:
        ramp = np.linspace(0.0, 1.0, fade)[:, None]
        stereo[:fade] *= ramp
        stereo[-fade:] *= ramp[::-1]
    pcm = np.clip(stereo * 32767.0, -32767, 32767).astype(np.int16)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())


def tvec(dur: float):
    return np.linspace(0.0, dur, int(SR * dur), endpoint=False)


# 1. Pranava Awakening (1.8s — 136.1 Hz Om + 204.15 Hz Rudra Veena open fifth)
t = tvec(1.8)
env = (1.0 - np.exp(-t * 4.5)) * np.exp(-t * 1.45)
sig_l = env * (0.55 * np.sin(2 * np.pi * 136.1 * t) + 0.30 * np.sin(2 * np.pi * 204.15 * t) + 0.15 * np.sin(2 * np.pi * 272.2 * t))
sig_r = env * (0.55 * np.sin(2 * np.pi * 136.4 * t) + 0.30 * np.sin(2 * np.pi * 204.15 * t) + 0.15 * np.sin(2 * np.pi * 408.3 * t))
write_wav("pranava_awakening", np.stack([sig_l, sig_r], axis=1))

# 2. Shakti Bloom (1.1s — Desktop Ready Triad)
t = tvec(1.1)
env = (1.0 - np.exp(-t * 9.0)) * np.exp(-t * 2.4)
s = env * (0.5 * np.sin(2 * np.pi * 272.2 * t) + 0.32 * np.sin(2 * np.pi * 408.3 * t) + 0.18 * np.sin(2 * np.pi * 544.4 * t))
write_wav("shakti_bloom", np.stack([s, s * 0.96], axis=1))

# 3. Damaru Micro-Tap (55ms — Organic double-pulse toggle click)
t = tvec(0.055)
e1 = np.exp(-t * 130.0)
e2 = np.where(t > 0.022, np.exp(-(t - 0.022) * 145.0), 0.0)
s = e1 * np.sin(2 * np.pi * 310.0 * t) + 0.65 * e2 * np.sin(2 * np.pi * 420.0 * t)
write_wav("damaru_tap", np.stack([s, s], axis=1))

# 4. Ganga Jal Drop (240ms — Serene waterdrop notification)
t = tvec(0.24)
freq = 520.0 + 380.0 * (1.0 - np.exp(-t * 22.0))
phase = 2 * np.pi * np.cumsum(freq) / SR
s = np.exp(-t * 14.0) * np.sin(phase)
write_wav("ganga_drop", np.stack([s, s * 0.95], axis=1))

# 5. Rudra Bronze Pulse (1.5s — Deep protective Kavach gong)
t = tvec(1.5)
env = (1.0 - np.exp(-t * 25.0)) * np.exp(-t * 1.9)
s = env * (0.60 * np.sin(2 * np.pi * 110.0 * t) + 0.25 * np.sin(2 * np.pi * 264.0 * t) + 0.15 * np.sin(2 * np.pi * 412.0 * t))
write_wav("rudra_bronze", np.stack([s, s * np.cos(2 * np.pi * 0.7 * t * 0.2)], axis=1))

# 6. Shankha Breath (160ms — Soft filtered air swell)
t = tvec(0.16)
rng = np.random.default_rng(7)
noise = rng.normal(0.0, 1.0, len(t))
# Gentle low-pass smoothing
kernel = np.ones(40) / 40.0
smooth = np.convolve(noise, kernel, mode="same")
env = np.sin(np.pi * t / 0.16) ** 2
s = env * (0.65 * smooth + 0.35 * np.sin(2 * np.pi * 340.0 * t))
write_wav("shankha_breath", np.stack([s, s * 0.92], axis=1))

# 7. Bindu Seal (320ms — Inward vault lock chime)
t = tvec(0.32)
env = np.exp(-t * 10.5)
s = env * (0.55 * np.sin(2 * np.pi * 408.3 * t) + 0.45 * np.sin(2 * np.pi * 612.4 * t))
write_wav("bindu_seal", np.stack([s, s], axis=1))

# 8. Samadhi Dissolution (2.2s — Descending meditative shutdown)
t = tvec(2.2)
env = (1.0 - np.exp(-t * 5.0)) * np.exp(-t * 1.35)
freq = 204.15 - 68.05 * (t / 2.2)
phase = 2 * np.pi * np.cumsum(freq) / SR
s = env * (0.65 * np.sin(phase) + 0.35 * np.sin(2 * np.pi * 136.1 * t))
write_wav("samadhi_dissolution", np.stack([s, s * 0.97], axis=1))

# 9. Ceramic Micro-Click (35ms — Quiet UI detent)
t = tvec(0.035)
s = np.exp(-t * 190.0) * np.sin(2 * np.pi * 680.0 * t)
write_wav("click_soft", np.stack([s, s], axis=1))

print("Synthesized all 9 48 kHz Nada Brahma WAV files cleanly.")
PYEOF

cat > "${R}/usr/bin/vyom-sound" <<'EOF'
#!/usr/bin/env python3
"""Play a Vyom Nada Brahma 48 kHz WAV event cleanly through PipeWire."""
import sys
sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import play_sound

if __name__ == "__main__":
    ev = sys.argv[1] if len(sys.argv) > 1 else "click_soft"
    play_sound(ev, non_blocking=False)
EOF
chmod 755 "${R}/usr/bin/vyom-sound"

# ------------------------------------------------------------------------------
# 8. STAGE 1 NATIVE APPS (Display 4K Studio, Root-Safe Atomic Updater, Power)
#    Every app explicitly sets setDesktopFileName() -> ZERO orange W icons!
# ------------------------------------------------------------------------------
echo "[8/9] Installing Stage 1 PySide6 apps, KDE color scheme, and first-boot init..."

# Quiet-luxury Obsidian + Brushed Titanium + Dawn Copper Plasma 6 Color Scheme
cat > "${R}/usr/share/color-schemes/VyomObsidian.colors" <<'EOF'
[ColorEffects:Disabled]
Color=56,56,56
ColorAmount=0
ColorEffect=0
ContrastAmount=0.65
ContrastEffect=1
IntensityAmount=0.1
IntensityEffect=2

[Colors:Button]
BackgroundAlternate=28,35,49
BackgroundNormal=23,29,43
DecorationFocus=226,169,82
DecorationHover=147,197,253
ForegroundActive=226,169,82
ForegroundInactive=148,163,184
ForegroundLink=147,197,253
ForegroundNegative=239,68,68
ForegroundNeutral=226,169,82
ForegroundNormal=241,245,249
ForegroundPositive=16,185,129

[Colors:Selection]
BackgroundAlternate=180,130,60
BackgroundNormal=226,169,82
DecorationFocus=226,169,82
DecorationHover=226,169,82
ForegroundActive=8,11,18
ForegroundInactive=8,11,18
ForegroundNormal=8,11,18

[Colors:View]
BackgroundAlternate=17,22,34
BackgroundNormal=11,15,24
DecorationFocus=226,169,82
DecorationHover=147,197,253
ForegroundActive=226,169,82
ForegroundInactive=148,163,184
ForegroundLink=147,197,253
ForegroundNegative=239,68,68
ForegroundNeutral=226,169,82
ForegroundNormal=241,245,249
ForegroundPositive=16,185,129

[Colors:Window]
BackgroundAlternate=17,22,34
BackgroundNormal=8,11,18
DecorationFocus=226,169,82
DecorationHover=147,197,253
ForegroundActive=226,169,82
ForegroundInactive=148,163,184
ForegroundLink=147,197,253
ForegroundNegative=239,68,68
ForegroundNeutral=226,169,82
ForegroundNormal=241,245,249
ForegroundPositive=16,185,129

[General]
ColorScheme=VyomObsidian
Name=Vyom Obsidian

[WM]
activeBackground=11,15,24
activeBlend=226,169,82
activeForeground=241,245,249
inactiveBackground=8,11,18
inactiveBlend=71,85,105
inactiveForeground=148,163,184
EOF

# --- APP 1: Vyom Display & 4K Studio (/usr/bin/vyom-display) ---
cat > "${R}/usr/bin/vyom-display" <<'EOF'
#!/usr/bin/env python3
"""Vyom OS Stage 1 — 4K Display & Scaling Studio (bounded layout, zero overflow)."""
import json
import shutil
import subprocess
import sys

sys.path.insert(0, "/usr/lib/vyom")
from PySide6.QtCore import Qt
from PySide6.QtWidgets import (
    QApplication,
    QComboBox,
    QFrame,
    QHBoxLayout,
    QLabel,
    QMainWindow,
    QPushButton,
    QScrollArea,
    QVBoxLayout,
    QWidget,
)
from vyom_common import OBSIDIAN_QSS, VYOM_VERSION, bind_wayland_identity, play_sound


def detect_outputs():
    """Query kscreen-doctor -j cleanly; never crash if running inside headless/VM."""
    tool = shutil.which("kscreen-doctor")
    if not tool:
        return [("Primary Display", "3840x2400", 1.5, ["3840x2400", "1920x1200", "1920x1080"])]
    try:
        out = subprocess.check_output([tool, "-j"], text=True, stderr=subprocess.DEVNULL, timeout=4)
        data = json.loads(out)
        results = []
        for o in data.get("outputs", []):
            if not o.get("connected", True):
                continue
            name = o.get("name", "Display")
            scale = float(o.get("scale", 1.0))
            modes = []
            cur_mode = ""
            cur_id = o.get("currentModeId")
            for m in o.get("modes", []):
                sz = m.get("size", {})
                w, h = sz.get("width", 0), sz.get("height", 0)
                if w and h:
                    label = f"{w}x{h}"
                    if label not in modes:
                        modes.append(label)
                    if m.get("id") == cur_id:
                        cur_mode = label
            for preset in ("3840x2400", "1920x1200", "1920x1080"):
                if preset not in modes:
                    modes.append(preset)
            results.append((name, cur_mode or modes[0], scale, modes[:14]))
        if results:
            return results
    except Exception:
        pass
    return [("eDP-1", "1920x1080", 1.0, ["3840x2400", "1920x1200", "1920x1080"])]


class DisplayStudio(QMainWindow):
    def __init__(self):
        super().__init__()
        self.setWindowTitle(f"Vyom Display & 4K Studio — v{VYOM_VERSION}")
        self.resize(640, 520)
        self.setMinimumSize(520, 440)
        self.outputs = detect_outputs()

        scroll = QScrollArea()
        scroll.setWidgetResizable(True)
        root = QWidget()
        layout = QVBoxLayout(root)
        layout.setContentsMargins(22, 20, 22, 20)
        layout.setSpacing(14)

        title = QLabel("Display & 4K Scaling Studio")
        title.setObjectName("Title")
        sub = QLabel("Native Wayland display geometry, HiDPI scaling presets, and acoustic controls.")
        sub.setObjectName("Subtitle")
        sub.setWordWrap(True)
        layout.addWidget(title)
        layout.addWidget(sub)

        # Output selector card
        card1 = QFrame()
        card1.setObjectName("Card")
        c1 = QVBoxLayout(card1)
        c1.setContentsMargins(16, 14, 16, 14)
        c1.setSpacing(10)

        h1 = QLabel("ACTIVE MONITOR & RESOLUTION")
        h1.setObjectName("SectionHeader")
        c1.addWidget(h1)

        row_out = QHBoxLayout()
        row_out.addWidget(QLabel("Output:"))
        self.out_combo = QComboBox()
        for name, cur_m, sc, _ in self.outputs:
            self.out_combo.addItem(f"{name}  ({cur_m} @ {int(round(sc * 100))}%)", name)
        row_out.addWidget(self.out_combo, 1)
        c1.addLayout(row_out)

        row_preset = QHBoxLayout()
        for label, res in (
            ("4K Native (3840x2400)", "3840x2400"),
            ("Crisp 16:10 (1920x1200)", "1920x1200"),
            ("Standard (1920x1080)", "1920x1080"),
        ):
            btn = QPushButton(label)
            btn.clicked.connect(lambda _=False, r=res: self.apply_resolution(r))
            row_preset.addWidget(btn)
        c1.addLayout(row_preset)
        layout.addWidget(card1)

        # Scale presets card
        card2 = QFrame()
        card2.setObjectName("Card")
        c2 = QVBoxLayout(card2)
        c2.setContentsMargins(16, 14, 16, 14)
        c2.setSpacing(10)

        h2 = QLabel("HIDPI FRACTIONAL SCALING")
        h2.setObjectName("SectionHeader")
        c2.addWidget(h2)

        row_scale = QHBoxLayout()
        for pct, val in (("100%", "1"), ("125%", "1.25"), ("150%", "1.5"), ("200% (4K)", "2")):
            btn = QPushButton(pct)
            if pct == "150%":
                btn.setObjectName("Primary")
            btn.clicked.connect(lambda _=False, v=val, p=pct: self.apply_scale(v, p))
            row_scale.addWidget(btn)
        c2.addLayout(row_scale)
        layout.addWidget(card2)

        # Acoustic mode card
        card3 = QFrame()
        card3.setObjectName("Card")
        c3 = QVBoxLayout(card3)
        c3.setContentsMargins(16, 14, 16, 14)
        c3.setSpacing(10)

        h3 = QLabel("NADA BRAHMA ACOUSTIC PROFILE")
        h3.setObjectName("SectionHeader")
        c3.addWidget(h3)

        row_snd = QHBoxLayout()
        for label, key in (("Full Cosmos", "full"), ("Quiet Ritual", "quiet"), ("Mauna (Silent)", "mauna")):
            btn = QPushButton(label)
            btn.clicked.connect(lambda _=False, k=key, l=label: self.set_sound_mode(k, l))
            row_snd.addWidget(btn)
        c3.addLayout(row_snd)
        layout.addWidget(card3)

        self.status_lbl = QLabel("Ready — select any preset to apply live via Wayland kscreen-doctor.")
        self.status_lbl.setObjectName("Subtitle")
        self.status_lbl.setWordWrap(True)
        layout.addWidget(self.status_lbl)
        layout.addStretch(1)

        scroll.setWidget(root)
        self.setCentralWidget(scroll)

    def current_output_name(self) -> str:
        return str(self.out_combo.currentData() or "eDP-1")

    def apply_resolution(self, res: str):
        play_sound("damaru_tap")
        tool = shutil.which("kscreen-doctor")
        if not tool:
            self.status_lbl.setText(f"Preview only: kscreen-doctor not found for {res}.")
            return
        out = self.current_output_name()
        r = subprocess.run([tool, f"output.{out}.mode.{res}@60"], capture_output=True, text=True, check=False)
        if r.returncode != 0:
            r = subprocess.run([tool, f"output.{out}.mode.{res}"], capture_output=True, text=True, check=False)
        if r.returncode == 0:
            self.status_lbl.setText(f"Applied {res} on {out}.")
        else:
            self.status_lbl.setText(f"Monitor {out} did not advertise {res} (kept current safe mode).")

    def apply_scale(self, val: str, pct: str):
        play_sound("damaru_tap")
        tool = shutil.which("kscreen-doctor")
        if not tool:
            self.status_lbl.setText(f"Preview only: scale {pct}.")
            return
        out = self.current_output_name()
        r = subprocess.run([tool, f"output.{out}.scale.{val}"], capture_output=True, text=True, check=False)
        if r.returncode == 0:
            self.status_lbl.setText(f"Applied {pct} scaling on {out}.")
        else:
            self.status_lbl.setText(f"Could not apply {pct}: {r.stderr.strip() or 'unsupported'}")

    def set_sound_mode(self, key: str, label: str):
        from vyom_common import SOUND_MODE_FILE, USER_CONFIG_DIR
        USER_CONFIG_DIR.mkdir(parents=True, exist_ok=True)
        SOUND_MODE_FILE.write_text(key + "\n", encoding="utf-8")
        if key != "mauna":
            play_sound("ganga_drop")
        self.status_lbl.setText(f"Acoustic profile switched to {label}.")


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    bind_wayland_identity(app, "vyom-display", "vyom-display")
    w = DisplayStudio()
    w.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
EOF
chmod 755 "${R}/usr/bin/vyom-display"

# --- APP 2: Root-Safe Atomic Updater & Self-Test Console (/usr/bin/vyom-updater) ---
cat > "${R}/usr/bin/vyom-updater" <<'EOF'
#!/usr/bin/env python3
"""Vyom OS Stage 1 — Root-Safe Atomic Update, Rollback & Live Diagnostics."""
import shutil
import sys

sys.path.insert(0, "/usr/lib/vyom")
from PySide6.QtCore import QProcess
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QHBoxLayout,
    QLabel,
    QMainWindow,
    QPlainTextEdit,
    QPushButton,
    QVBoxLayout,
    QWidget,
)
from vyom_common import OBSIDIAN_QSS, VYOM_EDITION, VYOM_VERSION, bind_wayland_identity, play_sound


class AtomicUpdater(QMainWindow):
    def __init__(self):
        super().__init__()
        self.setWindowTitle(f"Vyom Atomic Update — v{VYOM_VERSION}")
        self.resize(720, 520)
        self.setMinimumSize(560, 420)
        self.proc = None

        root = QWidget()
        layout = QVBoxLayout(root)
        layout.setContentsMargins(22, 20, 22, 20)
        layout.setSpacing(12)

        title = QLabel("Vyom Atomic Update & Rollback")
        title.setObjectName("Title")
        sub = QLabel(f"Running {VYOM_EDITION} ({VYOM_VERSION}) • Signed Fedora Kinoite OCI Bedrock")
        sub.setObjectName("Subtitle")
        layout.addWidget(title)
        layout.addWidget(sub)

        bar = QFrame()
        bar.setObjectName("Card")
        bh = QHBoxLayout(bar)
        bh.setContentsMargins(14, 12, 14, 12)
        bh.setSpacing(10)

        self.btn_status = QPushButton("Check Image Status")
        self.btn_upgrade = QPushButton("Stage Atomic Update")
        self.btn_upgrade.setObjectName("Primary")
        self.btn_rollback = QPushButton("Rollback Previous")
        self.btn_rollback.setObjectName("Danger")
        self.btn_test = QPushButton("Run Self-Test")

        self.btn_status.clicked.connect(lambda: self.run_cmd(["pkexec", "bootc", "status"]))
        self.btn_upgrade.clicked.connect(lambda: self.run_cmd(["pkexec", "bootc", "upgrade"]))
        self.btn_rollback.clicked.connect(lambda: self.run_cmd(["pkexec", "bootc", "rollback"]))
        self.btn_test.clicked.connect(lambda: self.run_cmd(["/usr/bin/vyom-selftest"]))

        for b in (self.btn_status, self.btn_upgrade, self.btn_rollback, self.btn_test):
            bh.addWidget(b)
        layout.addWidget(bar)

        self.console = QPlainTextEdit()
        self.console.setReadOnly(True)
        self.console.setPlainText(
            "Vyom Atomic Update ready.\n"
            "• No root prompt is triggered until you click an action above.\n"
            "• Click 'Run Self-Test' to verify all Stage 1 subsystems right now.\n"
            "• Click 'Stage Atomic Update' to pull the latest signed GitHub build cleanly.\n"
        )
        layout.addWidget(self.console, 1)

        self.setCentralWidget(root)

    def set_busy(self, busy: bool):
        for b in (self.btn_status, self.btn_upgrade, self.btn_rollback, self.btn_test):
            b.setEnabled(not busy)

    def run_cmd(self, argv):
        play_sound("damaru_tap")
        if not shutil.which(argv[0]):
            self.console.appendPlainText(f"\n[ERROR] Command not found: {argv[0]}")
            return
        self.console.clear()
        self.console.appendPlainText(f"$ {' '.join(argv)}\n")
        self.set_busy(True)

        self.proc = QProcess(self)
        self.proc.setProcessChannelMode(QProcess.MergedChannels)
        self.proc.readyReadStandardOutput.connect(self._on_output)
        self.proc.finished.connect(self._on_finished)
        self.proc.start(argv[0], argv[1:])

    def _on_output(self):
        if self.proc:
            data = bytes(self.proc.readAllStandardOutput()).decode("utf-8", errors="replace")
            self.console.insertPlainText(data)
            self.console.ensureCursorVisible()

    def _on_finished(self, exit_code, _status):
        self.set_busy(False)
        if exit_code == 0:
            self.console.appendPlainText("\n[OK] Completed cleanly (exit code 0).")
            play_sound("ganga_drop")
        else:
            self.console.appendPlainText(f"\n[EXIT {exit_code}] Cancelled or returned non-zero status.")


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    bind_wayland_identity(app, "vyom-updater", "vyom-updater")
    w = AtomicUpdater()
    w.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
EOF
chmod 755 "${R}/usr/bin/vyom-updater"

# --- APP 3: Samadhi Power Curtain (/usr/bin/vyom-power) ---
cat > "${R}/usr/bin/vyom-power" <<'EOF'
#!/usr/bin/env python3
"""Vyom OS Stage 1 — Samadhi Power Curtain (Lock, Sleep, Restart, Shut Down)."""
import subprocess
import sys

sys.path.insert(0, "/usr/lib/vyom")
from PySide6.QtCore import Qt
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QHBoxLayout,
    QLabel,
    QPushButton,
    QVBoxLayout,
    QWidget,
)
from vyom_common import OBSIDIAN_QSS, bind_wayland_identity, play_sound


class PowerCurtain(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Power Curtain")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint)
        self.setAttribute(Qt.WA_TranslucentBackground, False)
        self.setStyleSheet(
            OBSIDIAN_QSS
            + "QWidget { background-color: #080B12; }"
            + "QPushButton#ActionCard { min-width: 140px; min-height: 92px; font-size: 11pt; border-radius: 12px; }"
        )

        outer = QVBoxLayout(self)
        outer.setAlignment(Qt.AlignCenter)
        outer.setSpacing(24)

        title = QLabel("VYOM OS • SESSION CONTROL")
        title.setObjectName("SectionHeader")
        title.setAlignment(Qt.AlignCenter)
        outer.addWidget(title)

        card = QFrame()
        card.setObjectName("Card")
        row = QHBoxLayout(card)
        row.setContentsMargins(24, 24, 24, 24)
        row.setSpacing(16)

        actions = [
            ("Lock Screen", ["loginctl", "lock-session"], "bindu_seal"),
            ("Sleep", ["systemctl", "suspend"], "shankha_breath"),
            ("Restart", ["systemctl", "reboot"], "damaru_tap"),
            ("Shut Down", ["systemctl", "poweroff"], "samadhi_dissolution"),
        ]
        for label, cmd, snd in actions:
            btn = QPushButton(label)
            btn.setObjectName("ActionCard")
            btn.clicked.connect(lambda _=False, c=cmd, s=snd: self.trigger(c, s))
            row.addWidget(btn)

        outer.addWidget(card)

        cancel = QPushButton("Cancel  (Esc)")
        cancel.setFixedWidth(180)
        cancel.clicked.connect(self.close)
        outer.addWidget(cancel, alignment=Qt.AlignCenter)

    def keyPressEvent(self, event):
        if event.key() == Qt.Key_Escape:
            self.close()
        else:
            super().keyPressEvent(event)

    def trigger(self, cmd, snd):
        play_sound(snd, non_blocking=False)
        subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.close()


def main():
    app = QApplication(sys.argv)
    bind_wayland_identity(app, "vyom-power", "vyom-power")
    w = PowerCurtain()
    w.showFullScreen()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
EOF
chmod 755 "${R}/usr/bin/vyom-power"

# Desktop Launchers (verified by vyom-selftest!)
cat > "${R}/usr/share/applications/vyom-display.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Vyom Display & 4K Studio
Comment=Configure native 4K resolution, fractional scaling, and Nada Brahma audio mode
Exec=/usr/bin/vyom-display
Icon=/usr/share/vyom/icons/vyom-display.png
Categories=Settings;System;
Terminal=false
StartupWMClass=vyom-display
EOF

cat > "${R}/usr/share/applications/vyom-updater.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Vyom Atomic Update
Comment=Check status, stage signed bootc updates, roll back, and run self-tests
Exec=/usr/bin/vyom-updater
Icon=/usr/share/vyom/icons/vyom-updater.png
Categories=System;Settings;
Terminal=false
StartupWMClass=vyom-updater
EOF

cat > "${R}/usr/share/applications/vyom-power.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Vyom Power Curtain
Comment=Lock, Sleep, Restart, or Shut Down Vyom OS cleanly
Exec=/usr/bin/vyom-power
Icon=/usr/share/vyom/icons/vyom-power.png
Categories=System;
Terminal=false
StartupWMClass=vyom-power
EOF

# One-Time First-Boot Desktop Initializer (NEVER restarts plasmashell on regular logins!)
cat > "${R}/usr/libexec/vyom-firstboot" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

STAMP_DIR="${HOME}/.config/vyom"
STAMP_FILE="${STAMP_DIR}/stage2_v410.done"
mkdir -p "${STAMP_DIR}"

if [ -f "${STAMP_FILE}" ]; then
  # Regular login: zero plasmashell restart, zero black blink — just soft greeting chime
  /usr/bin/vyom-sound shakti_bloom >/dev/null 2>&1 &
  exit 0
fi

# Clean stale v3.2.0 desktop shortcuts & icon caches safely once on upgrade
mkdir -p "${HOME}/vyom-old-backup"
for oldf in "Chameleon Studio.desktop" "Data Fabric.desktop" "Kavach Shield.desktop" "Pocket Sandbox.desktop"; do
  if [ -f "${HOME}/Desktop/${oldf}" ]; then
    mv "${HOME}/Desktop/${oldf}" "${HOME}/vyom-old-backup/" 2>/dev/null || true
  fi
done
rm -rf "${HOME}/.cache/icon-cache.kcache" "${HOME}/.cache/ksycoca6"* 2>/dev/null || true

# One-time clean Plasma 6 defaults (dark obsidian panels + crisp icons + Ctrl+Space Hub shortcut)
if command -v kwriteconfig6 >/dev/null 2>&1; then
  kwriteconfig6 --file ksplashrc --group KSplash --key Engine "none" || true
  kwriteconfig6 --file ksplashrc --group KSplash --key Theme "None" || true
  kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme "Vyom-Obsidian-Cursor" || true
  kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize "24" || true
  kwriteconfig6 --file kdeglobals --group General --key font "Inter,10,-1,5,400,0,0,0,0,0" || true
  kwriteconfig6 --file kdeglobals --group Icons --key Theme "breeze-dark" || true
  kwriteconfig6 --file kwinrc --group Windows --key BorderlessMaximizedWindows "false" || true
  kwriteconfig6 --file kglobalshortcutsrc --group "services" --group "vyom-hub.desktop" --key "_launch" "Ctrl+Space" || true
fi

if command -v plasma-apply-desktoptheme >/dev/null 2>&1; then
  plasma-apply-desktoptheme breeze-dark || true
fi

if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
  plasma-apply-colorscheme VyomObsidian || true
fi

if command -v plasma-apply-cursortheme >/dev/null 2>&1; then
  plasma-apply-cursortheme Vyom-Obsidian-Cursor || true
fi

if command -v plasma-apply-wallpaperimage >/dev/null 2>&1 && [ -f /usr/share/vyom/wallpapers/vyom-midnight.png ]; then
  plasma-apply-wallpaperimage /usr/share/vyom/wallpapers/vyom-midnight.png || true
fi

if command -v kbuildsycoca6 >/dev/null 2>&1; then
  kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
fi

echo "stage2_v410_initialized" > "${STAMP_FILE}"
/usr/bin/vyom-sound pranava_awakening >/dev/null 2>&1 &
EOF
chmod 755 "${R}/usr/libexec/vyom-firstboot"

cat > "${R}/etc/xdg/autostart/vyom-firstboot.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Vyom Stage 1 First-Boot Initializer
Exec=/usr/libexec/vyom-firstboot
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
NoDisplay=true
EOF

# ------------------------------------------------------------------------------
# 9. STAGE 2 — REAL LINUX BACKENDS, SMART STASH DAEMON & UNIFIED COMMAND HUB
# ------------------------------------------------------------------------------
echo "[9/10] Installing Stage 2 Unified Command Hub, backends, and clipboard stash..."

cat > "${R}/usr/lib/vyom/vyom_backends.py" <<'EOF'
"""
Vyom OS Stage 2 — Real Linux System Backends for the Unified Command Hub.
Zero mock data: wires directly to PipeWire (wpctl), NetworkManager (nmcli),
Bluetooth (bluetoothctl), Power Profiles (powerprofilesctl), KDE NightLight,
psutil telemetry, KDE Connect (kdeconnect-cli), and Wayland clipboard (wl-copy).
"""
import ast
import json
import math
import operator
import os
import re
import shlex
import shutil
import subprocess
import time
from pathlib import Path
from typing import Dict, List, Optional, Tuple

try:
    import psutil
except ImportError:
    psutil = None

STASH_DIR = Path.home() / ".config" / "vyom"
STASH_FILE = STASH_DIR / "stash.json"
MAX_CLIPS = 30
MAX_DROPS = 16


_BIN_OPS = {
    ast.Add: operator.add,
    ast.Sub: operator.sub,
    ast.Mult: operator.mul,
    ast.Div: operator.truediv,
    ast.FloorDiv: operator.floordiv,
    ast.Mod: operator.mod,
    ast.Pow: operator.pow,
}
_UNARY_OPS = {
    ast.UAdd: operator.pos,
    ast.USub: operator.neg,
}
_SAFE_FUNCS = {
    "sqrt": math.sqrt,
    "abs": abs,
    "round": round,
    "sin": math.sin,
    "cos": math.cos,
    "tan": math.tan,
    "log": math.log10,
    "ln": math.log,
    "pow": pow,
    "pi": math.pi,
    "e": math.e,
}


def _eval_ast(node):
    if isinstance(node, ast.Expression):
        return _eval_ast(node.body)
    if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
        return float(node.value)
    if isinstance(node, ast.Name) and node.id in ("pi", "e"):
        return float(_SAFE_FUNCS[node.id])
    if isinstance(node, ast.BinOp) and type(node.op) in _BIN_OPS:
        left = _eval_ast(node.left)
        right = _eval_ast(node.right)
        if isinstance(node.op, ast.Pow) and abs(right) > 1000:
            raise ValueError("Exponent too large")
        return _BIN_OPS[type(node.op)](left, right)
    if isinstance(node, ast.UnaryOp) and type(node.op) in _UNARY_OPS:
        return _UNARY_OPS[type(node.op)](_eval_ast(node.operand))
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
        fn = _SAFE_FUNCS.get(node.func.id)
        if callable(fn) and len(node.args) <= 2 and not node.keywords:
            args = [_eval_ast(a) for a in node.args]
            return float(fn(*args))
    raise ValueError("Unsupported math expression")


def eval_safe_math(expr: str) -> Optional[str]:
    """Evaluate a user math expression safely (strip leading '=' if present)."""
    cleaned = expr.strip()
    if cleaned.startswith("="):
        cleaned = cleaned[1:].strip()
    if not cleaned or len(cleaned) > 120:
        return None
    cleaned = cleaned.replace("^", "**")
    try:
        tree = ast.parse(cleaned, mode="eval")
        val = _eval_ast(tree)
        if math.isnan(val) or math.isinf(val):
            return None
        if abs(val - round(val)) < 1e-9 and abs(val) < 1e15:
            return str(int(round(val)))
        return f"{val:.6g}"
    except Exception:
        return None


def _run(cmd: List[str], timeout: float = 2.0) -> Tuple[int, str]:
    if not cmd or not shutil.which(cmd[0]):
        return 127, ""
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, check=False)
        return r.returncode, (r.stdout or "").strip()
    except Exception:
        return 1, ""


def get_volume() -> Tuple[int, bool]:
    rc, out = _run(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])
    if rc == 0 and "Volume:" in out:
        m = re.search(r"Volume:\s*([0-9.]+)", out)
        if m:
            pct = max(0, min(100, int(round(float(m.group(1)) * 100))))
            return pct, ("[MUTED]" in out)
    rc, out = _run(["pactl", "get-sink-volume", "@DEFAULT_SINK@"])
    if rc == 0:
        m = re.search(r"(\d+)%", out)
        if m:
            return max(0, min(100, int(m.group(1)))), False
    return 70, False


def set_volume(pct: int) -> None:
    pct = max(0, min(100, int(pct)))
    if shutil.which("wpctl"):
        _run(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "0"])
        _run(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{pct / 100.0:.2f}"])
    elif shutil.which("pactl"):
        _run(["pactl", "set-sink-volume", "@DEFAULT_SINK@", f"{pct}%"])


def toggle_mute() -> None:
    if shutil.which("wpctl"):
        _run(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
    elif shutil.which("pactl"):
        _run(["pactl", "set-sink-mute", "@DEFAULT_SINK@", "toggle"])


def _find_backlight_dir() -> Optional[Path]:
    bl_root = Path("/sys/class/backlight")
    if bl_root.exists():
        for d in sorted(bl_root.iterdir()):
            if (d / "brightness").exists() and (d / "max_brightness").exists():
                return d
    return None


def get_brightness() -> Tuple[int, bool]:
    if shutil.which("qdbus6"):
        rc1, cur = _run([
            "qdbus6", "org.kde.Solid.PowerManagement",
            "/org/kde/Solid/PowerManagement/Actions/BrightnessControl",
            "org.kde.Solid.PowerManagement.Actions.BrightnessControl.brightness",
        ])
        rc2, mx = _run([
            "qdbus6", "org.kde.Solid.PowerManagement",
            "/org/kde/Solid/PowerManagement/Actions/BrightnessControl",
            "org.kde.Solid.PowerManagement.Actions.BrightnessControl.brightnessMax",
        ])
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
    return 80, False


def set_brightness(pct: int) -> bool:
    pct = max(5, min(100, int(pct)))
    if shutil.which("qdbus6"):
        rc2, mx = _run([
            "qdbus6", "org.kde.Solid.PowerManagement",
            "/org/kde/Solid/PowerManagement/Actions/BrightnessControl",
            "org.kde.Solid.PowerManagement.Actions.BrightnessControl.brightnessMax",
        ])
        if rc2 == 0 and mx.isdigit() and int(mx) > 0:
            target = max(1, int(round(int(mx) * pct / 100.0)))
            rc, _ = _run([
                "qdbus6", "org.kde.Solid.PowerManagement",
                "/org/kde/Solid/PowerManagement/Actions/BrightnessControl",
                "org.kde.Solid.PowerManagement.Actions.BrightnessControl.setBrightness",
                str(target),
            ])
            if rc == 0:
                return True
    if shutil.which("brightnessctl"):
        rc, _ = _run(["brightnessctl", "set", f"{pct}%"])
        return rc == 0
    return False


def get_warmth() -> int:
    rc, out = _run(["kreadconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "NightTemperature"])
    if rc == 0 and out.isdigit():
        return max(3400, min(6500, int(out)))
    return 4500


def set_warmth(kelvin: int) -> None:
    kelvin = max(3400, min(6500, int(kelvin)))
    active = "true" if kelvin < 6400 else "false"
    if shutil.which("kwriteconfig6"):
        _run(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "Active", active])
        _run(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "Mode", "Constant"])
        _run(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "NightTemperature", str(kelvin)])
    if shutil.which("qdbus6"):
        _run(["qdbus6", "org.kde.KWin", "/KWin", "org.kde.KWin.reconfigure"])


def get_wifi_state() -> Tuple[bool, str]:
    rc, out = _run(["nmcli", "radio", "wifi"])
    enabled = (rc == 0 and out.strip().lower() == "enabled")
    ssid = "Connected" if enabled else "Off"
    if enabled:
        rc2, out2 = _run(["nmcli", "-t", "-f", "ACTIVE,SSID", "dev", "wifi"])
        if rc2 == 0:
            for line in out2.splitlines():
                if line.startswith("yes:"):
                    s = line.split(":", 1)[1].strip()
                    if s:
                        ssid = s
                        break
    return enabled, ssid


def toggle_wifi() -> bool:
    en, _ = get_wifi_state()
    _run(["nmcli", "radio", "wifi", "off" if en else "on"])
    return not en


def get_bt_state() -> bool:
    rc, out = _run(["bluetoothctl", "show"])
    return rc == 0 and "Powered: yes" in out


def toggle_bt() -> bool:
    en = get_bt_state()
    _run(["bluetoothctl", "power", "off" if en else "on"])
    return not en


def get_dnd_state() -> bool:
    if shutil.which("qdbus6"):
        rc, out = _run([
            "qdbus6", "org.freedesktop.Notifications", "/org/freedesktop/Notifications",
            "org.freedesktop.DBus.Properties.Get", "org.kde.NotificationManager", "inhibited",
        ])
        return rc == 0 and out.strip().lower() == "true"
    return False


def toggle_dnd() -> bool:
    cur = get_dnd_state()
    if shutil.which("kwriteconfig6"):
        until = "" if cur else "2099-01-01T00:00:00"
        _run(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until", until])
    return not cur


def get_power_profile() -> str:
    rc, out = _run(["powerprofilesctl", "get"])
    if rc == 0 and out in ("power-saver", "balanced", "performance"):
        return out
    return "balanced"


def set_power_profile(profile: str) -> bool:
    if profile not in ("power-saver", "balanced", "performance"):
        return False
    rc, _ = _run(["powerprofilesctl", "set", profile])
    return rc == 0


_LAST_NET = None


def get_telemetry() -> Dict[str, object]:
    global _LAST_NET
    if psutil is None:
        return {
            "cpu": 0.0, "ram_pct": 0.0, "ram_used": 0.0, "ram_total": 0.0,
            "temp_c": None, "bat_pct": None, "bat_plug": False,
            "down_kb": 0.0, "up_kb": 0.0,
        }
    cpu = psutil.cpu_percent(interval=None)
    vm = psutil.virtual_memory()
    ram_used = vm.used / (1024 ** 3)
    ram_total = vm.total / (1024 ** 3)

    temp_c = None
    try:
        temps = psutil.sensors_temperatures()
        for key in ("coretemp", "k10temp", "zenpower", "acpitz"):
            if key in temps and temps[key]:
                temp_c = round(temps[key][0].current, 1)
                break
    except Exception:
        pass

    bat_pct = None
    bat_plug = False
    try:
        bat = psutil.sensors_battery()
        if bat is not None:
            bat_pct = int(round(bat.percent))
            bat_plug = bool(bat.power_plugged)
    except Exception:
        pass

    net_down_kb = 0.0
    net_up_kb = 0.0
    now = time.monotonic()
    io = psutil.net_io_counters()
    if _LAST_NET is not None:
        dt = max(0.1, now - _LAST_NET[0])
        net_down_kb = max(0.0, (io.bytes_recv - _LAST_NET[1]) / 1024.0 / dt)
        net_up_kb = max(0.0, (io.bytes_sent - _LAST_NET[2]) / 1024.0 / dt)
    _LAST_NET = (now, io.bytes_recv, io.bytes_sent)

    return {
        "cpu": round(cpu, 1),
        "ram_pct": round(vm.percent, 1),
        "ram_used": round(ram_used, 1),
        "ram_total": round(ram_total, 1),
        "temp_c": temp_c,
        "bat_pct": bat_pct,
        "bat_plug": bat_plug,
        "down_kb": round(net_down_kb, 1),
        "up_kb": round(net_up_kb, 1),
    }


def get_phone_status() -> Dict[str, object]:
    if not shutil.which("kdeconnect-cli"):
        return {"available": False, "paired": False, "name": "Not Installed", "id": "", "battery": None}
    rc, out = _run(["kdeconnect-cli", "-a", "--id-name-only"])
    if rc == 0 and out:
        line = out.splitlines()[0].strip()
        parts = line.split(" ", 1)
        dev_id = parts[0].strip()
        dev_name = parts[1].strip() if len(parts) > 1 else "Android Phone"
        bat = None
        if shutil.which("qdbus6"):
            rc_b, b_out = _run([
                "qdbus6", "org.kde.kdeconnect",
                f"/modules/kdeconnect/devices/{dev_id}/battery",
                "org.kde.kdeconnect.device.battery.charge",
            ])
            if rc_b == 0 and b_out.lstrip("-").isdigit() and int(b_out) >= 0:
                bat = int(b_out)
        return {"available": True, "paired": True, "name": dev_name, "id": dev_id, "battery": bat}
    return {"available": True, "paired": False, "name": "No phone paired", "id": "", "battery": None}


def phone_ring(dev_id: str) -> bool:
    if not dev_id:
        return False
    rc, _ = _run(["kdeconnect-cli", "-d", dev_id, "--ring"])
    return rc == 0


def phone_send_clipboard(dev_id: str) -> bool:
    if not dev_id:
        return False
    rc, _ = _run(["kdeconnect-cli", "-d", dev_id, "--send-clipboard"])
    return rc == 0


def phone_beam_file(dev_id: str, file_path: str) -> bool:
    if not dev_id or not file_path or not os.path.exists(file_path):
        return False
    rc, _ = _run(["kdeconnect-cli", "-d", dev_id, "--share", file_path])
    return rc == 0


def load_stash(path: Path = STASH_FILE) -> Dict[str, List[dict]]:
    try:
        if path.exists():
            data = json.loads(path.read_text(encoding="utf-8"))
            if isinstance(data, dict):
                return {
                    "clips": list(data.get("clips", []))[:MAX_CLIPS],
                    "drops": list(data.get("drops", []))[:MAX_DROPS],
                }
    except Exception:
        pass
    return {"clips": [], "drops": []}


def save_stash(data: Dict[str, List[dict]], path: Path = STASH_FILE) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")
    tmp.replace(path)


def add_clip(text: str, path: Path = STASH_FILE) -> Dict[str, List[dict]]:
    clean = text.strip()
    if not clean:
        return load_stash(path)
    data = load_stash(path)
    pinned = [c for c in data["clips"] if c.get("pinned")]
    others = [c for c in data["clips"] if not c.get("pinned") and c.get("text") != clean]
    if not any(c.get("text") == clean for c in pinned):
        others.insert(0, {"text": clean[:4000], "ts": int(time.time()), "pinned": False})
    data["clips"] = (pinned + others)[:MAX_CLIPS]
    save_stash(data, path)
    return data


def add_drop_file(file_path: str, path: Path = STASH_FILE) -> Dict[str, List[dict]]:
    fp = os.path.abspath(file_path)
    if not os.path.exists(fp):
        return load_stash(path)
    data = load_stash(path)
    drops = [d for d in data["drops"] if d.get("path") != fp]
    drops.insert(0, {"path": fp, "name": os.path.basename(fp), "ts": int(time.time())})
    data["drops"] = drops[:MAX_DROPS]
    save_stash(data, path)
    return data


def copy_to_wayland_clipboard(text: str) -> bool:
    if shutil.which("wl-copy"):
        try:
            subprocess.Popen(
                ["wl-copy"],
                stdin=subprocess.PIPE,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            ).communicate(input=text.encode("utf-8"), timeout=1.5)
            return True
        except Exception:
            pass
    return False


PINNED_APP_IDS = [
    "vyom-display",
    "vyom-updater",
    "vyom-power",
    "org.kde.dolphin",
    "org.kde.konsole",
    "org.mozilla.firefox",
    "firefox",
    "systemsettings",
    "org.kde.kate",
    "org.kde.spectacle",
    "org.kde.kcalc",
]


def scan_installed_apps(extra_dirs: Optional[List[Path]] = None) -> List[Dict[str, str]]:
    dirs = extra_dirs or [
        Path("/usr/share/applications"),
        Path("/var/lib/flatpak/exports/share/applications"),
        Path.home() / ".local/share/applications",
    ]
    seen = set()
    apps = []
    for d in dirs:
        if not d.exists():
            continue
        for df in sorted(d.glob("*.desktop")):
            app_id = df.stem
            if app_id in seen or app_id == "vyom-hub":
                continue
            try:
                txt = df.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            if re.search(r"^NoDisplay\s*=\s*true", txt, re.M | re.I):
                continue
            if re.search(r"^Hidden\s*=\s*true", txt, re.M | re.I):
                continue
            m_name = re.search(r"^Name=(.+)$", txt, re.M)
            m_exec = re.search(r"^Exec=(.+)$", txt, re.M)
            m_icon = re.search(r"^Icon=(.+)$", txt, re.M)
            m_comm = re.search(r"^Comment=(.+)$", txt, re.M)
            if not (m_name and m_exec):
                continue
            seen.add(app_id)
            apps.append({
                "id": app_id,
                "name": m_name.group(1).strip(),
                "exec": m_exec.group(1).strip(),
                "icon": m_icon.group(1).strip() if m_icon else "",
                "comment": m_comm.group(1).strip() if m_comm else "",
                "pinned": app_id in PINNED_APP_IDS,
            })
    apps.sort(key=lambda a: (0 if a["pinned"] else 1, a["name"].lower()))
    return apps


def launch_desktop_app(app_entry: Dict[str, str]) -> bool:
    app_id = app_entry.get("id", "")
    if app_id and shutil.which("gtk-launch"):
        try:
            subprocess.Popen(
                ["gtk-launch", app_id],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                start_new_session=True,
            )
            return True
        except Exception:
            pass
    raw_exec = app_entry.get("exec", "")
    if raw_exec:
        cleaned = re.sub(r"%[fFuUdDnNickvm]", "", raw_exec).strip()
        try:
            argv = shlex.split(cleaned)
            if argv:
                subprocess.Popen(
                    argv,
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                    start_new_session=True,
                )
                return True
        except Exception:
            pass
    return False


def get_recent_files(limit: int = 12) -> List[Dict[str, str]]:
    candidates = []
    for folder in ("Documents", "Downloads", "Desktop", "Pictures"):
        p = Path.home() / folder
        if not p.exists():
            continue
        try:
            for item in p.iterdir():
                if item.is_file() and not item.name.startswith("."):
                    candidates.append((item.stat().st_mtime, item))
        except OSError:
            continue
    candidates.sort(key=lambda x: x[0], reverse=True)
    return [{"name": it.name, "path": str(it), "folder": it.parent.name} for _, it in candidates[:limit]]


def parse_directive(query: str) -> Optional[Tuple[str, str]]:
    q = query.strip()
    if not q.startswith(">"):
        return None
    body = q[1:].strip().lower()
    if not body:
        return ("help", "Commands: > display | update | power | terminal | files | sound full/quiet/mauna | profile quiet/balanced/performance")
    parts = body.split()
    cmd = parts[0]
    arg = parts[1] if len(parts) > 1 else ""
    mapping = {
        "display": ("exec", "/usr/bin/vyom-display"),
        "4k": ("exec", "/usr/bin/vyom-display"),
        "update": ("exec", "/usr/bin/vyom-updater"),
        "updater": ("exec", "/usr/bin/vyom-updater"),
        "selftest": ("exec", "/usr/bin/vyom-updater"),
        "power": ("exec", "/usr/bin/vyom-power"),
        "terminal": ("exec", "konsole"),
        "term": ("exec", "konsole"),
        "files": ("exec", "dolphin"),
        "wifi": ("toggle", "wifi"),
        "bluetooth": ("toggle", "bt"),
        "bt": ("toggle", "bt"),
        "dnd": ("toggle", "dnd"),
        "lock": ("sys", "lock"),
        "reboot": ("sys", "reboot"),
        "shutdown": ("sys", "shutdown"),
    }
    if cmd in mapping:
        return mapping[cmd]
    if cmd == "sound" and arg in ("full", "quiet", "mauna"):
        return ("sound_mode", arg)
    if cmd == "profile" and arg in ("quiet", "power-saver", "balanced", "performance"):
        return ("power_profile", "power-saver" if arg == "quiet" else arg)
    return ("unknown", f"Unknown directive: > {body}")
EOF

cat > "${R}/usr/bin/vyom-stash-daemon" <<'EOF'
#!/usr/bin/env python3
"""Vyom OS Stage 2 — Lightweight Wayland Smart Clipboard Stash Daemon."""
import shutil
import subprocess
import sys
import time

sys.path.insert(0, "/usr/lib/vyom")
from vyom_backends import add_clip


def poll_clipboard():
    last_text = ""
    while True:
        try:
            if shutil.which("wl-paste"):
                r = subprocess.run(
                    ["wl-paste", "--no-newline"],
                    capture_output=True,
                    text=True,
                    timeout=1.0,
                    check=False,
                )
                if r.returncode == 0:
                    txt = (r.stdout or "").strip()
                    if txt and txt != last_text and len(txt) <= 4000:
                        last_text = txt
                        add_clip(txt)
        except Exception:
            pass
        time.sleep(2.0)


if __name__ == "__main__":
    poll_clipboard()
EOF
chmod 755 "${R}/usr/bin/vyom-stash-daemon"

cat > "${R}/usr/bin/vyom-hub" <<'EOF'
#!/usr/bin/env python3
"""Vyom OS Stage 2 — The Unified Command Hub."""
import os
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, "/usr/lib/vyom")
from PySide6.QtCore import Qt, QTimer, Signal
from PySide6.QtGui import QIcon, QKeySequence, QShortcut
from PySide6.QtNetwork import QLocalServer, QLocalSocket
from PySide6.QtWidgets import (
    QApplication,
    QFileDialog,
    QFrame,
    QGridLayout,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QPushButton,
    QScrollArea,
    QSlider,
    QVBoxLayout,
    QWidget,
)
from vyom_backends import (
    add_drop_file,
    copy_to_wayland_clipboard,
    eval_safe_math,
    get_brightness,
    get_bt_state,
    get_dnd_state,
    get_phone_status,
    get_power_profile,
    get_recent_files,
    get_telemetry,
    get_volume,
    get_warmth,
    get_wifi_state,
    launch_desktop_app,
    load_stash,
    parse_directive,
    phone_beam_file,
    phone_ring,
    phone_send_clipboard,
    scan_installed_apps,
    set_brightness,
    set_power_profile,
    set_volume,
    set_warmth,
    toggle_bt,
    toggle_dnd,
    toggle_wifi,
)
from vyom_common import (
    OBSIDIAN_QSS,
    SOUND_MODE_FILE,
    USER_CONFIG_DIR,
    VYOM_VERSION,
    bind_wayland_identity,
    get_sound_mode,
    play_sound,
)

SOCKET_NAME = f"vyom-hub-ipc-{os.getuid()}"

HUB_QSS = OBSIDIAN_QSS + """
QWidget#HubRoot {
    background-color: #090C14;
    border: 1px solid #C89B54;
    border-radius: 16px;
}
QLineEdit#UniversalInput {
    background-color: #121724;
    color: #F8FAFC;
    border: 1px solid #3B4963;
    border-radius: 10px;
    padding: 10px 14px;
    font-size: 11.5pt;
}
QLineEdit#UniversalInput:focus {
    border: 1px solid #E2A952;
}
QFrame#SubCard {
    background-color: #101521;
    border: 1px solid #263044;
    border-radius: 12px;
}
QPushButton#TabBtn {
    background: transparent;
    border: 1px solid transparent;
    border-radius: 7px;
    padding: 5px 12px;
    color: #94A3B8;
    font-weight: 600;
}
QPushButton#TabBtn[active="true"] {
    background-color: #1B2335;
    border-color: #E2A952;
    color: #F8FAFC;
}
QPushButton#AppTile {
    background-color: #151C2B;
    border: 1px solid #243046;
    border-radius: 9px;
    padding: 8px 10px;
    text-align: left;
    font-size: 9.2pt;
    color: #E2E8F0;
}
QPushButton#AppTile:hover {
    border-color: #E2A952;
    background-color: #1D273B;
}
QPushButton#Rocker {
    background-color: #151B28;
    border: 1px solid #2B364C;
    border-radius: 8px;
    padding: 7px 8px;
    font-size: 8.8pt;
    color: #CBD5E1;
}
QPushButton#Rocker[on="true"] {
    background-color: #262018;
    border-color: #E2A952;
    color: #FDE68A;
}
QPushButton#ProfilePill {
    background-color: #141A26;
    border: 1px solid #273247;
    border-radius: 6px;
    padding: 5px 6px;
    font-size: 8.3pt;
    color: #94A3B8;
}
QPushButton#ProfilePill[active="true"] {
    background-color: #1A2838;
    border-color: #62C8F2;
    color: #E0F2FE;
}
QPushButton#ClipChip {
    background-color: #151C2B;
    border: 1px solid #2A354B;
    border-radius: 8px;
    padding: 6px 10px;
    font-size: 8.6pt;
    color: #CBD5E1;
    max-width: 210px;
}
QPushButton#ClipChip:hover {
    border-color: #62C8F2;
    color: #FFFFFF;
}
QSlider::groove:vertical {
    background: #1C2436;
    width: 8px;
    border-radius: 4px;
}
QSlider::add-page:vertical {
    background: #E2A952;
    border-radius: 4px;
}
QSlider::sub-page:vertical {
    background: #1C2436;
    border-radius: 4px;
}
QSlider::handle:vertical {
    background: #F8FAFC;
    border: 2px solid #E2A952;
    height: 16px;
    width: 16px;
    margin: 0 -5px;
    border-radius: 8px;
}
QLabel#MetricVal {
    font-size: 13pt;
    font-weight: 700;
    color: #F8FAFC;
    background: transparent;
}
QLabel#MetricKey {
    font-size: 7.8pt;
    color: #94A3B8;
    letter-spacing: 0.6px;
    background: transparent;
}
QFrame#DropZone {
    background-color: #0D121D;
    border: 1px dashed #475569;
    border-radius: 10px;
}
"""


class DropShelfStrip(QFrame):
    fileDropped = Signal(str)

    def __init__(self):
        super().__init__()
        self.setObjectName("DropZone")
        self.setAcceptDrops(True)

    def dragEnterEvent(self, event):
        if event.mimeData().hasUrls():
            event.acceptProposedAction()

    def dropEvent(self, event):
        for url in event.mimeData().urls():
            if url.isLocalFile():
                self.fileDropped.emit(url.toLocalFile())
        event.acceptProposedAction()


class UnifiedCommandHub(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle(f"Vyom Unified Command Hub — v{VYOM_VERSION}")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool)
        self.setObjectName("HubRoot")
        self.setStyleSheet(HUB_QSS)

        self.apps = scan_installed_apps()
        self.active_tab = "pinned"
        self.phone_info = {"available": False, "paired": False, "name": "", "id": "", "battery": None}
        self._suppress_slider_events = False

        self._build_ui()
        self._fit_to_screen()

        self.telemetry_timer = QTimer(self)
        self.telemetry_timer.setInterval(1500)
        self.telemetry_timer.timeout.connect(self.refresh_telemetry)

        QShortcut(QKeySequence("Escape"), self, activated=self.dismiss)

    def _fit_to_screen(self):
        scr = QApplication.primaryScreen()
        if scr:
            geo = scr.availableGeometry()
            w = min(980, max(760, int(geo.width() * 0.72)))
            h = min(650, max(540, int(geo.height() * 0.78)))
            self.resize(w, h)
            self.move(geo.x() + (geo.width() - w) // 2, geo.y() + (geo.height() - h) // 2)
        else:
            self.resize(940, 620)

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(18, 16, 18, 16)
        outer.setSpacing(12)

        top = QHBoxLayout()
        top.setSpacing(10)

        self.search_input = QLineEdit()
        self.search_input.setObjectName("UniversalInput")
        self.search_input.setPlaceholderText("Search apps, type math (=3840*2400), or run directives (> display, > power, > sound mauna)...")
        self.search_input.textChanged.connect(self.on_search_changed)
        self.search_input.returnPressed.connect(self.on_search_enter)
        top.addWidget(self.search_input, 1)

        self.btn_sound_mode = QPushButton("Audio: Full")
        self.btn_sound_mode.clicked.connect(self.cycle_sound_mode)
        top.addWidget(self.btn_sound_mode)

        btn_power = QPushButton("Power")
        btn_power.setObjectName("Danger")
        btn_power.clicked.connect(self.open_power_curtain)
        top.addWidget(btn_power)

        btn_close = QPushButton("Esc")
        btn_close.setFixedWidth(54)
        btn_close.clicked.connect(self.dismiss)
        top.addWidget(btn_close)
        outer.addLayout(top)

        self.instant_bar = QFrame()
        self.instant_bar.setObjectName("SubCard")
        ib_lay = QHBoxLayout(self.instant_bar)
        ib_lay.setContentsMargins(14, 8, 14, 8)
        self.instant_lbl = QLabel("")
        self.instant_lbl.setStyleSheet("color: #FDE68A; font-weight: 700; font-size: 10.5pt; background: transparent;")
        ib_lay.addWidget(self.instant_lbl, 1)
        self.btn_instant_copy = QPushButton("Copy Result")
        self.btn_instant_copy.clicked.connect(self.copy_instant_result)
        ib_lay.addWidget(self.btn_instant_copy)
        self.instant_bar.hide()
        outer.addWidget(self.instant_bar)
        self._last_math_result = ""

        mid = QHBoxLayout()
        mid.setSpacing(12)

        left_card = QFrame()
        left_card.setObjectName("SubCard")
        lc = QVBoxLayout(left_card)
        lc.setContentsMargins(14, 12, 14, 12)
        lc.setSpacing(8)

        tab_row = QHBoxLayout()
        tab_row.setSpacing(6)
        self.tab_buttons = {}
        for key, lbl in (("pinned", "Pinned"), ("all", "All Apps"), ("recent", "Recent Files")):
            b = QPushButton(lbl)
            b.setObjectName("TabBtn")
            b.setProperty("active", key == "pinned")
            b.clicked.connect(lambda _=False, k=key: self.switch_tab(k))
            self.tab_buttons[key] = b
            tab_row.addWidget(b)
        tab_row.addStretch(1)
        lc.addLayout(tab_row)

        self.app_scroll = QScrollArea()
        self.app_scroll.setWidgetResizable(True)
        self.app_container = QWidget()
        self.app_grid = QGridLayout(self.app_container)
        self.app_grid.setContentsMargins(0, 4, 0, 4)
        self.app_grid.setSpacing(8)
        self.app_scroll.setWidget(self.app_container)
        lc.addWidget(self.app_scroll, 1)
        mid.addWidget(left_card, 5)

        center_card = QFrame()
        center_card.setObjectName("SubCard")
        cc = QVBoxLayout(center_card)
        cc.setContentsMargins(14, 12, 14, 12)
        cc.setSpacing(10)

        ch = QLabel("STUDIO FADERS & CONTROLS")
        ch.setObjectName("SectionHeader")
        cc.addWidget(ch)

        fader_row = QHBoxLayout()
        fader_row.setSpacing(14)

        self.sl_vol, self.lbl_vol = self._make_fader("VOL", 0, 100, 70, self.on_vol_changed)
        self.sl_lum, self.lbl_lum = self._make_fader("LUM", 5, 100, 80, self.on_lum_changed)
        self.sl_wrm, self.lbl_wrm = self._make_fader("WARM", 3400, 6500, 4500, self.on_warmth_changed)
        for col_widget in (self.sl_vol[0], self.sl_lum[0], self.sl_wrm[0]):
            fader_row.addWidget(col_widget)
        cc.addLayout(fader_row, 1)

        rk_grid = QGridLayout()
        rk_grid.setSpacing(6)
        self.btn_wifi = QPushButton("Wi-Fi")
        self.btn_bt = QPushButton("Bluetooth")
        self.btn_dnd = QPushButton("DND")
        self.btn_4k = QPushButton("4K Display")
        for b in (self.btn_wifi, self.btn_bt, self.btn_dnd, self.btn_4k):
            b.setObjectName("Rocker")
        self.btn_wifi.clicked.connect(self.on_toggle_wifi)
        self.btn_bt.clicked.connect(self.on_toggle_bt)
        self.btn_dnd.clicked.connect(self.on_toggle_dnd)
        self.btn_4k.clicked.connect(lambda: self.exec_detached(["/usr/bin/vyom-display"]))
        rk_grid.addWidget(self.btn_wifi, 0, 0)
        rk_grid.addWidget(self.btn_bt, 0, 1)
        rk_grid.addWidget(self.btn_dnd, 1, 0)
        rk_grid.addWidget(self.btn_4k, 1, 1)
        cc.addLayout(rk_grid)

        prof_row = QHBoxLayout()
        prof_row.setSpacing(5)
        self.prof_btns = {}
        for key, lbl in (("power-saver", "Quiet"), ("balanced", "Balanced"), ("performance", "Perf")):
            pb = QPushButton(lbl)
            pb.setObjectName("ProfilePill")
            pb.clicked.connect(lambda _=False, k=key: self.on_set_profile(k))
            self.prof_btns[key] = pb
            prof_row.addWidget(pb)
        cc.addLayout(prof_row)
        mid.addWidget(center_card, 3)

        right_col = QVBoxLayout()
        right_col.setSpacing(10)

        tel_card = QFrame()
        tel_card.setObjectName("SubCard")
        tc = QVBoxLayout(tel_card)
        tc.setContentsMargins(14, 12, 14, 12)
        tc.setSpacing(8)
        th = QLabel("LIVE SYSTEM VITALS")
        th.setObjectName("SectionHeader")
        tc.addWidget(th)

        tg = QGridLayout()
        tg.setSpacing(8)
        self.val_cpu = self._metric_tile(tg, 0, 0, "CPU LOAD")
        self.val_ram = self._metric_tile(tg, 0, 1, "MEMORY")
        self.val_tmp = self._metric_tile(tg, 1, 0, "THERMAL")
        self.val_bat = self._metric_tile(tg, 1, 1, "POWER")
        tc.addLayout(tg)

        self.lbl_net = QLabel("NET  0.0 KB/s ↓   0.0 KB/s ↑")
        self.lbl_net.setObjectName("Subtitle")
        tc.addWidget(self.lbl_net)
        right_col.addWidget(tel_card, 1)

        ph_card = QFrame()
        ph_card.setObjectName("SubCard")
        pc = QVBoxLayout(ph_card)
        pc.setContentsMargins(14, 12, 14, 12)
        pc.setSpacing(8)
        ph_h = QLabel("VYOM PHONE BRIDGE")
        ph_h.setObjectName("SectionHeader")
        pc.addWidget(ph_h)

        self.lbl_phone = QLabel("Scanning KDE Connect...")
        self.lbl_phone.setObjectName("Subtitle")
        self.lbl_phone.setWordWrap(True)
        pc.addWidget(self.lbl_phone)

        ph_row = QHBoxLayout()
        ph_row.setSpacing(6)
        self.btn_ph_clip = QPushButton("Send Clip")
        self.btn_ph_beam = QPushButton("Beam File")
        self.btn_ph_ring = QPushButton("Ring")
        self.btn_ph_clip.clicked.connect(self.on_phone_clip)
        self.btn_ph_beam.clicked.connect(self.on_phone_beam)
        self.btn_ph_ring.clicked.connect(self.on_phone_ring)
        for b in (self.btn_ph_clip, self.btn_ph_beam, self.btn_ph_ring):
            ph_row.addWidget(b)
        pc.addLayout(ph_row)
        right_col.addWidget(ph_card, 1)

        mid.addLayout(right_col, 3)
        outer.addLayout(mid, 1)

        self.drop_strip = DropShelfStrip()
        self.drop_strip.fileDropped.connect(self.on_file_dropped)
        ds = QVBoxLayout(self.drop_strip)
        ds.setContentsMargins(12, 8, 12, 8)
        ds.setSpacing(6)

        ds_top = QHBoxLayout()
        ds_lbl = QLabel("VISUAL DROP SHELF & SMART CLIPBOARD  (Drop files here or click any snippet to copy)")
        ds_lbl.setObjectName("SectionHeader")
        ds_top.addWidget(ds_lbl, 1)
        self.status_lbl = QLabel(f"Vyom OS v{VYOM_VERSION}")
        self.status_lbl.setObjectName("Subtitle")
        ds_top.addWidget(self.status_lbl)
        ds.addLayout(ds_top)

        self.stash_row = QHBoxLayout()
        self.stash_row.setSpacing(8)
        ds.addLayout(self.stash_row)
        outer.addWidget(self.drop_strip)

    def _make_fader(self, title: str, mn: int, mx: int, val: int, slot):
        box = QWidget()
        lay = QVBoxLayout(box)
        lay.setContentsMargins(0, 0, 0, 0)
        lay.setSpacing(6)
        lay.setAlignment(Qt.AlignHCenter)

        val_lbl = QLabel(f"{val}%")
        val_lbl.setAlignment(Qt.AlignCenter)
        val_lbl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 9pt; background: transparent;")
        lay.addWidget(val_lbl)

        sl = QSlider(Qt.Vertical)
        sl.setRange(mn, mx)
        sl.setValue(val)
        sl.setMinimumHeight(130)
        sl.valueChanged.connect(slot)
        lay.addWidget(sl, 1, Qt.AlignHCenter)

        name_lbl = QLabel(title)
        name_lbl.setAlignment(Qt.AlignCenter)
        name_lbl.setObjectName("MetricKey")
        lay.addWidget(name_lbl)
        return (box, sl), val_lbl

    def _metric_tile(self, grid: QGridLayout, r: int, c: int, key: str) -> QLabel:
        box = QFrame()
        box.setStyleSheet("background:#151B29; border:1px solid #232D42; border-radius:8px;")
        lay = QVBoxLayout(box)
        lay.setContentsMargins(10, 8, 10, 8)
        lay.setSpacing(2)
        k = QLabel(key)
        k.setObjectName("MetricKey")
        v = QLabel("—")
        v.setObjectName("MetricVal")
        lay.addWidget(k)
        lay.addWidget(v)
        grid.addWidget(box, r, c)
        return v

    def summon(self):
        self._fit_to_screen()
        self.refresh_all_state()
        self.show()
        self.raise_()
        self.activateWindow()
        self.search_input.clear()
        self.search_input.setFocus()
        self.telemetry_timer.start()
        play_sound("shankha_breath")

    def dismiss(self):
        self.telemetry_timer.stop()
        self.hide()

    def toggle_visibility(self):
        if self.isVisible():
            self.dismiss()
        else:
            self.summon()

    def refresh_all_state(self):
        self._suppress_slider_events = True
        try:
            vol, muted = get_volume()
            self.sl_vol[1].setValue(vol)
            self.lbl_vol.setText("MUTE" if muted else f"{vol}%")

            lum, hw_bl = get_brightness()
            self.sl_lum[1].setValue(lum)
            self.sl_lum[1].setEnabled(hw_bl)
            self.lbl_lum.setText(f"{lum}%" if hw_bl else "VM")

            wrm = get_warmth()
            self.sl_wrm[1].setValue(wrm)
            self.lbl_wrm.setText(f"{wrm}K")
        finally:
            self._suppress_slider_events = False

        wifi_on, ssid = get_wifi_state()
        self._set_rocker(self.btn_wifi, wifi_on, f"Wi-Fi: {ssid[:10]}" if wifi_on else "Wi-Fi: Off")
        bt_on = get_bt_state()
        self._set_rocker(self.btn_bt, bt_on, "BT: On" if bt_on else "BT: Off")
        dnd_on = get_dnd_state()
        self._set_rocker(self.btn_dnd, dnd_on, "DND: On" if dnd_on else "DND: Off")

        prof = get_power_profile()
        for k, b in self.prof_btns.items():
            b.setProperty("active", k == prof)
            b.style().unpolish(b)
            b.style().polish(b)

        sm = get_sound_mode().capitalize()
        self.btn_sound_mode.setText(f"Audio: {sm}")

        self.phone_info = get_phone_status()
        if self.phone_info["paired"]:
            bat = f" • {self.phone_info['battery']}%" if self.phone_info["battery"] is not None else ""
            self.lbl_phone.setText(f"Synced: {self.phone_info['name']}{bat}")
        else:
            self.lbl_phone.setText("Open KDE Connect on your phone on the same Wi-Fi to pair.")
        for b in (self.btn_ph_clip, self.btn_ph_beam, self.btn_ph_ring):
            b.setEnabled(bool(self.phone_info["paired"]))

        self.refresh_telemetry()
        self.refresh_app_grid()
        self.refresh_stash_strip()

    def _set_rocker(self, btn: QPushButton, is_on: bool, text: str):
        btn.setText(text)
        btn.setProperty("on", is_on)
        btn.style().unpolish(btn)
        btn.style().polish(btn)

    def refresh_telemetry(self):
        t = get_telemetry()
        self.val_cpu.setText(f"{t['cpu']:.0f}%")
        self.val_ram.setText(f"{t['ram_used']:.1f}G")
        self.val_tmp.setText(f"{t['temp_c']:.0f}°C" if t["temp_c"] is not None else "VM")
        if t["bat_pct"] is not None:
            plug = " ⚡" if t["bat_plug"] else ""
            self.val_bat.setText(f"{t['bat_pct']}%{plug}")
        else:
            self.val_bat.setText("AC")
        self.lbl_net.setText(f"NET  {t['down_kb']:.0f} KB/s ↓   {t['up_kb']:.0f} KB/s ↑")

    def switch_tab(self, key: str):
        self.active_tab = key
        for k, b in self.tab_buttons.items():
            b.setProperty("active", k == key)
            b.style().unpolish(b)
            b.style().polish(b)
        self.refresh_app_grid()

    def refresh_app_grid(self):
        while self.app_grid.count():
            item = self.app_grid.takeAt(0)
            if item.widget():
                item.widget().deleteLater()

        q = self.search_input.text().strip().lower()
        if q.startswith("=") or q.startswith(">"):
            q = ""

        if self.active_tab == "recent" and not q:
            files = get_recent_files(12)
            if not files:
                self.app_grid.addWidget(QLabel("No recent files found in Documents / Downloads."), 0, 0)
                return
            for idx, f in enumerate(files):
                btn = QPushButton(f"{f['name'][:26]}\n{f['folder']}")
                btn.setObjectName("AppTile")
                btn.clicked.connect(lambda _=False, p=f["path"]: self.open_path(p))
                self.app_grid.addWidget(btn, idx // 2, idx % 2)
            return

        if q:
            items = [a for a in self.apps if q in a["name"].lower() or q in a["id"].lower() or q in a["comment"].lower()][:16]
        elif self.active_tab == "pinned":
            items = [a for a in self.apps if a["pinned"]][:12]
        else:
            items = self.apps[:24]

        if not items:
            self.app_grid.addWidget(QLabel("No matching applications found."), 0, 0)
            return

        for idx, app in enumerate(items):
            btn = QPushButton(app["name"][:24])
            btn.setObjectName("AppTile")
            btn.setToolTip(app["comment"] or app["id"])
            ic = app.get("icon", "")
            if ic:
                if os.path.exists(ic):
                    btn.setIcon(QIcon(ic))
                else:
                    btn.setIcon(QIcon.fromTheme(ic))
            btn.clicked.connect(lambda _=False, a=app: self.launch_app(a))
            self.app_grid.addWidget(btn, idx // 2, idx % 2)

    def refresh_stash_strip(self):
        while self.stash_row.count():
            item = self.stash_row.takeAt(0)
            if item.widget():
                item.widget().deleteLater()

        data = load_stash()
        shown = 0
        for d in data["drops"][:3]:
            btn = QPushButton(f"FILE: {d['name'][:22]}")
            btn.setObjectName("ClipChip")
            btn.setToolTip(f"Open {d['path']}")
            btn.clicked.connect(lambda _=False, p=d["path"]: self.open_path(p))
            self.stash_row.addWidget(btn)
            shown += 1

        for c in data["clips"][:4]:
            snippet = " ".join(c["text"].split())[:26]
            btn = QPushButton(f"CLIP: {snippet}")
            btn.setObjectName("ClipChip")
            btn.setToolTip("Click to copy back to clipboard")
            btn.clicked.connect(lambda _=False, t=c["text"]: self.restore_clip(t))
            self.stash_row.addWidget(btn)
            shown += 1

        if shown == 0:
            lbl = QLabel("Copy any text or drag a file into this bar to keep it within 1 click.")
            lbl.setObjectName("Subtitle")
            self.stash_row.addWidget(lbl)
        self.stash_row.addStretch(1)

    def on_search_changed(self, text: str):
        t = text.strip()
        if t.startswith("="):
            ans = eval_safe_math(t)
            if ans is not None:
                self._last_math_result = ans
                self.instant_lbl.setText(f"Math Result:  {ans}")
                self.btn_instant_copy.show()
                self.instant_bar.show()
                return
        elif t.startswith(">"):
            parsed = parse_directive(t)
            if parsed:
                self._last_math_result = ""
                self.instant_lbl.setText(f"Directive [Enter to run]:  {parsed[0]} -> {parsed[1]}")
                self.btn_instant_copy.hide()
                self.instant_bar.show()
                return
        self.instant_bar.hide()
        self.refresh_app_grid()

    def on_search_enter(self):
        t = self.search_input.text().strip()
        if t.startswith("=") and self._last_math_result:
            self.copy_instant_result()
            return
        if t.startswith(">"):
            parsed = parse_directive(t)
            if parsed:
                self.execute_directive(parsed)
                return
        q = t.lower()
        matches = [a for a in self.apps if q in a["name"].lower() or q in a["id"].lower()]
        if matches:
            self.launch_app(matches[0])

    def execute_directive(self, parsed):
        kind, val = parsed
        play_sound("damaru_tap")
        if kind == "exec":
            self.exec_detached([val])
        elif kind == "toggle":
            if val == "wifi":
                self.on_toggle_wifi()
            elif val == "bt":
                self.on_toggle_bt()
            elif val == "dnd":
                self.on_toggle_dnd()
        elif kind == "sound_mode":
            USER_CONFIG_DIR.mkdir(parents=True, exist_ok=True)
            SOUND_MODE_FILE.write_text(val + "\n", encoding="utf-8")
            self.btn_sound_mode.setText(f"Audio: {val.capitalize()}")
            self.status_lbl.setText(f"Audio mode set to {val}.")
        elif kind == "power_profile":
            self.on_set_profile(val)
        elif kind == "sys":
            if val == "lock":
                self.exec_detached(["loginctl", "lock-session"])
            elif val == "reboot":
                self.exec_detached(["systemctl", "reboot"])
            elif val == "shutdown":
                self.exec_detached(["systemctl", "poweroff"])
        else:
            self.status_lbl.setText(val)

    def copy_instant_result(self):
        if self._last_math_result:
            copy_to_wayland_clipboard(self._last_math_result)
            play_sound("damaru_tap")
            self.status_lbl.setText(f"Copied {self._last_math_result} to clipboard.")

    def launch_app(self, app_entry):
        play_sound("click_soft")
        launch_desktop_app(app_entry)
        self.dismiss()

    def exec_detached(self, argv):
        play_sound("click_soft")
        if shutil.which(argv[0]) or os.path.exists(argv[0]):
            subprocess.Popen(argv, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
            self.dismiss()

    def open_path(self, path: str):
        play_sound("click_soft")
        opener = shutil.which("xdg-open") or shutil.which("kioclient")
        if opener:
            subprocess.Popen([opener, path], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
            self.dismiss()

    def open_power_curtain(self):
        self.exec_detached(["/usr/bin/vyom-power"])

    def on_vol_changed(self, v: int):
        if self._suppress_slider_events:
            return
        self.lbl_vol.setText(f"{v}%")
        set_volume(v)

    def on_lum_changed(self, v: int):
        if self._suppress_slider_events:
            return
        self.lbl_lum.setText(f"{v}%")
        set_brightness(v)

    def on_warmth_changed(self, v: int):
        if self._suppress_slider_events:
            return
        self.lbl_wrm.setText(f"{v}K")
        set_warmth(v)

    def on_toggle_wifi(self):
        play_sound("damaru_tap")
        new_state = toggle_wifi()
        self._set_rocker(self.btn_wifi, new_state, "Wi-Fi: On" if new_state else "Wi-Fi: Off")

    def on_toggle_bt(self):
        play_sound("damaru_tap")
        new_state = toggle_bt()
        self._set_rocker(self.btn_bt, new_state, "BT: On" if new_state else "BT: Off")

    def on_toggle_dnd(self):
        play_sound("damaru_tap")
        new_state = toggle_dnd()
        self._set_rocker(self.btn_dnd, new_state, "DND: On" if new_state else "DND: Off")

    def on_set_profile(self, profile: str):
        play_sound("damaru_tap")
        set_power_profile(profile)
        for k, b in self.prof_btns.items():
            b.setProperty("active", k == profile)
            b.style().unpolish(b)
            b.style().polish(b)
        self.status_lbl.setText(f"Power profile: {profile}")

    def cycle_sound_mode(self):
        order = ["full", "quiet", "mauna"]
        cur = get_sound_mode()
        nxt = order[(order.index(cur) + 1) % len(order)]
        USER_CONFIG_DIR.mkdir(parents=True, exist_ok=True)
        SOUND_MODE_FILE.write_text(nxt + "\n", encoding="utf-8")
        self.btn_sound_mode.setText(f"Audio: {nxt.capitalize()}")
        if nxt != "mauna":
            play_sound("ganga_drop")

    def on_phone_clip(self):
        if phone_send_clipboard(str(self.phone_info.get("id", ""))):
            play_sound("ganga_drop")
            self.status_lbl.setText("Clipboard sent to phone.")

    def on_phone_beam(self):
        fp, _ = QFileDialog.getOpenFileName(self, "Select File to Beam to Phone", str(Path.home()))
        if fp and phone_beam_file(str(self.phone_info.get("id", "")), fp):
            play_sound("ganga_drop")
            self.status_lbl.setText(f"Beaming {os.path.basename(fp)} to phone...")

    def on_phone_ring(self):
        if phone_ring(str(self.phone_info.get("id", ""))):
            play_sound("ganga_drop")
            self.status_lbl.setText("Ringing paired phone...")

    def on_file_dropped(self, file_path: str):
        add_drop_file(file_path)
        play_sound("damaru_tap")
        self.refresh_stash_strip()
        self.status_lbl.setText(f"Stashed {os.path.basename(file_path)} on Drop Shelf.")

    def restore_clip(self, text: str):
        copy_to_wayland_clipboard(text)
        play_sound("damaru_tap")
        self.status_lbl.setText("Copied snippet back to clipboard.")


def send_toggle_to_running_instance() -> bool:
    sock = QLocalSocket()
    sock.connectToServer(SOCKET_NAME)
    if sock.waitForConnected(150):
        sock.write(b"toggle\n")
        sock.flush()
        sock.waitForBytesWritten(150)
        sock.disconnectFromServer()
        return True
    return False


def main():
    daemon_mode = "--daemon" in sys.argv
    app = QApplication(sys.argv)
    app.setQuitOnLastWindowClosed(False)
    bind_wayland_identity(app, "vyom-hub", "vyom-hub")

    if send_toggle_to_running_instance():
        sys.exit(0)

    QLocalServer.removeServer(SOCKET_NAME)
    server = QLocalServer()
    server.listen(SOCKET_NAME)

    hub = UnifiedCommandHub()

    def handle_ipc():
        conn = server.nextPendingConnection()
        if conn:
            conn.waitForReadyRead(100)
            conn.close()
            hub.toggle_visibility()

    server.newConnection.connect(handle_ipc)
    if not daemon_mode:
        hub.summon()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
EOF
chmod 755 "${R}/usr/bin/vyom-hub"

cat > "${R}/usr/share/applications/vyom-hub.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Vyom Unified Command Hub
Comment=All-in-one Obsidian search, apps, vertical studio faders, live vitals, phone bridge, and clipboard stash
Exec=/usr/bin/vyom-hub
Icon=/usr/share/vyom/icons/vyom-hub.png
Categories=System;Utility;
Terminal=false
StartupWMClass=vyom-hub
EOF

cat > "${R}/etc/xdg/autostart/vyom-hub-daemon.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Vyom Unified Hub Resident Daemon
Exec=/usr/bin/vyom-hub --daemon
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
NoDisplay=true
EOF

cat > "${R}/etc/xdg/autostart/vyom-stash-daemon.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Vyom Smart Clipboard Stash Daemon
Exec=/usr/bin/vyom-stash-daemon
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
NoDisplay=true
EOF

# ------------------------------------------------------------------------------
# 10. MANDATORY AUTOMATED BUILD-TIME & RUNTIME CI GATE (/usr/bin/vyom-selftest)
#     10 SUITES — Stage 1 Bedrock + Stage 2 Unified Command Hub
# ------------------------------------------------------------------------------
echo "[10/10] Installing & executing mandatory 10-suite vyom-selftest CI gate..."

cat > "${R}/usr/bin/vyom-selftest" <<'EOF'
#!/usr/bin/env python3
"""
Vyom OS Stage 1 + Stage 2 — Mandatory Build-Time & Runtime Self-Test Gate.
"""
import ast
import builtins
import os
import re
import shutil
import stat
import sys
import tempfile
import wave
from pathlib import Path

ROOT = Path(os.environ.get("VYOM_ROOT", "") or "/")
FAILURES = []
PASSES = 0


def check(cond: bool, msg: str):
    global PASSES
    if cond:
        PASSES += 1
        print(f"  [PASS] {msg}")
    else:
        FAILURES.append(msg)
        print(f"  [FAIL] {msg}")


def check_python_file(path: Path):
    if not path.exists():
        check(False, f"Python file missing: {path}")
        return
    src = path.read_text(encoding="utf-8")
    try:
        tree = ast.parse(src, filename=str(path))
        compile(tree, str(path), "exec")
        check(True, f"Python syntax & bytecode OK: {path.name}")
    except SyntaxError as e:
        check(False, f"Python syntax error in {path}: {e}")
        return

    defined = set(dir(builtins)) | {"__name__", "__file__", "__doc__", "__package__", "self"}
    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            defined.add(node.name)
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                for a in node.args.args + node.args.kwonlyargs:
                    defined.add(a.arg)
                if node.args.vararg:
                    defined.add(node.args.vararg.arg)
                if node.args.kwarg:
                    defined.add(node.args.kwarg.arg)
        elif isinstance(node, ast.Import):
            for alias in node.names:
                defined.add(alias.asname or alias.name.split(".")[0])
        elif isinstance(node, ast.ImportFrom):
            for alias in node.names:
                defined.add(alias.asname or alias.name)
        elif isinstance(node, ast.Name) and isinstance(node.ctx, (ast.Store, ast.Del)):
            defined.add(node.id)
        elif isinstance(node, ast.ExceptHandler) and node.name:
            defined.add(node.name)
        elif isinstance(node, ast.arg):
            defined.add(node.arg)

    missing = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Name) and isinstance(node.ctx, ast.Load):
            if node.id not in defined:
                missing.add(node.id)
    check(len(missing) == 0, f"Zero undefined symbols in {path.name} (missing={sorted(missing)})")


def main():
    print("==================================================================")
    print("  VYOM OS STAGE 1 + STAGE 2 — AUTOMATED SELF-TEST GATE")
    print(f"  Root: {ROOT}")
    print("==================================================================")

    print("\n[Suite 1/10] Stage 1 Python AST, Bytecode & Symbol Verification")
    py_files = [
        ROOT / "usr/lib/vyom/vyom_common.py",
        ROOT / "usr/bin/vyom-sound",
        ROOT / "usr/bin/vyom-display",
        ROOT / "usr/bin/vyom-updater",
        ROOT / "usr/bin/vyom-power",
        ROOT / "usr/bin/vyom-selftest",
    ]
    for pf in py_files:
        check_python_file(pf)

    sys.path.insert(0, str(ROOT / "usr/lib/vyom"))
    try:
        import vyom_common
        for attr in ("VYOM_VERSION", "ASSETS_DIR", "ICONS_DIR", "SOUNDS_DIR", "OBSIDIAN_QSS", "play_sound", "bind_wayland_identity"):
            check(hasattr(vyom_common, attr), f"vyom_common exports '{attr}'")
    except Exception as e:
        check(False, f"vyom_common import failed: {e}")

    print("\n[Suite 2/10] Plymouth 3D VFX & Strict Syntax Validation")
    ply_dir = ROOT / "usr/share/plymouth/themes/vyom-bedrock"
    ply_script = ply_dir / "vyom-bedrock.script"
    ply_conf = ROOT / "etc/plymouth/plymouthd.conf"
    check(ply_script.exists(), "vyom-bedrock.script exists")
    if ply_script.exists():
        txt = ply_script.read_text(encoding="utf-8")
        code_only = "\n".join(line.split("//")[0] for line in txt.splitlines())
        check("?" not in code_only, "Zero C-style '? :' ternary operators in Plymouth script")
        check(code_only.count("{") == code_only.count("}"), "Balanced braces in Plymouth script")
        for img_name in set(re.findall(r'Image\("([^"]+)"\)', code_only)):
            img_p = ply_dir / img_name
            check(img_p.exists() and img_p.stat().st_size > 100, f"Plymouth sprite valid: {img_name}")
    if ply_conf.exists():
        pc = ply_conf.read_text(encoding="utf-8")
        check("Theme=vyom-bedrock" in pc and "ShowDelay=0" in pc, "plymouthd.conf sets vyom-bedrock & ShowDelay=0")
    else:
        check(False, "plymouthd.conf missing")

    print("\n[Suite 3/10] SDDM Pure Qt6 Theme & Precedence Validation")
    sddm_dir = ROOT / "usr/share/sddm/themes/vyom-obsidian"
    meta = sddm_dir / "metadata.desktop"
    qml = sddm_dir / "Main.qml"
    sddm_cfg = ROOT / "etc/sddm.conf.d/zz-vyom.conf"
    check(meta.exists() and "QtVersion=6" in meta.read_text(encoding="utf-8"), "SDDM metadata.desktop declares QtVersion=6")
    if qml.exists():
        qtxt = qml.read_text(encoding="utf-8")
        check("Qt5Compat" not in qtxt, "Main.qml has zero Qt5Compat imports")
        check("userModel.get(" not in qtxt and "sessionModel.get(" not in qtxt, "Main.qml uses safe ListView model reader")
        check(qtxt.count("{") == qtxt.count("}"), "Main.qml braces balanced")
    else:
        check(False, "SDDM Main.qml missing")
    check((sddm_dir / "background.png").exists() and (sddm_dir / "emblem.png").exists(), "SDDM backdrop & emblem PNGs present")
    check(sddm_cfg.exists() and "Current=vyom-obsidian" in sddm_cfg.read_text(encoding="utf-8"), "zz-vyom.conf activates vyom-obsidian")

    print("\n[Suite 4/10] Desktop Launchers & Wayland App-ID Check")
    for app_id in ("vyom-display", "vyom-updater", "vyom-power", "vyom-hub"):
        df = ROOT / "usr/share/applications" / f"{app_id}.desktop"
        check(df.exists(), f"Launcher exists: {app_id}.desktop")
        if df.exists():
            dtxt = df.read_text(encoding="utf-8")
            m_exec = re.search(r"^Exec=(.+)$", dtxt, re.M)
            m_icon = re.search(r"^Icon=(.+)$", dtxt, re.M)
            if m_exec:
                exe = ROOT / m_exec.group(1).strip().lstrip("/")
                is_exec = exe.exists() and bool(exe.stat().st_mode & stat.S_IXUSR)
                check(is_exec, f"Exec binary present & +x: {m_exec.group(1).strip()}")
                if exe.exists():
                    check(f'"{app_id}"' in exe.read_text(encoding="utf-8"), f"Wayland desktopFileName bound in {app_id}")
            if m_icon:
                ic = ROOT / m_icon.group(1).strip().lstrip("/")
                check(ic.exists() and ic.stat().st_size > 200, f"Distinct icon exists: {ic.name}")

    print("\n[Suite 5/10] Vyom-Obsidian-Cursor Xcur Binary Integrity")
    cur_dir = ROOT / "usr/share/icons/Vyom-Obsidian-Cursor/cursors"
    for cname in ("default", "pointer", "text", "crosshair", "wait", "left_ptr", "left_ptr_watch"):
        cp = cur_dir / cname
        if cp.exists():
            with open(cp, "rb") as f:
                magic = f.read(4)
            check(magic == b"Xcur", f"Valid Xcur magic header: {cname}")
        else:
            check(False, f"Cursor missing: {cname}")

    print("\n[Suite 6/10] 48 kHz Nada Brahma Audio Pack Integrity")
    snd_dir = ROOT / "usr/share/sounds/vyom-nada"
    expected_wavs = [
        "pranava_awakening", "shakti_bloom", "damaru_tap", "ganga_drop",
        "rudra_bronze", "shankha_breath", "bindu_seal", "samadhi_dissolution", "click_soft",
    ]
    for wname in expected_wavs:
        wp = snd_dir / f"{wname}.wav"
        if wp.exists():
            with wave.open(str(wp), "rb") as wf:
                ok = wf.getframerate() == 48000 and wf.getnchannels() == 2 and wf.getsampwidth() == 2 and wf.getnframes() > 500
            check(ok, f"48kHz stereo 16-bit WAV valid: {wname}.wav")
        else:
            check(False, f"WAV missing: {wname}.wav")

    print("\n[Suite 7/10] Wallpapers, ZRAM, Dark Defaults & Autostart")
    from PIL import Image
    for wp in (ROOT / "usr/share/vyom/wallpapers/vyom-midnight.png", ROOT / "usr/share/vyom/wallpapers/vyom-daybreak.png"):
        if wp.exists():
            with Image.open(wp) as im:
                check(im.size == (3840, 2160), f"4K wallpaper verified ({im.size[0]}x{im.size[1]}): {wp.name}")
        else:
            check(False, f"Wallpaper missing: {wp.name}")
    check((ROOT / "etc/xdg/ksplashrc").exists(), "Zero-splash ksplashrc present")
    check((ROOT / "usr/share/color-schemes/VyomObsidian.colors").exists(), "VyomObsidian.colors installed")
    check((ROOT / "usr/libexec/vyom-firstboot").exists(), "One-time vyom-firstboot installed")
    check((ROOT / "usr/lib/systemd/zram-generator.conf.d/99-vyom-zram.conf").exists(), "ZRAM config installed")
    check((ROOT / "etc/xdg/autostart/vyom-hub-daemon.desktop").exists(), "Hub resident daemon autostart present")
    check((ROOT / "etc/xdg/autostart/vyom-stash-daemon.desktop").exists(), "Clipboard stash daemon autostart present")

    print("\n[Suite 8/10] Stage 2 Unified Hub Python AST & Symbol Verification")
    for pf in (
        ROOT / "usr/lib/vyom/vyom_backends.py",
        ROOT / "usr/bin/vyom-hub",
        ROOT / "usr/bin/vyom-stash-daemon",
    ):
        check_python_file(pf)

    print("\n[Suite 9/10] Stage 2 Live Backend Functional Tests")
    try:
        import vyom_backends as vb
        check(vb.eval_safe_math("=3840*2400") == "9216000", "Safe math engine: =3840*2400 -> 9216000")
        check(vb.eval_safe_math("=sqrt(144) + 8") == "20", "Safe math engine: =sqrt(144) + 8 -> 20")
        check(vb.eval_safe_math("=__import__('os').system('echo x')") is None, "Safe math engine rejects unsafe code injection")
        check(vb.parse_directive("> display") == ("exec", "/usr/bin/vyom-display"), "Directive parser: > display")
        check(vb.parse_directive("> sound mauna") == ("sound_mode", "mauna"), "Directive parser: > sound mauna")
        check(vb.parse_directive("> profile quiet") == ("power_profile", "power-saver"), "Directive parser: > profile quiet")

        tel = vb.get_telemetry()
        check(isinstance(tel.get("cpu"), (int, float)), "Telemetry returns numeric CPU reading")
        if str(ROOT) == "/":
            check(tel.get("ram_total", 0) > 0, "psutil telemetry returns real host RAM > 0")

        with tempfile.TemporaryDirectory() as td:
            sp = Path(td) / "stash.json"
            vb.add_clip("sudo bootc upgrade", path=sp)
            sample_f = Path(td) / "blueprint.pdf"
            sample_f.write_text("vyom", encoding="utf-8")
            vb.add_drop_file(str(sample_f), path=sp)
            loaded = vb.load_stash(path=sp)
            check(len(loaded["clips"]) == 1 and loaded["clips"][0]["text"] == "sudo bootc upgrade", "Smart clipboard JSON round-trip OK")
            check(len(loaded["drops"]) == 1 and loaded["drops"][0]["name"] == "blueprint.pdf", "Drop Shelf file stash round-trip OK")

        apps = vb.scan_installed_apps([ROOT / "usr/share/applications"])
        check(len(apps) >= 3, f"App indexer discovered {len(apps)} Stage 1/2 apps cleanly")
    except Exception as e:
        check(False, f"Stage 2 backend functional test crashed: {e}")

    print("\n[Suite 10/10] Host Linux Subsystems Check")
    if str(ROOT) == "/":
        for cmd in ("bootc", "plymouth", "bwrap", "openssl", "wl-copy", "wl-paste"):
            check(shutil.which(cmd) is not None, f"System binary present: {cmd}")
        check(
            shutil.which("pw-play") is not None or shutil.which("paplay") is not None,
            "PipeWire audio player present (pw-play / paplay)",
        )
        os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
        try:
            import PySide6.QtWidgets  # noqa: F401
            import PySide6.QtNetwork  # noqa: F401
            check(True, "PySide6 QtWidgets + QtNetwork headless import OK")
        except Exception as e:
            check(False, f"PySide6 import failed: {e}")
    else:
        print("  [SKIP] Sandbox VYOM_ROOT mode — container binaries checked inside GitHub Actions.")

    print("\n==================================================================")
    print(f"  RESULT: {PASSES} PASSED | {len(FAILURES)} FAILED")
    print("==================================================================")
    if FAILURES:
        print("FAILED CHECKS:")
        for item in FAILURES:
            print(f"  - {item}")
        sys.exit(1)
    sys.exit(0)


if __name__ == "__main__":
    main()
EOF
chmod 755 "${R}/usr/bin/vyom-selftest"

# Execute the mandatory 10-suite CI gate right now!
VYOM_ROOT="${R}" python3 "${R}/usr/bin/vyom-selftest"

echo "=================================================================="
echo "  VYOM OS ${VYOM_VERSION} — Stage 1 + Stage 2 Build & Self-Test PASSED 100%"
echo "=================================================================="
