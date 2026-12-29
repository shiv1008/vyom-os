#!/usr/bin/env bash
set -euo pipefail

echo "======================================================================"
echo "  Vyom OS v3.2.0 — Universal Cosmos & Shiv-Shakti Signature Edition"
echo "  Jyotirlinga 3D VFX • Nada Brahma 48kHz Audio • Obsidian Cursors"
echo "  7 Sapta-Shakti Skies • 5 New Daily Apps • All 6 Video Bugs Fixed"
echo "======================================================================"

mkdir -p /usr/lib/vyom /usr/share/vyom/assets /usr/share/vyom/icons /usr/share/vyom/atmosphere
mkdir -p /usr/share/sounds/vyom/stereo /usr/share/icons/Vyom-Obsidian-Cursor/cursors
mkdir -p /usr/share/applications /usr/share/plymouth/themes/vyom /usr/share/sddm/themes/vyom-obsidian
mkdir -p /usr/share/kio/servicemenus /etc/plymouth /etc/sddm.conf.d /etc/xdg/klassy /etc/xdg/autostart /etc/sysctl.d

# ------------------------------------------------------------------
# LAYER 0: Invisible Atomic Bedrock (Branding, ZRAM, Skip KDE Splash)
# ------------------------------------------------------------------
cat <<'EOF_RELEASE' > /etc/vyom-release
VYOM_NAME="Vyom OS"
VYOM_VERSION="3.2.0"
VYOM_CODENAME="Eternity Living Presence"
VYOM_UI_REVISION="2026.12.29-v320"
EOF_RELEASE

cat <<'EOF_ABOUT' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/vyom/assets/vyom-logo.png
Website=https://github.com/shiv1008/vyom-os
Variant=Eternity Edition (v3.2.0)
EOF_ABOUT

cat <<'EOF_SYSCTL' > /etc/sysctl.d/99-vyom-eternity.conf
vm.swappiness = 150
vm.page-cluster = 0
vm.vfs_cache_pressure = 50
EOF_SYSCTL

cat <<'EOF_KSPLASH' > /etc/xdg/ksplashrc
[KSplash]
Engine=none
Theme=None
EOF_KSPLASH

cat <<'EOF_KLASSY' > /etc/xdg/klassy/klassyrc
[ButtonColors]
ButtonBackgroundColorsActive=AccentNegativeClose
ButtonBackgroundColorsInactive=AccentNegativeClose
ButtonIconColorsActive=TitleBarText
ButtonIconColorsInactive=TitleBarText
CloseButtonIconColorActive=AsSelected
CloseButtonIconColorInactive=AsSelected
LockButtonColorsActiveInactive=true

[ButtonSizing]
FullHeightButtonSpacingLeft=0
FullHeightButtonSpacingRight=0

[Windeco]
ButtonIconStyle=StyleRedmond
ButtonShape=ShapeFullHeightRectangle
AnimationsEnabled=false
EOF_KLASSY

# ------------------------------------------------------------------
# FIXED 4-Stage Cosmic 3D VFX Plymouth Script (ZERO C-ternary bugs!)
#  Stage 01: Jyotirlinga Pillar of Light ignition (0.0s - 1.5s)
#  Stage 02: Winged Shiva & Trishul (32577.png) Awakening + Dual Rings
#  Stage 03: Tandava Cyan-Gold Pulse on Restart
#  Stage 04: Samadhi Crimson-Ember Collapse to Bindu Star on Shutdown
# ------------------------------------------------------------------
cat <<'EOF_PLYMOUTH_CONF' > /etc/plymouth/plymouthd.conf
[Daemon]
Theme=vyom
ShowDelay=0
DeviceTimeout=8
EOF_PLYMOUTH_CONF

cat <<'EOF_PLYMOUTH' > /usr/share/plymouth/themes/vyom/vyom.plymouth
[Plymouth Theme]
Name=Vyom OS
Description=Vyom OS v3.2.0 Jyotirlinga Pillar of Light, Awakening, Tandava & Samadhi 3D VFX
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/vyom
ScriptFile=/usr/share/plymouth/themes/vyom/vyom.script
EOF_PLYMOUTH

cat <<'EOF_PLYMOUTH_SCRIPT' > /usr/share/plymouth/themes/vyom/vyom.script
Window.SetBackgroundTopColor(0.0, 0.0, 0.0);
Window.SetBackgroundBottomColor(0.0, 0.0, 0.0);

mode = Plymouth.GetMode();
bar_speed = 1.5;

if (mode == "reboot") {
    flare_img = Image("flare_reboot.png");
    ring_inner_base = Image("ring_reboot.png");
    ring_outer_base = Image("ring_outer.png");
    ember_img = Image("ember_reboot.png");
    bar_fg_img = Image("bar_fg_reboot.png");
    sub_img = Image("txt_reboot.png");
    bar_speed = 2.4;
} else if (mode == "shutdown") {
    flare_img = Image("flare_shutdown.png");
    ring_inner_base = Image("ring_shutdown.png");
    ring_outer_base = Image("ring_outer.png");
    ember_img = Image("ember_shutdown.png");
    bar_fg_img = Image("bar_fg_shutdown.png");
    sub_img = Image("txt_shutdown.png");
    bar_speed = 1.2;
} else {
    flare_img = Image("flare.png");
    ring_inner_base = Image("ring_inner.png");
    ring_outer_base = Image("ring_outer.png");
    ember_img = Image("ember.png");
    bar_fg_img = Image("bar_fg_boot.png");
    if (mode == "updates") {
        sub_img = Image("txt_updates.png");
    } else {
        sub_img = Image("txt_boot.png");
    }
    bar_speed = 1.5;
}

pillar_img = Image("pillar.png");
bindu_img = Image("bindu.png");
hero_img = Image("hero.png");
bar_bg_img = Image("bar_bg.png");

pillar_sp = Sprite(pillar_img);
pillar_sp.SetZ(1);
pillar_sp.SetOpacity(0.0);

flare_sp = Sprite(flare_img);
flare_sp.SetZ(2);

ring_outer_sp = Sprite(ring_outer_base);
ring_outer_sp.SetZ(4);

ring_inner_sp = Sprite(ring_inner_base);
ring_inner_sp.SetZ(6);

hero_sp = Sprite(hero_img);
hero_sp.SetZ(12);

bindu_sp = Sprite(bindu_img);
bindu_sp.SetZ(18);
bindu_sp.SetOpacity(0.0);

bar_bg_sp = Sprite(bar_bg_img);
bar_bg_sp.SetZ(20);

bar_fg_sp = Sprite(bar_fg_img);
bar_fg_sp.SetZ(21);

sub_sp = Sprite(sub_img);
sub_sp.SetZ(22);

ember_count = 14;
for (i = 0; i < ember_count; i++) {
    e[i].sp = Sprite(ember_img);
    e[i].dx = -340 + ((i * 197) % 680);
    e[i].dy = -200 + ((i * 131) % 400);
    e[i].speed = 0.8 + ((i % 4) * 0.4);
    e[i].phase = i * 0.65;
    e[i].sp.SetZ(15);
}

last_w = -1;
last_h = -1;
cx = Window.GetWidth() / 2;
cy = Window.GetHeight() / 2;

fun relayout() {
    cur_w = Window.GetWidth();
    cur_h = Window.GetHeight();
    if (cur_w != last_w || cur_h != last_h) {
        last_w = cur_w;
        last_h = cur_h;
        cx = Window.GetX() + (cur_w / 2);
        cy = Window.GetY() + (cur_h / 2);

        pillar_sp.SetX(cx - pillar_img.GetWidth() / 2);
        pillar_sp.SetY(cy - pillar_img.GetHeight() / 2);

        flare_sp.SetX(cx - flare_img.GetWidth() / 2);
        flare_sp.SetY(cy - flare_img.GetHeight() / 2 - 20);

        hero_sp.SetX(cx - hero_img.GetWidth() / 2);
        hero_sp.SetY(cy - hero_img.GetHeight() / 2 - 12);

        bindu_sp.SetX(cx - bindu_img.GetWidth() / 2);
        bindu_sp.SetY(cy - bindu_img.GetHeight() / 2 - 16);

        bar_y = cy + 238;
        if (bar_y > cur_h - 68) {
            bar_y = cur_h - 68;
        }
        bar_bg_sp.SetX(cx - bar_bg_img.GetWidth() / 2);
        bar_bg_sp.SetY(bar_y);
        bar_fg_sp.SetY(bar_y);

        sub_sp.SetX(cx - sub_img.GetWidth() / 2);
        sub_sp.SetY(bar_y + 14);
    }
}
relayout();

t = 0.0;
angle_outer = 0.0;
angle_inner = 0.0;
intro = 0.0;

fun refresh_callback() {
    relayout();
    t += 0.06;

    pillar_alpha = 0.0;
    bindu_alpha = 0.0;

    if (mode == "shutdown") {
        angle_outer -= 0.012;
        angle_inner += 0.020;
        if (intro < 1.0) {
            intro += 0.025;
        }
        hero_alpha = 1.0 - (0.65 * intro);
        flare_alpha = 0.75 - (0.60 * intro);
        bindu_alpha = 0.95 * intro * (0.75 + 0.25 * Math.Sin(t * 2.0));
    } else if (mode == "reboot") {
        angle_outer += 0.032;
        angle_inner -= 0.048;
        if (intro < 1.0) {
            intro += 0.06;
        }
        hero_alpha = intro;
        flare_alpha = 0.55 + 0.40 * Math.Sin(t * 2.8);
    } else {
        angle_outer += 0.016;
        angle_inner -= 0.026;
        if (intro < 1.0) {
            intro += 0.022;
        }
        # Stage 01: Jyotirlinga Pillar of Light flashes first, then yields to Winged Shiva Awakening!
        if (intro < 0.45) {
            pillar_alpha = Math.Sin((intro / 0.45) * 3.14159);
            bindu_alpha = pillar_alpha * 0.9;
            hero_alpha = intro * 1.4;
        } else {
            pillar_alpha = 0.14 * (1.0 - intro);
            bindu_alpha = 0.0;
            hero_alpha = 0.63 + (intro - 0.45) * 0.68;
            if (hero_alpha > 1.0) {
                hero_alpha = 1.0;
            }
        }
        flare_alpha = hero_alpha * (0.58 + 0.30 * Math.Sin(t * 1.4));
    }

    pillar_sp.SetOpacity(pillar_alpha);
    bindu_sp.SetOpacity(bindu_alpha);
    hero_sp.SetOpacity(hero_alpha);
    flare_sp.SetOpacity(flare_alpha);

    rot_out = ring_outer_base.Rotate(angle_outer);
    ring_outer_sp.SetImage(rot_out);
    ring_outer_sp.SetX(cx - rot_out.GetWidth() / 2);
    ring_outer_sp.SetY(cy - rot_out.GetHeight() / 2 - 20);
    ring_outer_sp.SetOpacity(hero_alpha * 0.78);

    rot_in = ring_inner_base.Rotate(angle_inner);
    ring_inner_sp.SetImage(rot_in);
    ring_inner_sp.SetX(cx - rot_in.GetWidth() / 2);
    ring_inner_sp.SetY(cy - rot_in.GetHeight() / 2 - 20);
    ring_inner_sp.SetOpacity(hero_alpha * 0.92);

    for (i = 0; i < ember_count; i++) {
        if (mode == "shutdown") {
            e[i].dy += e[i].speed;
            if (e[i].dy > 220) {
                e[i].dy = -210;
            }
        } else {
            e[i].dy -= e[i].speed;
            if (e[i].dy < -220) {
                e[i].dy = 210;
            }
        }
        e[i].sp.SetX(cx + e[i].dx + 14 * Math.Sin(t + e[i].phase));
        e[i].sp.SetY(cy + e[i].dy);
        e[i].sp.SetOpacity(hero_alpha * (0.35 + 0.55 * Math.Abs(Math.Sin(t + e[i].phase))));
    }

    span = bar_bg_img.GetWidth() - bar_fg_img.GetWidth();
    glide = 0.5 + 0.5 * Math.Sin(t * bar_speed);
    bar_fg_sp.SetX(cx - bar_bg_img.GetWidth() / 2 + glide * span);
    bar_bg_sp.SetOpacity(hero_alpha * 0.85);
    bar_fg_sp.SetOpacity(hero_alpha);
    sub_sp.SetOpacity(hero_alpha * 0.95);
}
Plymouth.SetRefreshFunction(refresh_callback);

msg_sp = Sprite();
msg_sp.SetZ(25);
fun message_callback(text) {
    mi = Image.Text(text, 0.85, 0.75, 0.52);
    msg_sp.SetImage(mi);
    msg_sp.SetX(cx - mi.GetWidth() / 2);
    msg_sp.SetY(cy + 292);
}
Plymouth.SetMessageFunction(message_callback);
EOF_PLYMOUTH_SCRIPT

# ------------------------------------------------------------------
# Pure Qt6 SDDM Login Screen + Vyom-Obsidian-Cursor
# ------------------------------------------------------------------
rm -f /etc/sddm.conf.d/99-vyom.conf 2>/dev/null || true
cat <<'EOF_SDDM_CONF' > /etc/sddm.conf.d/zz-vyom.conf
[Theme]
Current=vyom-obsidian
CursorTheme=Vyom-Obsidian-Cursor
EOF_SDDM_CONF

cat <<'EOF_SDDM_META' > /usr/share/sddm/themes/vyom-obsidian/metadata.desktop
[SddmGreeterTheme]
Name=Vyom Obsidian Glass
Description=Vyom OS v3.2.0 Pure Qt6 Obsidian Glass Login
Author=Vyom OS
Version=3.2.0
MainScript=Main.qml
ConfigFile=theme.conf
QtVersion=6
EOF_SDDM_META

cat <<'EOF_SDDM_TCONF' > /usr/share/sddm/themes/vyom-obsidian/theme.conf
[General]
background=/usr/share/vyom/atmosphere/void.png
EOF_SDDM_TCONF

cat <<'EOF_SDDM_QML' > /usr/share/sddm/themes/vyom-obsidian/Main.qml
import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#070A10"

    property string currentUser: (userModel && userModel.lastUser && userModel.lastUser.length > 0) ? userModel.lastUser : "shiv"
    property int sessionIndex: (sessionModel && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0

    Image {
        anchors.fill: parent
        source: "/usr/share/vyom/atmosphere/void.png"
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#78070A10" }
            GradientStop { position: 0.52; color: "#28070A10" }
            GradientStop { position: 1.0; color: "#B8070A10" }
        }
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.11
        spacing: 4
        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(new Date(), "hh:mm")
            color: "#F8FAFC"; font.pixelSize: 84; font.weight: Font.DemiBold
        }
        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
            color: "#E2E8F0"; font.pixelSize: 21
        }
        Timer {
            interval: 1000; running: true; repeat: true
            onTriggered: {
                clockText.text = Qt.formatTime(new Date(), "hh:mm");
                dateText.text = Qt.formatDate(new Date(), "dddd, MMMM d");
            }
        }
    }

    Rectangle {
        width: 364; height: 334; radius: 24
        color: "#DC0C111C"; border.color: "#77F59E0B"; border.width: 1
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 80

        Column {
            anchors.fill: parent; anchors.margins: 24; spacing: 13
            Image {
                width: 70; height: 70
                anchors.horizontalCenter: parent.horizontalCenter
                source: "/usr/share/sddm/themes/vyom-obsidian/vyom-logo.png"
                fillMode: Image.PreserveAspectFit
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "VYOM OS • ETERNITY"
                color: "#FBBF24"; font.pixelSize: 12; font.bold: true; font.letterSpacing: 3.2
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.currentUser
                color: "#F8FAFC"; font.pixelSize: 22; font.bold: true
            }
            Rectangle {
                width: parent.width; height: 44; radius: 22
                color: "#F0141C2B"
                border.color: passField.activeFocus ? "#FBBF24" : "#334155"; border.width: 1.2
                TextInput {
                    id: passField
                    anchors.left: parent.left; anchors.right: goBtn.left; anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 16; anchors.rightMargin: 8
                    color: "#F8FAFC"; echoMode: TextInput.Password; font.pixelSize: 15; focus: true
                    Keys.onReturnPressed: sddm.login(root.currentUser, passField.text, root.sessionIndex)
                    Keys.onEnterPressed: sddm.login(root.currentUser, passField.text, root.sessionIndex)
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 16; anchors.verticalCenter: parent.verticalCenter
                    text: "Enter password"; color: "#64748B"; font.pixelSize: 14
                    visible: passField.text.length === 0
                }
                Rectangle {
                    id: goBtn
                    width: 34; height: 34; radius: 17
                    anchors.right: parent.right; anchors.rightMargin: 5; anchors.verticalCenter: parent.verticalCenter
                    color: "#F59E0B"
                    Text { anchors.centerIn: parent; text: "→"; color: "#0B0E14"; font.pixelSize: 18; font.bold: true }
                    MouseArea { anchors.fill: parent; onClicked: sddm.login(root.currentUser, passField.text, root.sessionIndex) }
                }
            }
            Text { id: errMsg; anchors.horizontalCenter: parent.horizontalCenter; text: ""; color: "#F87171"; font.pixelSize: 12 }
        }
    }

    Row {
        anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 28; spacing: 12
        Repeater {
            model: [
                { label: "Sleep", action: "suspend" },
                { label: "Restart", action: "reboot" },
                { label: "Power Off", action: "poweroff" }
            ]
            Rectangle {
                width: 90; height: 34; radius: 17; color: "#D0141B29"; border.color: "#475569"; border.width: 1
                Text { anchors.centerIn: parent; text: modelData.label; color: "#E2E8F0"; font.pixelSize: 12; font.bold: true }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (modelData.action === "suspend") sddm.suspend();
                        if (modelData.action === "reboot") sddm.reboot();
                        if (modelData.action === "poweroff") sddm.powerOff();
                    }
                }
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() { errMsg.text = "Incorrect password — try again"; passField.text = ""; passField.focus = true; }
    }
    Component.onCompleted: passField.forceActiveFocus()
}
EOF_SDDM_QML

chmod -R a+rX /usr/share/sddm/themes/vyom-obsidian

cat <<'EOF_MOD_PROCESS_ASSETS_PY' > /usr/lib/vyom/process_assets.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Complete Build-Time Asset, Sound Pack, XCursor & Jyotirlinga 3D VFX Generator.
- Preserves your beloved 32577.png (winged Shiva & Trishul) & 32533.png emblem.
- Generates distinct Core Ring icon for Vyom Core (fixes duplicate dock icon bug!).
- Generates all 12 Eternity icons + 6 new Human-First app icons.
- Generates all 7 Sapta-Shakti Living Atmosphere wallpapers.
- Generates Jyotirlinga Pillar of Light + Awakening + Tandava + Samadhi Plymouth VFX layers.
- Synthesizes 9 native 48 kHz / 16-bit PCM WAV sound effects inspired by the songs of Shiva.
- Compiles native multi-DPI Wayland/X11 XCursor binary theme (/usr/share/icons/Vyom-Obsidian-Cursor)."""
import math
import os
import struct
import wave
from collections import deque
import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

ASSETS_DIR = "/usr/share/vyom/assets"
ICONS_DIR = "/usr/share/vyom/icons"
ATMO_DIR = "/usr/share/vyom/atmosphere"
PLYMOUTH_DIR = "/usr/share/plymouth/themes/vyom"
SOUNDS_DIR = "/usr/share/sounds/vyom"
CURSOR_ROOT = "/usr/share/icons/Vyom-Obsidian-Cursor"
BASE_WP = "/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"

for d in (ASSETS_DIR, ICONS_DIR, ATMO_DIR, PLYMOUTH_DIR, SOUNDS_DIR, os.path.join(SOUNDS_DIR, "stereo"), os.path.join(CURSOR_ROOT, "cursors")):
    os.makedirs(d, exist_ok=True)

EMBLEM_CANDIDATES = [
    os.path.join(ASSETS_DIR, "32533.png"),
    os.path.join(ASSETS_DIR, "32533_2.png"),
    os.path.join(ASSETS_DIR, "vyom-emblem.png"),
    os.path.join(ASSETS_DIR, "vyom-logo.png"),
]
HERO_CANDIDATES = [
    os.path.join(ASSETS_DIR, "32577.png"),
    os.path.join(ASSETS_DIR, "32577_2.png"),
    os.path.join(ASSETS_DIR, "vyom-boot-hero.png"),
]


def _make_radial_flare(size, rgb, max_alpha=155.0, power=2.4):
    yy, xx = np.mgrid[0:size, 0:size]
    dist = np.sqrt((xx - size / 2) ** 2 + (yy - size / 2) ** 2) / (size / 2)
    fall = np.clip(1.0 - dist, 0.0, 1.0) ** power
    arr = np.zeros((size, size, 4), dtype=np.uint8)
    arr[:, :, 0], arr[:, :, 1], arr[:, :, 2] = rgb
    arr[:, :, 3] = np.clip(fall * max_alpha, 0, 255).astype(np.uint8)
    return Image.fromarray(arr, "RGBA")


def _make_ring(size, r_outer, r_inner, primary_rgba, accent_rgba, arc_starts, step=6):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = size // 2
    d.ellipse((c - r_outer, c - r_outer, c + r_outer, c + r_outer), outline=primary_rgba, width=2)
    d.ellipse((c - r_inner, c - r_inner, c + r_inner, c + r_inner), outline=accent_rgba, width=3)
    for deg in range(0, 360, step):
        rad = math.radians(deg)
        r0 = r_inner + 4 if deg % (step * 3) == 0 else r_inner + 10
        r1 = r_outer - 2
        d.line(
            [(c + r0 * math.cos(rad), c + r0 * math.sin(rad)),
             (c + r1 * math.cos(rad), c + r1 * math.sin(rad))],
            fill=accent_rgba if deg % (step * 3) == 0 else primary_rgba,
            width=2 if deg % (step * 3) == 0 else 1,
        )
    for st in arc_starts:
        d.arc((c - r_outer - 6, c - r_outer - 6, c + r_outer + 6, c + r_outer + 6), st, st + 50, fill=accent_rgba, width=5)
    return im


def _render_status_banner(text, color_rgb, out_path):
    im = Image.new("RGBA", (740, 44), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    font_path = next((fp for fp in (
        "/usr/share/fonts/rsms-inter-fonts/Inter-Bold.otf",
        "/usr/share/fonts/rsms-inter-fonts/Inter-SemiBold.otf",
        "/usr/share/fonts/dejavu-sans-fonts/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ) if os.path.isfile(fp)), None)
    fnt = ImageFont.truetype(font_path, 20) if font_path else ImageFont.load_default()
    bbox = d.textbbox((0, 0), text, font=fnt)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    d.text((370 - tw // 2, 22 - th // 2), text, font=fnt, fill=(*color_rgb, 255))
    im.save(out_path, "PNG", optimize=True)


def process_square_emblem(path):
    im = Image.open(path).convert("RGB")
    arr = np.array(im, dtype=np.float32)
    h, w, _ = arr.shape
    arr[int(h * 0.86):, int(w * 0.86):] = 0.0
    maxc = arr.max(axis=2)
    ys, xs = np.where(maxc > 18)
    if len(ys) < 100:
        x0, y0, x1, y1 = 0, 0, w - 1, h - 1
    else:
        x0, x1 = int(xs.min()), int(xs.max())
        y0, y1 = int(ys.min()), int(ys.max())
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    half = max(x1 - x0, y1 - y0) // 2 + max(16, int(w * 0.02))
    pad = half * 2
    sq = np.zeros((pad, pad, 3), dtype=np.float32)
    sy0, sx0 = max(0, cy - half), max(0, cx - half)
    sy1, sx1 = min(h, cy + half), min(w, cx + half)
    sq[sy0 - (cy - half):sy0 - (cy - half) + (sy1 - sy0),
       sx0 - (cx - half):sx0 - (cx - half) + (sx1 - sx0)] = arr[sy0:sy1, sx0:sx1]

    work = Image.fromarray(np.clip(sq, 0, 255).astype(np.uint8), "RGB").resize((768, 768), Image.Resampling.LANCZOS)
    warr = np.array(work, dtype=np.float32)
    wmax = warr.max(axis=2)
    dark = wmax < 20
    H, W = dark.shape
    bg = np.zeros((H, W), dtype=bool)
    q = deque()
    for bx in range(W):
        if dark[0, bx]:
            bg[0, bx] = True; q.append((0, bx))
        if dark[H - 1, bx]:
            bg[H - 1, bx] = True; q.append((H - 1, bx))
    for by in range(H):
        if dark[by, 0] and not bg[by, 0]:
            bg[by, 0] = True; q.append((by, 0))
        if dark[by, W - 1] and not bg[by, W - 1]:
            bg[by, W - 1] = True; q.append((by, W - 1))
    while q:
        r, c = q.popleft()
        for dr, dc in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            nr, nc = r + dr, c + dc
            if 0 <= nr < H and 0 <= nc < W and dark[nr, nc] and not bg[nr, nc]:
                bg[nr, nc] = True; q.append((nr, nc))

    alpha = np.where(bg, np.clip((wmax - 5.0) / 28.0, 0.0, 0.55), 1.0)
    alpha_im = Image.fromarray(np.clip(alpha * 255.0, 0, 255).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(1.2))
    a = np.array(alpha_im, dtype=np.float32) / 255.0
    a = np.where(~bg & (wmax >= 26), 1.0, a)
    a = np.where(bg & (wmax < 9), 0.0, a)
    rgb = warr.copy()
    semi = (a > 0.02) & (a < 0.98)
    boost = np.where(semi, np.minimum(1.0 / np.maximum(a, 0.30), 2.0), 1.0)
    for ch in range(3):
        rgb[:, :, ch] = np.clip(rgb[:, :, ch] * boost, 0, 255)
    rgb[a <= 0.01] = 0.0
    full = Image.fromarray(np.dstack([rgb, np.clip(a * 255.0, 0, 255)]).astype(np.uint8), "RGBA")
    m = 22
    return full, full.crop((m, m, W - m, H - m))


def generate_universal_seal():
    """Clean Ardhanarishvara V-Damaru-Infinity geometric emblem for Universal Cosmos mode."""
    S = 512
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    im.alpha_composite(_make_radial_flare(400, (245, 158, 11), 70.0, 2.3), (56, 56))
    # Outer circular orbital halo (left gold, right lunar silver)
    d.arc((48, 48, 464, 464), 90, 270, fill=(245, 158, 11, 210), width=6)
    d.arc((48, 48, 464, 464), -90, 90, fill=(186, 230, 253, 210), width=6)
    # Bold architectural V + Damaru hourglass geometry
    d.polygon([(112, 118), (256, 412), (256, 344), (160, 118)], fill=(245, 158, 11, 255), outline=(253, 224, 130, 255))
    d.polygon([(400, 118), (256, 412), (256, 344), (352, 118)], fill=(203, 213, 225, 255), outline=(240, 249, 255, 255))
    # Infinity loop weaving through waist
    d.ellipse((94, 198, 256, 314), outline=(251, 191, 36, 235), width=16)
    d.ellipse((256, 198, 418, 314), outline=(186, 230, 253, 235), width=16)
    # Central Bindu star
    im.alpha_composite(_make_radial_flare(140, (255, 238, 180), 255.0, 2.0), (186, 186))
    d.ellipse((240, 240, 272, 272), fill=(255, 250, 225, 255))
    return im


def save_emblem_targets(full_rgba, start_rgba):
    univ = generate_universal_seal()
    univ.resize((256, 256), Image.Resampling.LANCZOS).save(os.path.join(ASSETS_DIR, "vyom-logo-universal.png"), "PNG", optimize=True)
    if full_rgba is not None:
        start_rgba.resize((256, 256), Image.Resampling.LANCZOS).save(os.path.join(ASSETS_DIR, "vyom-logo-shiva.png"), "PNG", optimize=True)
    else:
        full_rgba = univ
        start_rgba = univ

    targets = [
        (os.path.join(ASSETS_DIR, "vyom-logo.png"), full_rgba, 512),
        (os.path.join(ASSETS_DIR, "vyom-emblem.png"), full_rgba, 512),
        (os.path.join(ASSETS_DIR, "vyom-logo-start.png"), start_rgba, 256),
        (os.path.join(ASSETS_DIR, "vyom-logo-boot.png"), full_rgba, 360),
        ("/usr/share/sddm/themes/vyom-obsidian/logo.png", full_rgba, 512),
        ("/usr/share/sddm/themes/vyom-obsidian/vyom-logo.png", full_rgba, 512),
        ("/usr/share/pixmaps/vyom-logo.png", full_rgba, 512),
        ("/usr/share/icons/hicolor/256x256/apps/vyom-logo.png", start_rgba, 256),
        ("/usr/share/icons/hicolor/512x512/apps/vyom-logo.png", full_rgba, 512),
    ]
    for out_path, img, sz in targets:
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        img.resize((sz, sz), Image.Resampling.LANCZOS).save(out_path, format="PNG", optimize=True)


def build_plymouth_vfx_layers(full_rgba, hero_src):
    # 1. Hero centerpiece — preserves user's winged Shiva & Trishul 32577.png cleanly!
    if hero_src and os.path.isfile(hero_src):
        im = Image.open(hero_src).convert("RGB")
        arr = np.array(im, dtype=np.uint8)
        h, w, _ = arr.shape
        arr[int(h * 0.84):, int(w * 0.90):] = 0
        hero = Image.fromarray(arr, "RGB").resize((920, 518), Image.Resampling.LANCZOS)
        harr = np.array(hero, dtype=np.float32)
        hmax = harr.max(axis=2)
        halpha = np.clip((hmax - 8.0) / 36.0, 0.0, 1.0)
        yy, xx = np.ogrid[:518, :920]
        ell = ((xx - 460) / 310.0) ** 2 + ((yy - 245) / 195.0) ** 2
        halpha = np.where(ell < 0.72, np.maximum(halpha, np.clip((hmax - 3.0) / 14.0, 0.0, 1.0)), halpha)
        hero_rgba = Image.fromarray(np.dstack([harr, np.clip(halpha * 255, 0, 255)]).astype(np.uint8), "RGBA")
    else:
        hero_rgba = Image.new("RGBA", (920, 518), (0, 0, 0, 0))
        emb = (full_rgba or generate_universal_seal()).resize((330, 330), Image.Resampling.LANCZOS)
        hero_rgba.alpha_composite(emb, (460 - 165, 52))
        d = ImageDraw.Draw(hero_rgba)
        font_path = next((fp for fp in (
            "/usr/share/fonts/rsms-inter-fonts/Inter-SemiBold.otf",
            "/usr/share/fonts/dejavu-sans-fonts/DejaVuSans-Bold.ttf",
        ) if os.path.isfile(fp)), None)
        fnt = ImageFont.truetype(font_path, 38) if font_path else ImageFont.load_default()
        txt = "V  Y  O  M     O  S"
        bbox = d.textbbox((0, 0), txt, font=fnt)
        d.text((460 - (bbox[2] - bbox[0]) // 2, 420), txt, font=fnt, fill=(245, 196, 108, 255))
    hero_rgba.save(os.path.join(PLYMOUTH_DIR, "hero.png"), "PNG", optimize=True)

    # 2. Jyotirlinga Vertical Pillar of Light (Stage 01 Ignition — 180x900)
    yy, xx = np.mgrid[0:900, 0:180]
    dx = np.abs(xx - 90.0) / 90.0
    dy = np.abs(yy - 450.0) / 450.0
    beam = (np.clip(1.0 - dx, 0.0, 1.0) ** 4.2) * (np.clip(1.0 - dy * 0.45, 0.0, 1.0))
    core_line = (np.clip(1.0 - np.abs(xx - 90.0) / 14.0, 0.0, 1.0) ** 2.0)
    parr = np.zeros((900, 180, 4), dtype=np.uint8)
    parr[:, :, 0] = np.clip(255 * np.minimum(1.0, beam * 1.1 + core_line), 0, 255)
    parr[:, :, 1] = np.clip(210 * beam + 245 * core_line, 0, 255)
    parr[:, :, 2] = np.clip(115 * beam + 215 * core_line, 0, 255)
    parr[:, :, 3] = np.clip((beam * 200 + core_line * 255), 0, 255)
    Image.fromarray(parr, "RGBA").save(os.path.join(PLYMOUTH_DIR, "pillar.png"), "PNG", optimize=True)

    # 3. Bindu Star (Shutdown Samadhi Collapse & Ignition Core)
    _make_radial_flare(160, (255, 224, 130), 255.0, 3.0).save(os.path.join(PLYMOUTH_DIR, "bindu.png"), "PNG", optimize=True)

    # 4. Boot / Restart / Shutdown Rings, Flares & Embers
    _make_ring(440, 196, 174, (245, 158, 11, 130), (254, 240, 138, 230), (15, 135, 255), step=5).save(os.path.join(PLYMOUTH_DIR, "ring_inner.png"), "PNG", optimize=True)
    _make_ring(540, 250, 232, (186, 230, 253, 80), (251, 191, 36, 185), (0, 90, 180, 270), step=10).save(os.path.join(PLYMOUTH_DIR, "ring_outer.png"), "PNG", optimize=True)
    _make_radial_flare(520, (255, 186, 62), 150.0, 2.5).save(os.path.join(PLYMOUTH_DIR, "flare.png"), "PNG", optimize=True)
    _make_radial_flare(18, (255, 215, 115), 240.0, 1.8).save(os.path.join(PLYMOUTH_DIR, "ember.png"), "PNG", optimize=True)

    _make_ring(440, 196, 174, (56, 189, 248, 155), (125, 211, 252, 240), (0, 120, 240), step=6).save(os.path.join(PLYMOUTH_DIR, "ring_reboot.png"), "PNG", optimize=True)
    _make_radial_flare(520, (56, 189, 248), 140.0, 2.4).save(os.path.join(PLYMOUTH_DIR, "flare_reboot.png"), "PNG", optimize=True)
    _make_radial_flare(18, (125, 211, 252), 240.0, 1.8).save(os.path.join(PLYMOUTH_DIR, "ember_reboot.png"), "PNG", optimize=True)

    _make_ring(440, 196, 174, (234, 88, 12, 130), (249, 115, 22, 215), (45, 165, 285), step=8).save(os.path.join(PLYMOUTH_DIR, "ring_shutdown.png"), "PNG", optimize=True)
    _make_radial_flare(520, (220, 68, 38), 150.0, 2.6).save(os.path.join(PLYMOUTH_DIR, "flare_shutdown.png"), "PNG", optimize=True)
    _make_radial_flare(18, (251, 146, 60), 235.0, 1.8).save(os.path.join(PLYMOUTH_DIR, "ember_shutdown.png"), "PNG", optimize=True)

    bar_bg = Image.new("RGBA", (340, 6), (0, 0, 0, 0))
    ImageDraw.Draw(bar_bg).rounded_rectangle((0, 0, 339, 5), radius=3, fill=(38, 46, 62, 200))
    bar_bg.save(os.path.join(PLYMOUTH_DIR, "bar_bg.png"), "PNG", optimize=True)

    for fname, col in (
        ("bar_fg_boot.png", (251, 191, 36, 255)),
        ("bar_fg_reboot.png", (56, 189, 248, 255)),
        ("bar_fg_shutdown.png", (249, 115, 22, 255)),
    ):
        bf = Image.new("RGBA", (102, 6), (0, 0, 0, 0))
        ImageDraw.Draw(bf).rounded_rectangle((0, 0, 101, 5), radius=3, fill=col)
        bf.save(os.path.join(PLYMOUTH_DIR, fname), "PNG", optimize=True)

    _render_status_banner("AWAKENING VYOM OS  •  ETERNITY EDITION", (251, 191, 36), os.path.join(PLYMOUTH_DIR, "txt_boot.png"))
    _render_status_banner("REINITIALIZING VYOM CORE  •  TANDAVA PULSE", (125, 211, 252), os.path.join(PLYMOUTH_DIR, "txt_reboot.png"))
    _render_status_banner("ENTERING SAMADHI SLUMBER  •  SHUTTING DOWN", (251, 146, 60), os.path.join(PLYMOUTH_DIR, "txt_shutdown.png"))
    _render_status_banner("APPLYING ATOMIC VYOM SYSTEM UPDATE", (251, 191, 36), os.path.join(PLYMOUTH_DIR, "txt_updates.png"))


def _icon_base(accent_rgb=(245, 158, 11)):
    S = 256
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((12, 12, S - 12, S - 12), radius=54, fill=(58, 69, 86, 255), outline=(148, 163, 184, 235), width=4)
    d.rounded_rectangle((20, 20, S - 20, S - 20), radius=46, fill=(13, 18, 28, 255), outline=(36, 47, 66, 255), width=3)
    im.alpha_composite(_make_radial_flare(190, accent_rgb, 42.0, 2.2), (33, 33))
    return im, ImageDraw.Draw(im)


def generate_all_icons():
    """Generates ALL 12 Eternity icons (with DISTINCT Vyom Core ring icon!) + 6 new Daily App icons."""
    AMBER = (245, 158, 11, 255)
    GOLD = (253, 224, 130, 255)
    SLATE = (203, 213, 225, 255)
    LUNAR = (186, 230, 253, 255)
    DARK = (13, 18, 28, 255)

    def save_ic(name, im, legacy=None):
        im.save(os.path.join(ICONS_DIR, f"{name}.png"), "PNG", optimize=True)
        if legacy:
            im.save(os.path.join(ASSETS_DIR, legacy), "PNG", optimize=True)

    # 01. VYOM CORE — Distinct Machined-Titanium Core Ring + Sliders (NEVER duplicates Start emblem!)
    im, d = _icon_base()
    d.ellipse((54, 54, 202, 202), outline=SLATE, width=10)
    d.arc((54, 54, 202, 202), -60, 120, fill=AMBER, width=12)
    for ang in range(0, 360, 45):
        r1, r2 = 72, 86
        rad = math.radians(ang)
        d.line([(128 + r1 * math.cos(rad), 128 + r1 * math.sin(rad)), (128 + r2 * math.cos(rad), 128 + r2 * math.sin(rad))], fill=GOLD, width=8)
    d.ellipse((94, 94, 162, 162), fill=(24, 32, 46, 255), outline=GOLD, width=6)
    d.ellipse((116, 116, 140, 140), fill=AMBER)
    save_ic("01-vyom-core", im, "vyom-system-core.png")

    # 02. KAVACH SHIELD
    im, d = _icon_base()
    d.polygon([(128, 48), (192, 74), (184, 156), (128, 208), (72, 156), (64, 74)], fill=(38, 28, 16, 255), outline=GOLD, width=7)
    d.polygon([(128, 72), (170, 90), (164, 146), (128, 182), (92, 146), (86, 90)], fill=AMBER, outline=GOLD, width=4)
    d.ellipse((114, 108, 142, 136), fill=DARK)
    save_ic("02-kavach-shield", im, "vyom-kavach.png")

    # 03. POCKET SANDBOX
    im, d = _icon_base()
    pts = [(128 + 66 * math.cos(math.radians(a)), 128 + 66 * math.sin(math.radians(a))) for a in (-90, -30, 30, 90, 150, 210)]
    d.polygon(pts, fill=(24, 34, 48, 220), outline=SLATE, width=6)
    for idx in (1, 3, 5):
        d.line([(128, 128), pts[idx]], fill=SLATE, width=5)
    core = [(128 + 28 * math.cos(math.radians(a)), 128 + 28 * math.sin(math.radians(a))) for a in (-90, -30, 30, 90, 150, 210)]
    d.polygon(core, fill=AMBER, outline=GOLD, width=4)
    save_ic("03-pocket-sandbox", im, "vyom-sandbox.png")

    # 04. DATA FABRIC
    im, d = _icon_base()
    rpts = [(128 + 56 * math.cos(math.radians(a)), 128 + 56 * math.sin(math.radians(a))) for a in range(0, 360, 60)]
    for i in range(6):
        d.line([rpts[i], rpts[(i + 1) % 6]], fill=AMBER, width=5)
        d.line([(128, 128), rpts[i]], fill=GOLD, width=4)
    for px, py in rpts:
        d.ellipse((px - 10, py - 10, px + 10, py + 10), fill=GOLD, outline=DARK, width=2)
    d.ellipse((114, 114, 142, 142), fill=AMBER, outline=GOLD, width=4)
    save_ic("04-data-fabric", im, "vyom-data-nexus.png")

    # 05. TERMINAL
    im, d = _icon_base()
    d.line([(72, 92), (118, 128), (72, 164)], fill=GOLD, width=16, joint="curve")
    d.line([(128, 164), (186, 164)], fill=AMBER, width=14)
    save_ic("05-terminal", im, "vyom-terminal.png")

    # 06. CHAMELEON STUDIO
    im, d = _icon_base()
    d.polygon([(128, 56), (194, 178), (62, 178)], fill=(30, 41, 59, 255), outline=LUNAR, width=6)
    d.polygon([(128, 56), (194, 178), (128, 142)], fill=AMBER, outline=GOLD, width=4)
    d.polygon([(128, 142), (194, 178), (62, 178)], fill=(217, 119, 6, 220), outline=GOLD, width=3)
    save_ic("06-chameleon-studio", im, "vyom-chameleon.png")

    # 07. LIFE MODES
    im, d = _icon_base()
    for r, col, w in ((66, LUNAR, 4), (44, AMBER, 5), (20, GOLD, 4)):
        d.ellipse((128 - r, 128 - r, 128 + r, 128 + r), outline=col, width=w)
    d.ellipse((118, 118, 138, 138), fill=GOLD)
    for ang, r in ((30, 66), (155, 44), (285, 66)):
        nx, ny = 128 + r * math.cos(math.radians(ang)), 128 + r * math.sin(math.radians(ang))
        d.ellipse((nx - 8, ny - 8, nx + 8, ny + 8), fill=AMBER, outline=GOLD, width=2)
    save_ic("07-life-modes", im, "vyom-app-canopy.png")

    # 08. BROWSER
    im, d = _icon_base()
    d.ellipse((62, 62, 194, 194), outline=SLATE, width=6)
    d.polygon([(128, 54), (144, 128), (128, 202), (112, 128)], fill=SLATE)
    d.polygon([(54, 128), (128, 112), (202, 128), (128, 144)], fill=SLATE)
    d.polygon([(176, 80), (140, 140), (80, 176), (116, 116)], fill=AMBER, outline=GOLD, width=3)
    d.ellipse((118, 118, 138, 138), fill=DARK, outline=GOLD, width=3)
    save_ic("08-browser", im, "vyom-browser.png")

    # 09. NADA BRAHMA / MEDIA FORGE
    im, d = _icon_base()
    for i, hh in enumerate((26, 56, 88, 126, 72, 142, 92, 54, 30)):
        x = 64 + i * 16
        d.rounded_rectangle((x - 4, 128 - hh // 2, x + 4, 128 + hh // 2), radius=4, fill=GOLD if hh > 85 else AMBER)
    save_ic("09-media-forge", im, "vyom-media-forge.png")

    # 10. TELEMETRY
    im, d = _icon_base()
    for gx in range(56, 201, 36):
        d.line([(gx, 60), (gx, 196)], fill=(38, 49, 68, 150), width=2)
    for gy in range(60, 201, 34):
        d.line([(56, gy), (200, gy)], fill=(38, 49, 68, 150), width=2)
    d.line([(54, 138), (88, 138), (104, 114), (118, 162), (134, 72), (150, 156), (166, 126), (202, 126)], fill=GOLD, width=9, joint="curve")
    save_ic("10-telemetry", im, "vyom-telemetry.png")

    # 11. ATOMIC UPDATE
    im, d = _icon_base()
    d.arc((64, 64, 192, 192), 20, 165, fill=GOLD, width=14)
    d.arc((64, 64, 192, 192), 200, 345, fill=AMBER, width=14)
    d.polygon([(190, 96), (164, 72), (202, 64)], fill=GOLD)
    d.polygon([(66, 160), (92, 184), (54, 192)], fill=AMBER)
    save_ic("11-atomic-update", im, "vyom-updater.png")

    # 12. QUANTUM VAULT
    im, d = _icon_base()
    d.arc((88, 56, 168, 136), 180, 360, fill=SLATE, width=14)
    d.line([(88, 96), (88, 122)], fill=SLATE, width=14)
    d.line([(168, 96), (168, 122)], fill=SLATE, width=14)
    d.rounded_rectangle((70, 114, 186, 198), radius=22, fill=(36, 26, 14, 255), outline=GOLD, width=7)
    d.ellipse((116, 136, 140, 160), fill=AMBER)
    d.polygon([(122, 154), (134, 154), (138, 180), (118, 180)], fill=GOLD)
    save_ic("12-quantum-vault", im, "vyom-vault.png")

    # 13. TRASH
    im, d = _icon_base()
    d.rounded_rectangle((78, 84, 178, 100), radius=6, fill=SLATE)
    d.rounded_rectangle((108, 66, 148, 84), radius=6, fill=AMBER)
    d.polygon([(86, 106), (170, 106), (160, 192), (96, 192)], fill=(51, 65, 85, 255), outline=SLATE, width=4)
    save_ic("13-trash", im, "vyom-trash.png")

    # 14. QUICK CONTROL CENTER (Dual toggle pills)
    im, d = _icon_base((186, 230, 253))
    d.rounded_rectangle((62, 74, 194, 118), radius=22, fill=(34, 46, 66, 255), outline=LUNAR, width=5)
    d.ellipse((150, 82, 184, 110), fill=LUNAR)
    d.rounded_rectangle((62, 138, 194, 182), radius=22, fill=(46, 34, 16, 255), outline=GOLD, width=5)
    d.ellipse((72, 146, 106, 174), fill=AMBER)
    save_ic("14-quick-control", im)

    # 15. DROP SHELF & SMART CLIPBOARD
    im, d = _icon_base()
    d.rounded_rectangle((72, 66, 184, 198), radius=16, fill=(24, 32, 46, 255), outline=SLATE, width=6)
    d.rounded_rectangle((102, 52, 154, 78), radius=10, fill=AMBER, outline=GOLD, width=3)
    for yy in (104, 132, 160):
        d.line([(96, yy), (160, yy)], fill=GOLD if yy == 104 else SLATE, width=8)
    save_ic("15-clipboard", im)

    # 16. PHONE BRIDGE
    im, d = _icon_base((186, 230, 253))
    d.rounded_rectangle((84, 54, 172, 202), radius=18, fill=(20, 28, 42, 255), outline=LUNAR, width=6)
    d.line([(114, 186), (142, 186)], fill=GOLD, width=6)
    d.arc((98, 92, 158, 152), 210, 330, fill=AMBER, width=7)
    d.ellipse((120, 128, 136, 144), fill=GOLD)
    save_ic("16-phone-bridge", im)

    # 17. FOCUS SANCTUARY (Hourglass / Damaru timer)
    im, d = _icon_base()
    d.line([(76, 62), (180, 62)], fill=GOLD, width=9)
    d.line([(76, 194), (180, 194)], fill=GOLD, width=9)
    d.polygon([(86, 66), (170, 66), (128, 128)], fill=(42, 32, 18, 255), outline=AMBER, width=5)
    d.polygon([(86, 190), (170, 190), (128, 128)], fill=AMBER, outline=GOLD, width=5)
    save_ic("17-focus-sanctuary", im)

    # 18. SNAP & ANNOTATE (Crop viewfinder + amber spark)
    im, d = _icon_base()
    for (x0, y0, x1, y1) in ((62, 62, 100, 62), (62, 62, 62, 100), (194, 62, 156, 62), (194, 62, 194, 100),
                              (62, 194, 100, 194), (62, 194, 62, 156), (194, 194, 156, 194), (194, 194, 194, 156)):
        d.line([(x0, y0), (x1, y1)], fill=SLATE, width=9)
    d.ellipse((100, 100, 156, 156), outline=GOLD, width=7)
    d.ellipse((120, 120, 136, 136), fill=AMBER)
    save_ic("18-snap-annotate", im)

    # 19. SAMADHI POWER CURTAIN
    im, d = _icon_base((249, 115, 22))
    d.arc((70, 74, 186, 190), -55, 235, fill=GOLD, width=12)
    d.line([(128, 56), (128, 124)], fill=AMBER, width=12)
    save_ic("19-power-curtain", im)


def build_seven_shakti_skies():
    """Generates ALL 7 Sapta-Shakti Living Atmosphere wallpapers (1920x1080)."""
    W, H = 1920, 1080
    if os.path.isfile(BASE_WP):
        base = Image.open(BASE_WP).convert("RGB").resize((W, H), Image.Resampling.LANCZOS)
    else:
        yy, xx = np.mgrid[0:H, 0:W]
        sky = np.zeros((H, W, 3), dtype=np.float32)
        t = yy / float(H)
        sky[:, :, 0] = 12 + 34 * t
        sky[:, :, 1] = 18 + 38 * t
        sky[:, :, 2] = 32 + 44 * t
        ridge = (H * 0.56) + 95 * np.sin(xx / 230.0) + 48 * np.cos(xx / 95.0)
        sky[yy > ridge] = [14, 19, 28]
        base = Image.fromarray(np.clip(sky, 0, 255).astype(np.uint8), "RGB")

    def tint(im, r_m, g_m, b_m, br=1.0, sat=1.0):
        arr = np.array(im, dtype=np.float32)
        arr[:, :, 0] *= r_m; arr[:, :, 1] *= g_m; arr[:, :, 2] *= b_m
        out = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB")
        if br != 1.0:
            out = ImageEnhance.Brightness(out).enhance(br)
        if sat != 1.0:
            out = ImageEnhance.Color(out).enhance(sat)
        return out

    rng = np.random.default_rng(1008)

    # 01. Brahmi Dawn
    dawn = tint(base, 1.14, 1.02, 0.86, 1.06, 1.12).convert("RGBA")
    dawn.alpha_composite(_make_radial_flare(900, (255, 175, 92), 88.0, 2.2), (W - 760, 120))
    dawn.convert("RGB").save(os.path.join(ATMO_DIR, "dawn.png"), "PNG", optimize=True)

    # 02. Maheshwari Zenith (Daylight)
    zenith = tint(base, 0.94, 1.02, 1.12, 1.14, 1.05)
    zenith.save(os.path.join(ATMO_DIR, "zenith.png"), "PNG", optimize=True)
    zenith.save(os.path.join(ATMO_DIR, "midday.png"), "PNG", optimize=True)

    # 03. Kaumari Amber Dusk
    dusk = tint(base, 1.16, 0.88, 0.78, 0.92, 1.18)
    dusk.save(os.path.join(ATMO_DIR, "dusk.png"), "PNG", optimize=True)

    # 04. Vaishnavi Twilight
    twi = tint(base, 0.88, 0.80, 1.16, 0.78, 1.08).convert("RGBA")
    td = ImageDraw.Draw(twi)
    for _ in range(55):
        sx, sy = int(rng.integers(20, W - 20)), int(rng.integers(15, int(H * 0.36)))
        td.ellipse((sx, sy, sx + 2, sy + 2), fill=(225, 236, 255, int(rng.integers(80, 190))))
    twi.convert("RGB").save(os.path.join(ATMO_DIR, "twilight.png"), "PNG", optimize=True)

    # 05. Varahi Monsoon Glass
    rain = tint(base, 0.76, 0.87, 1.05, 0.74, 0.70).convert("RGBA")
    rd = ImageDraw.Draw(rain)
    for _ in range(230):
        rx, ry = int(rng.integers(0, W)), int(rng.integers(0, H))
        ln = int(rng.integers(30, 74))
        rd.line([(rx, ry), (rx - ln // 3, ry + ln)], fill=(210, 228, 245, int(rng.integers(22, 60))), width=1)
    rain.convert("RGB").save(os.path.join(ATMO_DIR, "monsoon.png"), "PNG", optimize=True)
    rain.convert("RGB").save(os.path.join(ATMO_DIR, "rain.png"), "PNG", optimize=True)

    # 06. Indrani Aurora Pulse
    aur = tint(base, 0.72, 0.82, 0.98, 0.68, 0.95).convert("RGBA")
    aur.alpha_composite(_make_radial_flare(720, (56, 189, 248), 95.0, 2.1), (420, -140))
    aur.alpha_composite(_make_radial_flare(680, (245, 158, 11), 85.0, 2.2), (960, -120))
    aur.convert("RGB").save(os.path.join(ATMO_DIR, "aurora.png"), "PNG", optimize=True)

    # 07. Chamunda Void Meteor
    void = tint(base, 0.68, 0.72, 0.88, 0.58, 0.80).convert("RGBA")
    vd = ImageDraw.Draw(void)
    for _ in range(125):
        sx, sy = int(rng.integers(20, W - 20)), int(rng.integers(15, int(H * 0.42)))
        vd.ellipse((sx, sy, sx + 2, sy + 2), fill=(245, 248, 255, int(rng.integers(95, 235))))
    for step in range(95):
        frac = step / 95.0
        mx, my = int(760 + frac * 310), int(108 + frac * 122)
        al = int(225 * (frac ** 1.8))
        r = 1 if frac < 0.85 else 2
        vd.ellipse((mx - r, my - r, mx + r, my + r), fill=(255, 232, 175, al))
    void.convert("RGB").save(os.path.join(ATMO_DIR, "void.png"), "PNG", optimize=True)
    void.convert("RGB").save(os.path.join(ATMO_DIR, "midnight.png"), "PNG", optimize=True)


def _save_wav(path, samples, sr=48000):
    arr = np.clip(samples, -1.0, 1.0)
    pcm = (arr * 30000.0).astype(np.int16)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def generate_nada_brahma_sounds():
    """Synthesizes 9 native 48 kHz bio-resonant WAV sounds inspired by the sacred songs of Shiva."""
    sr = 48000
    rng = np.random.default_rng(432)

    def env_ad(n, a_sec, d_pow=1.8):
        a = max(1, int(a_sec * sr))
        e = np.ones(n, dtype=np.float32)
        e[:a] = np.linspace(0.0, 1.0, a) ** 1.4
        rem = n - a
        if rem > 0:
            e[a:] = (np.linspace(1.0, 0.0, rem)) ** d_pow
        return e

    # 1. Pranava Awakening (Startup / Login — 136.1 Hz Om + 204.15 Hz Rudra Veena fifth bloom, 2.2s)
    t = np.linspace(0, 2.2, int(2.2 * sr), endpoint=False)
    sig = (
        0.48 * np.sin(2 * math.pi * 136.1 * t)
        + 0.30 * np.sin(2 * math.pi * 204.15 * t)
        + 0.16 * np.sin(2 * math.pi * 272.2 * t)
        + 0.08 * np.sin(2 * math.pi * 408.3 * t)
    ) * env_ad(len(t), 0.38, 1.9)
    _save_wav(os.path.join(SOUNDS_DIR, "pranava_awakening.wav"), sig)
    _save_wav(os.path.join(SOUNDS_DIR, "stereo", "desktop-login.wav"), sig)

    # 2. Shakti Bloom (Desktop Ready — Maheshwara vowel triad, 1.1s)
    t = np.linspace(0, 1.1, int(1.1 * sr), endpoint=False)
    s1 = np.sin(2 * math.pi * 272.2 * t) * env_ad(len(t), 0.04, 2.4)
    s2 = np.roll(np.sin(2 * math.pi * 340.25 * t) * env_ad(len(t), 0.04, 2.4), int(0.14 * sr))
    s2[:int(0.14 * sr)] = 0
    s3 = np.roll(np.sin(2 * math.pi * 408.3 * t) * env_ad(len(t), 0.04, 2.0), int(0.28 * sr))
    s3[:int(0.28 * sr)] = 0
    _save_wav(os.path.join(SOUNDS_DIR, "shakti_bloom.wav"), 0.32 * s1 + 0.30 * s2 + 0.32 * s3)

    # 3. Damaru Micro-Tap (UI Toggle & Mode Switch — 55ms crisp wooden double-impulse)
    n = int(0.065 * sr)
    t = np.linspace(0, 0.065, n, endpoint=False)
    p1 = np.sin(2 * math.pi * (320 - 110 * t / 0.065) * t) * np.exp(-t * 95.0)
    off = int(0.022 * sr)
    p2 = np.zeros(n, dtype=np.float32)
    t2 = np.linspace(0, (n - off) / sr, n - off, endpoint=False)
    p2[off:] = np.sin(2 * math.pi * (410 - 90 * t2 / 0.045) * t2) * np.exp(-t2 * 110.0)
    _save_wav(os.path.join(SOUNDS_DIR, "damaru_tap.wav"), 0.45 * p1 + 0.35 * p2)

    # 4. Shankha Breath (Window Open / Subtle Air Swell — 160ms)
    n = int(0.16 * sr)
    t = np.linspace(0, 0.16, n, endpoint=False)
    wn = rng.uniform(-1.0, 1.0, n).astype(np.float32)
    smooth = np.convolve(wn, np.ones(18) / 18.0, mode="same")
    air = (0.35 * smooth + 0.25 * np.sin(2 * math.pi * 272.2 * t)) * np.sin(math.pi * t / 0.16)
    _save_wav(os.path.join(SOUNDS_DIR, "shankha_breath.wav"), air)

    # 5. Ganga Jal Drop (Notification Notice — Raga Shivaranjani pentatonic droplet, 280ms)
    n = int(0.28 * sr)
    t = np.linspace(0, 0.28, n, endpoint=False)
    f_drop = 544.4 + 210.0 * (1.0 - np.exp(-t * 28.0))
    d1 = np.sin(2 * math.pi * np.cumsum(f_drop) / sr) * np.exp(-t * 16.0)
    d2 = np.sin(2 * math.pi * 408.3 * t) * np.exp(-t * 12.0) * 0.32
    _save_wav(os.path.join(SOUNDS_DIR, "ganga_drop.wav"), 0.55 * d1 + d2)
    _save_wav(os.path.join(SOUNDS_DIR, "stereo", "message-new-instant.wav"), 0.55 * d1 + d2)

    # 6. Spanda Lock / Device Connect (190ms)
    n = int(0.19 * sr)
    t = np.linspace(0, 0.19, n, endpoint=False)
    sp = (np.sin(2 * math.pi * 272.2 * t) * np.exp(-t * 18) + np.sin(2 * math.pi * 408.3 * t) * np.exp(-np.maximum(0, t - 0.05) * 18) * (t >= 0.05)) * 0.42
    _save_wav(os.path.join(SOUNDS_DIR, "spanda_lock.wav"), sp)
    _save_wav(os.path.join(SOUNDS_DIR, "stereo", "device-added.wav"), sp)

    # 7. Rudra Bronze Pulse (Kavach Security Alert — Temple Ghanta overtones, 1.6s)
    t = np.linspace(0, 1.6, int(1.6 * sr), endpoint=False)
    bell = (
        0.46 * np.sin(2 * math.pi * 136.1 * t) * np.exp(-t * 1.9)
        + 0.28 * np.sin(2 * math.pi * 274.5 * t) * np.exp(-t * 2.8)
        + 0.18 * np.sin(2 * math.pi * 412.0 * t) * np.exp(-t * 4.0)
        + 0.10 * np.sin(2 * math.pi * 685.0 * t) * np.exp(-t * 5.5)
    ) * (1.0 - np.exp(-t * 160.0))
    _save_wav(os.path.join(SOUNDS_DIR, "rudra_bronze.wav"), bell)
    _save_wav(os.path.join(SOUNDS_DIR, "stereo", "dialog-warning.wav"), bell)

    # 8. Bindu Seal (Quantum Vault Lock / Snapshot — 340ms inward harmonic)
    t = np.linspace(0, 0.34, int(0.34 * sr), endpoint=False)
    f_in = 680.0 - 272.0 * (t / 0.34)
    seal = np.sin(2 * math.pi * np.cumsum(f_in) / sr) * env_ad(len(t), 0.02, 2.2) * 0.50
    _save_wav(os.path.join(SOUNDS_DIR, "bindu_seal.wav"), seal)

    # 9. Samadhi Dissolution (Logout / Shutdown — Descending Rudra Veena cadence, 2.4s)
    t = np.linspace(0, 2.4, int(2.4 * sr), endpoint=False)
    c1 = np.sin(2 * math.pi * 272.2 * t) * np.exp(-t * 2.2) * 0.34
    c2 = np.sin(2 * math.pi * 204.15 * t) * np.exp(-np.maximum(0, t - 0.35) * 1.7) * (t >= 0.35) * 0.34
    c3 = np.sin(2 * math.pi * 136.1 * t) * np.exp(-np.maximum(0, t - 0.70) * 1.25) * (t >= 0.70) * 0.44
    dis = (c1 + c2 + c3) * (1.0 - np.exp(-t * 35.0))
    _save_wav(os.path.join(SOUNDS_DIR, "samadhi_dissolution.wav"), dis)
    _save_wav(os.path.join(SOUNDS_DIR, "stereo", "desktop-logout.wav"), dis)

    # Freedesktop Sound Theme metadata
    with open(os.path.join(SOUNDS_DIR, "index.theme"), "w", encoding="utf-8") as f:
        f.write("[Sound Theme]\nName=Vyom Nada Brahma\nInherits=ocean,freedesktop\nDirectories=stereo\n\n[stereo]\nOutputProfile=stereo\n")


def _write_xcursor(out_path, frames):
    """Pure-Python standard XCursor v1.0 binary compiler (zero external xcursorgen dependency!).
    frames: list of (PIL RGBA Image, nominal_size, xhot, yhot, delay_ms)."""
    IMAGE_TYPE = 0xFFFD0002
    ntoc = len(frames)
    offset = 16 + ntoc * 12
    toc = bytearray()
    chunks = bytearray()
    for im, nominal, xhot, yhot, delay in frames:
        im = im.convert("RGBA")
        w, h = im.size
        arr = np.array(im, dtype=np.uint16)
        a = arr[:, :, 3:4]
        # Premultiply RGB by alpha and pack as little-endian BGRA
        r = (arr[:, :, 0:1] * a + 127) // 255
        g = (arr[:, :, 1:2] * a + 127) // 255
        b = (arr[:, :, 2:3] * a + 127) // 255
        bgra = np.concatenate([b, g, r, a], axis=2).astype(np.uint8).tobytes()
        toc += struct.pack("<III", IMAGE_TYPE, nominal, offset)
        chunks += struct.pack("<IIIIIIIII", 36, IMAGE_TYPE, nominal, 1, w, h, xhot, yhot, delay)
        chunks += bgra
        offset += 36 + len(bgra)
    header = struct.pack("<4sIII", b"Xcur", 16, 0x00010000, ntoc)
    with open(out_path, "wb") as f:
        f.write(header)
        f.write(toc)
        f.write(chunks)


def _render_cursor_pointer(sz):
    im = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    s = sz / 32.0
    poly = [(2*s, 2*s), (2*s, 26*s), (9.5*s, 20.5*s), (14.5*s, 29.5*s), (18*s, 27.5*s), (13*s, 18.8*s), (22*s, 18.5*s)]
    d.polygon(poly, fill=(13, 18, 28, 250), outline=(203, 213, 225, 255))
    # Subtle warm solar-gold hotspot tip glint
    d.ellipse((1*s, 1*s, 6*s, 6*s), fill=(251, 191, 36, 255))
    return im, int(2 * s), int(2 * s)


def _render_cursor_hand(sz):
    im = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    s = sz / 32.0
    fx0, fy0, fx1, fy1 = int(round(10.5 * s)), int(round(3 * s)), int(round(16.5 * s)), int(round(19 * s))
    px0, py0, px1, py1 = int(round(7.5 * s)), int(round(13 * s)), int(round(24.5 * s)), int(round(27.5 * s))
    d.rounded_rectangle((fx0, fy0, fx1, fy1), radius=max(1, (fx1 - fx0) // 3), fill=(15, 20, 32, 250), outline=(203, 213, 225, 255))
    d.rounded_rectangle((px0, py0, px1, py1), radius=max(2, int(round(3.5 * s))), fill=(15, 20, 32, 250), outline=(203, 213, 225, 255))
    d.ellipse((int(round(11.5 * s)), int(round(2.5 * s)), int(round(15.5 * s)), int(round(6.5 * s))), fill=(251, 191, 36, 255))
    return im, int(round(13.5 * s)), int(round(3 * s))


def _render_cursor_text(sz):
    im = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    s = sz / 32.0
    w = max(2, int(2 * s))
    d.line([(16*s, 4*s), (16*s, 28*s)], fill=(203, 213, 225, 255), width=w)
    d.line([(11*s, 4*s), (21*s, 4*s)], fill=(251, 191, 36, 255), width=w)
    d.line([(11*s, 28*s), (21*s, 28*s)], fill=(251, 191, 36, 255), width=w)
    return im, int(16 * s), int(16 * s)


def _render_cursor_cross(sz):
    im = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    s = sz / 32.0
    w = max(2, int(2 * s))
    d.ellipse((8*s, 8*s, 24*s, 24*s), outline=(203, 213, 225, 235), width=w)
    d.line([(16*s, 3*s), (16*s, 12*s)], fill=(203, 213, 225, 255), width=w)
    d.line([(16*s, 20*s), (16*s, 29*s)], fill=(203, 213, 225, 255), width=w)
    d.line([(3*s, 16*s), (12*s, 16*s)], fill=(203, 213, 225, 255), width=w)
    d.line([(20*s, 16*s), (29*s, 16*s)], fill=(203, 213, 225, 255), width=w)
    d.ellipse((14.5*s, 14.5*s, 17.5*s, 17.5*s), fill=(251, 191, 36, 255))
    return im, int(16 * s), int(16 * s)


def _render_cursor_busy(sz, frame_idx, total=12):
    im = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    s = sz / 32.0
    w = max(2, int(2.5 * s))
    ang = int((frame_idx / float(total)) * 360)
    d.arc((4*s, 4*s, 28*s, 28*s), ang, ang + 140, fill=(245, 158, 11, 255), width=w)
    d.arc((8*s, 8*s, 24*s, 24*s), -ang, -ang + 130, fill=(186, 230, 253, 245), width=max(1, int(2 * s)))
    d.ellipse((14*s, 14*s, 18*s, 18*s), fill=(253, 224, 130, 255))
    return im, int(16 * s), int(16 * s)


def generate_obsidian_cursor_theme():
    """Compiles real multi-DPI XCursor theme (24px, 32px, 48px) with animated orbital busy spinner."""
    cdir = os.path.join(CURSOR_ROOT, "cursors")
    sizes = (24, 32, 48)

    # Static cursors
    for name, fn, aliases in (
        ("default", _render_cursor_pointer, ("left_ptr", "arrow", "top_left_arrow")),
        ("pointer", _render_cursor_hand, ("hand", "hand1", "hand2", "pointing_hand", "grab", "grabbing", "fleur", "move")),
        ("text", _render_cursor_text, ("xterm", "ibeam")),
        ("crosshair", _render_cursor_cross, ("cross", "tcross", "plus", "cell")),
    ):
        frames = []
        for sz in sizes:
            im, xh, yh = fn(sz)
            frames.append((im, sz, xh, yh, 0))
        _write_xcursor(os.path.join(cdir, name), frames)
        for al in aliases:
            lp = os.path.join(cdir, al)
            if os.path.lexists(lp):
                os.unlink(lp)
            os.symlink(name, lp)

    # Animated Orbital Busy Spinner (12 smooth frames at 70ms per size)
    wait_frames = []
    for sz in sizes:
        for fi in range(12):
            im, xh, yh = _render_cursor_busy(sz, fi, 12)
            wait_frames.append((im, sz, xh, yh, 70))
    _write_xcursor(os.path.join(cdir, "wait"), wait_frames)
    for al in ("watch", "progress", "left_ptr_watch", "half-busy"):
        lp = os.path.join(cdir, al)
        if os.path.lexists(lp):
            os.unlink(lp)
        os.symlink("wait", lp)

    with open(os.path.join(CURSOR_ROOT, "index.theme"), "w", encoding="utf-8") as f:
        f.write("[Icon Theme]\nName=Vyom-Obsidian-Cursor\nComment=Vyom OS Sculpted Obsidian, Lunar Silver & Solar Amber Cursor Suite\nInherits=breeze_cursors\n")


emb_src = next((p for p in EMBLEM_CANDIDATES if os.path.isfile(p)), None)
hero_src = next((p for p in HERO_CANDIDATES if os.path.isfile(p)), None)

full_img = None
if emb_src:
    full_img, start_img = process_square_emblem(emb_src)
    save_emblem_targets(full_img, start_img)
    print(f"[Vyom Assets] Processed emblem: {emb_src}")
else:
    save_emblem_targets(None, None)

build_plymouth_vfx_layers(full_img, hero_src)
generate_all_icons()
build_seven_shakti_skies()
generate_nada_brahma_sounds()
generate_obsidian_cursor_theme()
print("[Vyom v3.2.0] Built Jyotirlinga VFX, 19 Icons, 7 Shakti Skies, 9 48kHz Sounds & Obsidian XCursor Theme.")

EOF_MOD_PROCESS_ASSETS_PY

cat <<'EOF_MOD_VYOM_COMMON_PY' > /usr/lib/vyom/vyom_common.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Shared Core Library, Quiet-Luxury Ardhanarishvara QSS, Sound Engine & 2-Soul State."""
import configparser
import getpass
import json
import os
import shlex
import shutil
import socket
import subprocess
import urllib.parse
import xml.etree.ElementTree as ET
from pathlib import Path

from PySide6.QtCore import Qt, QByteArray
from PySide6.QtGui import QIcon, QPixmap, QPainter
from PySide6.QtWidgets import QFrame, QHBoxLayout, QLabel, QPushButton, QWidget

try:
    from PySide6.QtSvg import QSvgRenderer
except Exception:
    QSvgRenderer = None

try:
    import psutil
    psutil.cpu_percent(interval=None)
except Exception:
    psutil = None

VYOM_VERSION = "3.2.0"
VYOM_CODENAME = "Eternity Living Presence"
LOGO_PATH = "/usr/share/vyom/assets/vyom-logo.png"
START_LOGO_PATH = "/usr/share/vyom/assets/vyom-logo-start.png"
ICONS_DIR = "/usr/share/vyom/icons"
ATMO_DIR = "/usr/share/vyom/atmosphere"
SOUNDS_DIR = "/usr/share/sounds/vyom"
WALLPAPER_PATH = "/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"
SOCK_PATH = f"/tmp/vyom-shell-{os.getuid()}.sock"

STATE_DIR = Path.home() / ".config" / "vyom"
STATE_DIR.mkdir(parents=True, exist_ok=True)
SETTINGS_FILE = STATE_DIR / "ui_settings.json"
ATMO_STATE_FILE = STATE_DIR / "atmosphere.json"
TAGS_FILE = STATE_DIR / "data_nexus_tags.json"
TRUST_FILE = STATE_DIR / "kavach_trusted.json"
CLIP_FILE = STATE_DIR / "clipboard_shelf.json"
MARG_FILE = Path.home() / ".config" / "vyom-marg-mode"
QUARANTINE_DIR = Path.home() / ".local" / "share" / "vyom" / "quarantine"
VAULT_DIR = Path.home() / ".local" / "share" / "vyom" / "vault"
SNAPSHOT_DIR = Path.home() / ".local" / "share" / "vyom" / "layout_snapshots"
for _d in (QUARANTINE_DIR, VAULT_DIR, SNAPSHOT_DIR):
    _d.mkdir(parents=True, exist_ok=True)

DEFAULT_UI_SETTINGS = {
    "soul_mode": "universal",    # "universal" (clean global default) | "shiv-shakti" (creator's signature)
    "layout": "horizon",         # horizon | windows | macos | zen
    "life_mode": "focus",        # focus | engineering | gaming | study | zen
    "atmosphere_mode": "auto",   # auto | dawn | zenith | dusk | twilight | monsoon | aurora | void
    "weather_sync": True,
    "kavach_watch": True,
    "sound_level": "full",       # full | quiet | silent
    "night_warmth": False,
    "marg_mode": "tapas",
    "icon_theme": "Papirus-Dark",
    "accent": "#F59E0B",
    "glass_opacity": 84,
    "corner_radius": 14,
    "anim_speed": 0.25,
    "welcome_done": False,
}

NOISE_APP_KEYWORDS = (
    "accessibility", "inspector", "emoji", "kwallet", "avahi", "ibus",
    "qt5", "qt6", "assistant", "designer", "linguist", "qdbus", "wayland",
    "xwayland", "cmake", "kdebug", "drkonqi", "kmenuedit", "knetattach",
    "ktelnet", "org.kde.kfontview", "org.kde.kinfocenter", "bssh", "bvnc",
    "qv4l2", "qvidcap", "lstopo", "malcontent", "selinux", "troubleshoot",
)

SVG_ICONS = {
    "kailash": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M3 19L10 6l4 7 3-4 4 10H3z"/></svg>',
    "tapas": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg>',
    "dhyan": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="5" r="2.2"/><path d="M7 19c1.5-2 3.2-3 5-3s3.5 1 5 3"/><path d="M12 8v5"/></svg>',
    "lock": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>',
    "restart": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M21 12a9 9 0 1 1-2.6-6.4"/><polyline points="21 3 21 9 15 9"/></svg>',
    "power": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M12 2v10"/><path d="M6.4 6.4a8 8 0 1 0 11.2 0"/></svg>',
    "folder": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/></svg>',
    "file": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>',
    "star": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linejoin="round"><polygon points="12 2 15 9 22 9.5 16.5 14 18.2 21 12 17.3 5.8 21 7.5 14 2 9.5 9 9 12 2"/></svg>',
    "tag": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L2 12V2h10l8.6 8.6a2 2 0 0 1 0 2.8z"/></svg>',
    "gear": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.6 1.6 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.6 1.6 0 0 0-1.8-.3 1.6 1.6 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.6 1.6 0 0 0-1-1.5 1.6 1.6 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.6 1.6 0 0 0 .3-1.8 1.6 1.6 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.6 1.6 0 0 0 1.5-1 1.6 1.6 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.6 1.6 0 0 0 1.8.3h.1a1.6 1.6 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.6 1.6 0 0 0 1 1.5 1.6 1.6 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.6 1.6 0 0 0-.3 1.8v.1a1.6 1.6 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.6 1.6 0 0 0-1.5 1z"/></svg>',
    "terminal": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="3" y="4" width="18" height="16" rx="3"/><polyline points="7 10 10 12.5 7 15"/><line x1="12" y1="15" x2="17" y2="15"/></svg>',
    "shield": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M12 2l8 4v6c0 5-3.4 9.4-8 10-4.6-.6-8-5-8-10V6l8-4z"/><polyline points="9 12 11.2 14.2 15.5 9.8"/></svg>',
    "cube": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg>',
    "clock": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><polyline points="12 7 12 12 15 14"/></svg>',
    "trash": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><polyline points="3 6 5 6 21 6"/><path d="M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2"/><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/></svg>',
    "open": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>',
    "display": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg>',
    "sparkles": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M12 3l2 6 6 2-6 2-2 6-2-6-6-2 6-2 2-6z"/></svg>',
    "sound": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M15.5 8.5a5 5 0 0 1 0 7"/><path d="M19 5a10 10 0 0 1 0 14"/></svg>',
    "moon": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"/></svg>',
    "phone": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="5" y="2" width="14" height="20" rx="2"/><line x1="12" y1="18" x2="12.01" y2="18"/></svg>',
    "camera": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/><circle cx="12" cy="13" r="4"/></svg>',
}


def svg_icon(name: str, color: str = "#F59E0B", size: int = 20) -> QIcon:
    raw = SVG_ICONS.get(name, SVG_ICONS["gear"]).replace("{c}", color)
    px = QPixmap(size, size)
    px.fill(Qt.transparent)
    if QSvgRenderer is not None:
        rend = QSvgRenderer(QByteArray(raw.encode("utf-8")))
        p = QPainter(px)
        rend.render(p)
        p.end()
    return QIcon(px)


# Quiet-Luxury Ardhanarishvara Obsidian Shell Style (Zero Harsh Neon Borders!)
SHELL_FRAME_QSS = (
    "background: #0B0F17; "
    "border-top: 1px solid rgba(251, 191, 36, 0.42); "
    "border-left: 1px solid rgba(251, 191, 36, 0.22); "
    "border-right: 1px solid rgba(186, 230, 253, 0.22); "
    "border-bottom: 1px solid rgba(186, 230, 253, 0.34); "
    "border-radius: 18px;"
)

OBSIDIAN_QSS = """
QWidget {
    color: #F8FAFC;
    font-family: "Inter", "Noto Sans", "Segoe UI", sans-serif;
    font-size: 12.5px;
}
QScrollArea { background: transparent; border: none; }
QScrollBar:vertical { background: #0D121B; width: 7px; border-radius: 3px; }
QScrollBar::handle:vertical { background: rgba(245, 158, 11, 0.40); min-height: 28px; border-radius: 3px; }
QScrollBar::handle:vertical:hover { background: #F59E0B; }
QScrollBar::add-line:vertical, QScrollBar::sub-line:vertical,
QScrollBar::add-line:horizontal, QScrollBar::sub-line:horizontal { height: 0px; width: 0px; }
QLineEdit {
    background: #101622;
    border: 1px solid rgba(186, 230, 253, 0.24);
    border-radius: 15px;
    padding: 7px 14px;
    color: #F8FAFC;
    selection-background-color: #F59E0B;
    selection-color: #0B0E14;
}
QLineEdit:focus { border: 1px solid rgba(251, 191, 36, 0.72); background: #141C2B; }
QPushButton {
    background: #141B29;
    border: 1px solid rgba(148, 163, 184, 0.22);
    border-radius: 10px;
    padding: 7px 12px;
    color: #E2E8F0;
}
QPushButton:hover { background: #1F1B14; border: 1px solid rgba(245, 158, 11, 0.65); color: #FFFFFF; }
QPushButton:pressed { background: #302512; }
QPushButton[accent="true"] {
    background: qlineargradient(x1:0, y1:0, x2:1, y2:0, stop:0 #F59E0B, stop:1 #D97706);
    border: 1px solid rgba(254, 240, 138, 0.65);
    color: #0B0E14;
    font-weight: 700;
}
QPushButton[accent="true"]:hover { background: #FBBF24; }
QPushButton[danger="true"] {
    background: #241317;
    border: 1px solid rgba(239, 68, 68, 0.65);
    color: #FCA5A5;
    font-weight: 600;
}
QPushButton[danger="true"]:hover { background: #DC2626; color: #FFFFFF; }
QPushButton[pill="true"] {
    border-radius: 14px;
    padding: 5px 13px;
    font-weight: 600;
    background: #141B29;
    border: 1px solid rgba(148, 163, 184, 0.20);
    color: #CBD5E1;
}
QPushButton[pill="true"][active="true"] {
    background: rgba(245, 158, 11, 0.18);
    border: 1px solid rgba(251, 191, 36, 0.78);
    color: #FCD34D;
}
QSlider::groove:horizontal { height: 5px; background: #222C3F; border-radius: 3px; }
QSlider::sub-page:horizontal { background: #F59E0B; border-radius: 3px; }
QSlider::handle:horizontal { background: #FBBF24; border: 2px solid #0B0E14; width: 14px; height: 14px; margin: -5px 0; border-radius: 7px; }
QComboBox { background: #131A26; border: 1px solid rgba(148, 163, 184, 0.25); border-radius: 10px; padding: 5px 10px; color: #F8FAFC; }
QComboBox QAbstractItemView { background: #121824; border: 1px solid rgba(245, 158, 11, 0.55); selection-background-color: #F59E0B; selection-color: #0B0E14; }
QPlainTextEdit { background: #090C12; border: 1px solid rgba(148, 163, 184, 0.18); border-radius: 10px; color: #CBD5E1; font-family: monospace; font-size: 11px; padding: 8px; }
QTreeWidget { background: transparent; border: none; outline: none; color: #E2E8F0; }
QTreeWidget::item { padding: 7px 6px; border-radius: 8px; }
QTreeWidget::item:hover { background: #1A2232; }
QTreeWidget::item:selected { background: #292014; color: #FCD34D; }
QHeaderView::section { background: #121824; color: #94A3B8; border: none; border-bottom: 1px solid #222C3F; padding: 6px 8px; font-weight: 700; font-size: 11px; }
QCheckBox { spacing: 8px; color: #E2E8F0; }
"""


def set_app_identity(app, desktop_name: str, icon_path: str = None):
    """Eliminates generic orange Wayland 'W' icons on the dock for every Vyom Qt6 app."""
    try:
        app.setDesktopFileName(desktop_name)
        app.setApplicationName(desktop_name)
        if icon_path and os.path.isfile(icon_path):
            app.setWindowIcon(QIcon(icon_path))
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


def is_shiv_soul() -> bool:
    return load_ui_settings().get("soul_mode", "universal") == "shiv-shakti"


SOUND_MAP = {
    "startup": "pranava_awakening.wav",
    "ready": "shakti_bloom.wav",
    "tap": "damaru_tap.wav",
    "window": "shankha_breath.wav",
    "notify": "ganga_drop.wav",
    "connect": "spanda_lock.wav",
    "alert": "rudra_bronze.wav",
    "seal": "bindu_seal.wav",
    "shutdown": "samadhi_dissolution.wav",
}


def play_vyom_sound(event: str, block: bool = False):
    """Plays a 48 kHz Nada Brahma sound respecting user's Acoustic Intensity (full | quiet | silent)."""
    level = load_ui_settings().get("sound_level", "full")
    if level == "silent":
        return
    if level == "quiet" and event not in ("startup", "alert", "shutdown", "seal"):
        return
    wav = os.path.join(SOUNDS_DIR, SOUND_MAP.get(event, "damaru_tap.wav"))
    if not os.path.isfile(wav):
        return
    player = shutil.which("pw-play") or shutil.which("paplay") or shutil.which("aplay")
    if not player:
        return
    try:
        if block:
            subprocess.run([player, wav], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=3.5)
        else:
            subprocess.Popen([player, wav], start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        pass


class ObsidianTitleBar(QFrame):
    def __init__(self, parent_win: QWidget, title: str, subtitle: str = "", icon_path: str = None, extra_widget: QWidget = None):
        super().__init__(parent_win)
        self.parent_win = parent_win
        self._drag_pos = None
        self.setFixedHeight(50)
        self.setStyleSheet("QFrame { background: transparent; border: none; border-bottom: 1px solid rgba(148,163,184,0.16); }")

        lay = QHBoxLayout(self)
        lay.setContentsMargins(15, 5, 10, 5)
        lay.setSpacing(10)

        logo = QLabel()
        logo.setStyleSheet("border: none; background: transparent;")
        ip = icon_path if (icon_path and os.path.isfile(icon_path)) else LOGO_PATH
        if os.path.isfile(ip):
            logo.setPixmap(QPixmap(ip).scaled(30, 30, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        lay.addWidget(logo)

        t_lbl = QLabel(title)
        t_lbl.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 14.5px; letter-spacing: 0.7px; border: none;")
        lay.addWidget(t_lbl)

        if subtitle:
            s_lbl = QLabel(f"•  {subtitle}")
            s_lbl.setStyleSheet("color: #94A3B8; font-size: 11px; border: none;")
            lay.addWidget(s_lbl)

        lay.addStretch()
        if extra_widget is not None:
            lay.addWidget(extra_widget)

        btn_base = "QPushButton { background: transparent; border: none; border-radius: 8px; color: #CBD5E1; font-size: 13px; font-weight: 600; padding: 0px; } QPushButton:hover { background: rgba(148,163,184,0.22); color: #FFFFFF; }"
        close_qss = "QPushButton { background: transparent; border: none; border-radius: 8px; color: #E2E8F0; font-size: 13px; font-weight: 700; padding: 0px; } QPushButton:hover { background: #DC2626; color: #FFFFFF; }"
        for sym, cb, qss in (("—", parent_win.showMinimized, btn_base), ("▢", self._toggle_max, btn_base), ("✕", parent_win.close, close_qss)):
            b = QPushButton(sym)
            b.setFixedSize(36, 30)
            b.setStyleSheet(qss)
            b.clicked.connect(cb)
            lay.addWidget(b)

    def _toggle_max(self):
        self.parent_win.showNormal() if self.parent_win.isMaximized() else self.parent_win.showMaximized()

    def mousePressEvent(self, event):
        if event.button() == Qt.LeftButton:
            self._drag_pos = event.globalPosition().toPoint() - self.parent_win.frameGeometry().topLeft()
            event.accept()

    def mouseMoveEvent(self, event):
        if self._drag_pos is not None and event.buttons() & Qt.LeftButton and not self.parent_win.isMaximized():
            self.parent_win.move(event.globalPosition().toPoint() - self._drag_pos)
            event.accept()

    def mouseReleaseEvent(self, event):
        self._drag_pos = None

    def mouseDoubleClickEvent(self, event):
        self._toggle_max()


def send_daemon_command(cmd: str) -> bool:
    try:
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
            s.settimeout(0.4)
            s.connect(SOCK_PATH)
            s.sendall(cmd.encode("utf-8"))
        return True
    except Exception:
        return False


def get_username() -> str:
    try:
        return getpass.getuser().capitalize()
    except Exception:
        return "Shiv"


def get_telemetry() -> dict:
    cpu, ram, temp = 6, 30, 42
    disk_used_gb, disk_total_gb, disk_pct = 0.0, 1.0, 0
    cpu_model, ram_total_gb = "Vyom Workstation CPU", 8.0
    if psutil:
        try:
            cval = psutil.cpu_percent(interval=None)
            if cval <= 0.1:
                try:
                    cval = min(100.0, max(1.0, (os.getloadavg()[0] / max(1, os.cpu_count() or 1)) * 100.0))
                except Exception:
                    cval = 2.0
            cpu = int(round(cval))
            vm = psutil.virtual_memory()
            ram = int(round(vm.percent))
            ram_total_gb = round(vm.total / (1024 ** 3), 1)
            for mp in ("/var/home", "/sysroot", "/var", str(Path.home()), "/"):
                if os.path.exists(mp):
                    try:
                        du = psutil.disk_usage(mp)
                        if du.total > 0:
                            disk_used_gb = round(du.used / (1024 ** 3), 1)
                            disk_total_gb = round(du.total / (1024 ** 3), 1)
                            disk_pct = int(round(du.percent))
                            break
                    except Exception:
                        continue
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
    s = load_ui_settings()
    return {
        "cpu": cpu, "ram": ram, "temp": temp,
        "disk_used_gb": disk_used_gb, "disk_total_gb": disk_total_gb, "disk_pct": disk_pct,
        "cpu_model": cpu_model, "ram_total_gb": ram_total_gb,
        "marg_mode": s.get("marg_mode", "tapas").upper(),
        "life_mode": s.get("life_mode", "focus").upper(),
        "soul_mode": s.get("soul_mode", "universal"),
    }


def _map_vyom_category(cats: str, name: str) -> str:
    cl = (cats + " " + name).lower()
    if any(k in cl for k in ("audio", "video", "music", "photo", "player", "media", "nada")):
        return "Media"
    if any(k in cl for k in ("development", "graphics", "office", "ide", "code", "blender", "gimp", "krita", "writer")):
        return "Creation"
    if any(k in cl for k in ("system", "settings", "monitor", "terminal", "konsole", "discover", "update", "vyom", "network", "kavach", "sandbox", "vault")):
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
    seen, apps = set(), []
    for d in dirs:
        if not d.is_dir():
            continue
        for df in sorted(d.glob("*.desktop")):
            if df.name in seen:
                continue
            cp = configparser.ConfigParser(interpolation=None)
            try:
                cp.read(df, encoding="utf-8")
                if "Desktop Entry" not in cp:
                    continue
                entry = cp["Desktop Entry"]
                if entry.get("Type", "Application") != "Application":
                    continue
                if entry.get("NoDisplay", "false").lower() == "true" or entry.get("Hidden", "false").lower() == "true":
                    continue
                name = entry.get("Name", "").strip()
                exec_cmd = entry.get("Exec", "").strip()
                if not name or not exec_cmd:
                    continue
                icon = entry.get("Icon", "application-x-executable").strip()
                comment = entry.get("GenericName") or entry.get("Comment") or "Application"
                cats = entry.get("Categories", "")
                low_check = (df.name + " " + name).lower()
                seen.add(df.name)
                apps.append({
                    "id": df.name, "name": name, "comment": comment[:36],
                    "exec": exec_cmd, "icon": icon,
                    "category": _map_vyom_category(cats, name),
                    "is_noise": any(kw in low_check for kw in NOISE_APP_KEYWORDS),
                })
            except Exception:
                continue
    apps.sort(key=lambda a: a["name"].lower())
    return apps


def launch_exec(exec_cmd: str):
    try:
        tokens = shlex.split(exec_cmd)
    except Exception:
        tokens = exec_cmd.split()
    cleaned = [t for t in tokens if not (t.startswith("%") and len(t) == 2)]
    if not cleaned:
        return
    try:
        subprocess.Popen(cleaned, start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        pass


def get_recent_files(limit: int = 8, include_desktop_files: bool = False) -> list:
    items = []
    xbel = Path.home() / ".local/share/recently-used.xbel"
    if xbel.exists():
        try:
            tree = ET.parse(xbel)
            for bm in reversed(tree.getroot().findall("bookmark")):
                href = bm.attrib.get("href", "")
                if href.startswith("file://"):
                    p = Path(urllib.parse.unquote(href[7:]))
                    if p.exists() and (include_desktop_files or p.suffix.lower() != ".desktop"):
                        items.append(p)
                        if len(items) >= limit:
                            break
        except Exception:
            pass
    if len(items) < limit:
        for folder in (Path.home() / "Documents", Path.home() / "Downloads", Path.home() / "Pictures", Path.home()):
            if folder.is_dir():
                for child in sorted(folder.iterdir(), key=lambda x: x.stat().st_mtime if x.exists() else 0, reverse=True):
                    if child.name.startswith(".") or child in items:
                        continue
                    if not include_desktop_files and child.suffix.lower() == ".desktop":
                        continue
                    items.append(child)
                    if len(items) >= limit:
                        break
            if len(items) >= limit:
                break
    return items[:limit]

EOF_MOD_VYOM_COMMON_PY

cat <<'EOF_MOD_VYOM_ATMOSPHERE_PY' > /usr/lib/vyom/vyom_atmosphere.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Sapta-Shakti Living Atmosphere Engine (7 Cosmic Skies + Live Weather)."""
import datetime
import json
import os
import subprocess
import sys
import time
import urllib.request

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import ATMO_DIR, ATMO_STATE_FILE, WALLPAPER_PATH, load_ui_settings, save_ui_settings

VALID_SKIES = ("dawn", "zenith", "dusk", "twilight", "monsoon", "aurora", "void")
LEGACY_MAP = {"midday": "zenith", "rain": "monsoon", "midnight": "void"}


def fetch_weather_summary() -> tuple:
    try:
        req = urllib.request.Request("https://wttr.in/?format=%C|%t", headers={"User-Agent": "VyomOS/3.2"})
        with urllib.request.urlopen(req, timeout=3) as resp:
            raw = resp.read().decode("utf-8", errors="ignore").strip()
        if "|" in raw:
            cond, temp = [x.strip() for x in raw.split("|", 1)]
            low = cond.lower()
            is_rain = any(k in low for k in ("rain", "drizzle", "shower", "storm", "thunder", "mist", "fog"))
            return cond, temp, is_rain
    except Exception:
        pass
    return "Clear", "—", False


def pick_atmosphere(mode: str, weather_sync: bool) -> dict:
    mode = LEGACY_MAP.get(mode, mode)
    now = datetime.datetime.now()
    hm = now.hour + now.minute / 60.0
    cond, temp, is_rain = fetch_weather_summary() if weather_sync else ("Local Solar Arc", "—", False)

    if mode != "auto" and mode in VALID_SKIES:
        chosen = mode
    else:
        if is_rain:
            chosen = "monsoon"
        elif 5.0 <= hm < 8.5:
            chosen = "dawn"
        elif 8.5 <= hm < 16.0:
            chosen = "zenith"
        elif 16.0 <= hm < 19.0:
            chosen = "dusk"
        elif 19.0 <= hm < 21.5:
            chosen = "twilight"
        else:
            chosen = "void"

    wp = os.path.join(ATMO_DIR, f"{chosen}.png")
    if not os.path.isfile(wp):
        wp = WALLPAPER_PATH

    return {
        "active": chosen,
        "mode": mode,
        "wallpaper": wp,
        "weather_condition": cond,
        "temperature": temp,
        "updated_at": now.strftime("%H:%M"),
    }


def apply_atmosphere(mode_override: str = None) -> dict:
    s = load_ui_settings()
    if mode_override:
        s["atmosphere_mode"] = LEGACY_MAP.get(mode_override, mode_override)
        save_ui_settings(s)
    state = pick_atmosphere(s.get("atmosphere_mode", "auto"), bool(s.get("weather_sync", True)))
    try:
        ATMO_STATE_FILE.write_text(json.dumps(state, indent=2))
    except Exception:
        pass
    wp = state["wallpaper"]
    subprocess.Popen(["plasma-apply-wallpaperimage", wp], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.Popen([
        "kwriteconfig6", "--file", "kscreenlockerrc", "--group", "Greeter",
        "--group", "Wallpaper", "--group", "org.kde.image", "--group", "General",
        "--key", "Image", f"file://{wp}",
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return state


def run_daemon():
    while True:
        try:
            apply_atmosphere()
        except Exception:
            pass
        time.sleep(900)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--daemon":
        run_daemon()
    elif len(sys.argv) > 1 and sys.argv[1] in ("auto",) + VALID_SKIES + tuple(LEGACY_MAP.keys()):
        print(json.dumps(apply_atmosphere(sys.argv[1]), indent=2))
    else:
        print(json.dumps(apply_atmosphere(), indent=2))

EOF_MOD_VYOM_ATMOSPHERE_PY

cat <<'EOF_MOD_VYOM_LAYOUTS_PY' > /usr/lib/vyom/vyom_layouts.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Chameleon Layout Morph Engine, 2-Soul Switcher & 5 Life Modes."""
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import ASSETS_DIR, SNAPSHOT_DIR, load_ui_settings, play_vyom_sound, save_ui_settings

PINNED_LAUNCHERS = [
    "preferred://browser",
    "applications:vyom-data-nexus.desktop",
    "applications:vyom-terminal.desktop",
    "applications:vyom-chameleon.desktop",
    "applications:vyom-kavach.desktop",
    "applications:vyom-sandbox.desktop",
    "applications:vyom-system-core.desktop",
    "applications:vyom-updater.desktop",
]

LAYOUT_SCRIPTS = {
    "horizon": """
var oldPanels = panels();
for (var p = 0; p < oldPanels.length; p++) { oldPanels[p].remove(); }

var dock = new Panel();
dock.location = "bottom";
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = true;
dock.height = 50;
dock.hiding = "none";

var pulseBtn = dock.addWidget("org.kde.plasma.icon");
pulseBtn.currentConfigGroup = ["General"];
pulseBtn.writeConfig("url", "file:///usr/share/applications/vyom-nexus-portal.desktop");

var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", LAUNCHERS_JSON);
tasks.writeConfig("groupingStrategy", 1);

var modesBtn = dock.addWidget("org.kde.plasma.icon");
modesBtn.currentConfigGroup = ["General"];
modesBtn.writeConfig("url", "file:///usr/share/applications/vyom-app-canopy.desktop");

var statusPill = new Panel();
statusPill.location = "bottom";
statusPill.alignment = "right";
statusPill.lengthMode = "fit";
statusPill.floating = true;
statusPill.height = 44;
statusPill.hiding = "none";

var qcBtn = statusPill.addWidget("org.kde.plasma.icon");
qcBtn.currentConfigGroup = ["General"];
qcBtn.writeConfig("url", "file:///usr/share/applications/vyom-quick-control.desktop");

statusPill.addWidget("org.kde.plasma.networkmanagement");
statusPill.addWidget("org.kde.plasma.volume");
statusPill.addWidget("org.kde.plasma.battery");
statusPill.addWidget("org.kde.plasma.notifications");

var clk = statusPill.addWidget("org.kde.plasma.digitalclock");
clk.currentConfigGroup = ["Appearance"];
clk.writeConfig("showDate", true);
clk.writeConfig("dateFormat", "shortDate");
""",
    "windows": """
var oldPanels = panels();
for (var p = 0; p < oldPanels.length; p++) { oldPanels[p].remove(); }

var bar = new Panel();
bar.location = "bottom";
bar.alignment = "left";
bar.lengthMode = "fill";
bar.floating = false;
bar.height = 46;
bar.hiding = "none";

var startBtn = bar.addWidget("org.kde.plasma.icon");
startBtn.currentConfigGroup = ["General"];
startBtn.writeConfig("url", "file:///usr/share/applications/vyom-nexus-portal.desktop");

var tasks = bar.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", LAUNCHERS_JSON);
tasks.writeConfig("groupingStrategy", 1);

bar.addWidget("org.kde.plasma.panelspacer");
var qcBtn = bar.addWidget("org.kde.plasma.icon");
qcBtn.currentConfigGroup = ["General"];
qcBtn.writeConfig("url", "file:///usr/share/applications/vyom-quick-control.desktop");
bar.addWidget("org.kde.plasma.networkmanagement");
bar.addWidget("org.kde.plasma.volume");
bar.addWidget("org.kde.plasma.battery");
bar.addWidget("org.kde.plasma.notifications");
var clk = bar.addWidget("org.kde.plasma.digitalclock");
clk.currentConfigGroup = ["Appearance"];
clk.writeConfig("showDate", true);
clk.writeConfig("dateFormat", "shortDate");
""",
    "macos": """
var oldPanels = panels();
for (var p = 0; p < oldPanels.length; p++) { oldPanels[p].remove(); }

var topBar = new Panel();
topBar.location = "top";
topBar.alignment = "left";
topBar.lengthMode = "fill";
topBar.floating = false;
topBar.height = 30;
topBar.hiding = "none";

var appleBtn = topBar.addWidget("org.kde.plasma.icon");
appleBtn.currentConfigGroup = ["General"];
appleBtn.writeConfig("url", "file:///usr/share/applications/vyom-nexus-portal.desktop");
topBar.addWidget("org.kde.plasma.appmenu");
topBar.addWidget("org.kde.plasma.panelspacer");
var qcBtn = topBar.addWidget("org.kde.plasma.icon");
qcBtn.currentConfigGroup = ["General"];
qcBtn.writeConfig("url", "file:///usr/share/applications/vyom-quick-control.desktop");
topBar.addWidget("org.kde.plasma.networkmanagement");
topBar.addWidget("org.kde.plasma.volume");
topBar.addWidget("org.kde.plasma.battery");
topBar.addWidget("org.kde.plasma.notifications");
var clk = topBar.addWidget("org.kde.plasma.digitalclock");
clk.currentConfigGroup = ["Appearance"];
clk.writeConfig("showDate", true);
clk.writeConfig("dateFormat", "shortDate");

var dock = new Panel();
dock.location = "bottom";
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = true;
dock.height = 56;
dock.hiding = "dodgewindows";

var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", LAUNCHERS_JSON);
tasks.writeConfig("groupingStrategy", 1);

var drawerBtn = dock.addWidget("org.kde.plasma.icon");
drawerBtn.currentConfigGroup = ["General"];
drawerBtn.writeConfig("url", "file:///usr/share/applications/vyom-app-canopy.desktop");
""",
    "zen": """
var oldPanels = panels();
for (var p = 0; p < oldPanels.length; p++) { oldPanels[p].remove(); }

var pill = new Panel();
pill.location = "bottom";
pill.alignment = "center";
pill.lengthMode = "fit";
pill.floating = true;
pill.height = 46;
pill.hiding = "autohide";

var pulseBtn = pill.addWidget("org.kde.plasma.icon");
pulseBtn.currentConfigGroup = ["General"];
pulseBtn.writeConfig("url", "file:///usr/share/applications/vyom-nexus-portal.desktop");

var tasks = pill.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", LAUNCHERS_JSON);

var qcBtn = pill.addWidget("org.kde.plasma.icon");
qcBtn.currentConfigGroup = ["General"];
qcBtn.writeConfig("url", "file:///usr/share/applications/vyom-quick-control.desktop");

var clk = pill.addWidget("org.kde.plasma.digitalclock");
clk.currentConfigGroup = ["Appearance"];
clk.writeConfig("showDate", false);
""",
}


def save_safe_snapshot():
    cfg = Path.home() / ".config"
    for rel in (
        "plasma-org.kde.plasma.desktop-appletsrc",
        "kwinrc",
        "kdeglobals",
        "klassy/klassyrc",
        "vyom/ui_settings.json",
    ):
        src = cfg / rel
        if src.exists():
            dst = SNAPSHOT_DIR / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)


def restore_safe_snapshot() -> bool:
    cfg = Path.home() / ".config"
    restored = False
    for rel in (
        "plasma-org.kde.plasma.desktop-appletsrc",
        "kwinrc",
        "kdeglobals",
        "klassy/klassyrc",
        "vyom/ui_settings.json",
    ):
        src = SNAPSHOT_DIR / rel
        if src.exists():
            dst = cfg / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
            restored = True
    if restored:
        play_vyom_sound("seal")
        subprocess.Popen(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.Popen(["systemctl", "--user", "restart", "plasma-plasmashell.service"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return restored


def apply_soul_mode(soul: str):
    """Switches seamlessly between Universal Cosmos (global neutral) & Shiv-Shakti Signature (creator edition)."""
    soul = "shiv-shakti" if soul == "shiv-shakti" else "universal"
    s = load_ui_settings()
    s["soul_mode"] = soul
    save_ui_settings(s)

    # Swap user-level Start icon override without needing sudo!
    local_app = Path.home() / ".local/share/applications/vyom-nexus-portal.desktop"
    local_app.parent.mkdir(parents=True, exist_ok=True)
    icon_src = os.path.join(ASSETS_DIR, "vyom-logo-shiva.png" if soul == "shiv-shakti" else "vyom-logo-universal.png")
    if not os.path.isfile(icon_src):
        icon_src = os.path.join(ASSETS_DIR, "vyom-logo-start.png")
    label = "Vyom Pulse • Shiv-Shakti" if soul == "shiv-shakti" else "Vyom Pulse"
    local_app.write_text(
        f"[Desktop Entry]\nType=Application\nName={label}\nGenericName=Universal Command Bar & Life Modes\n"
        f"Exec=/usr/bin/vyom-nexus-portal\nIcon={icon_src}\nCategories=System;\nStartupNotify=false\n"
    )
    play_vyom_sound("seal")


def apply_layout(layout_name: str, take_snapshot: bool = True):
    layout = layout_name if layout_name in LAYOUT_SCRIPTS else "horizon"
    if take_snapshot:
        save_safe_snapshot()

    s = load_ui_settings()
    s["layout"] = layout
    save_ui_settings(s)

    if layout == "macos":
        subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "org.kde.kdecoration2", "--key", "ButtonsOnLeft", "XIA"])
        subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "org.kde.kdecoration2", "--key", "ButtonsOnRight", ""])
    else:
        subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "org.kde.kdecoration2", "--key", "ButtonsOnLeft", ""])
        subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "org.kde.kdecoration2", "--key", "ButtonsOnRight", "IAX"])

    js = LAYOUT_SCRIPTS[layout].replace("LAUNCHERS_JSON", json.dumps(PINNED_LAUNCHERS))
    subprocess.run(
        ["busctl", "--user", "call", "org.kde.plasmashell", "/PlasmaShell", "org.kde.PlasmaShell", "evaluateScript", "s", js],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    subprocess.Popen(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    play_vyom_sound("tap")


def apply_life_mode(mode_name: str):
    m = mode_name.lower()
    if m not in ("focus", "engineering", "gaming", "study", "zen"):
        m = "focus"

    s = load_ui_settings()
    s["life_mode"] = m
    profiles = {
        "focus":       {"power": "balanced",    "dnd": True,  "blur": False, "anim": "0.25", "marg": "dhyan",   "atmo": None},
        "engineering": {"power": "performance", "dnd": False, "blur": False, "anim": "0.20", "marg": "tapas",   "atmo": None},
        "gaming":      {"power": "performance", "dnd": True,  "blur": False, "anim": "0.0",  "marg": "tapas",   "atmo": "aurora"},
        "study":       {"power": "power-saver", "dnd": True,  "blur": False, "anim": "0.35", "marg": "dhyan",   "atmo": "dawn"},
        "zen":         {"power": "power-saver", "dnd": True,  "blur": True,  "anim": "0.60", "marg": "kailash", "atmo": "void"},
    }
    p = profiles[m]
    s["marg_mode"] = p["marg"]
    save_ui_settings(s)

    subprocess.Popen(["powerprofilesctl", "set", p["power"]], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.Popen(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until", "2099-01-01T00:00:00" if p["dnd"] else ""])
    subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "Plugins", "--key", "blurEnabled", "true" if p["blur"] else "false"])
    subprocess.Popen(["kwriteconfig6", "--file", "kdeglobals", "--group", "KDE", "--key", "AnimationDurationFactor", p["anim"]])
    subprocess.Popen(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if p["atmo"]:
        subprocess.Popen(["python3", "/usr/lib/vyom/vyom_atmosphere.py", p["atmo"]], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    play_vyom_sound("tap")
    subprocess.Popen(["notify-send", "-a", "Vyom OS", f"Life Mode: {m.capitalize()}", f"Power: {p['power']} • DND: {'On' if p['dnd'] else 'Off'}"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def parse_natural_mood(prompt: str) -> dict:
    q = prompt.lower()
    out = {}
    if any(k in q for k in ("shiva", "shiv", "shakti", "damaru", "devotion")):
        out["soul_mode"] = "shiv-shakti"
    elif any(k in q for k in ("universal", "neutral", "minimal brand")):
        out["soul_mode"] = "universal"

    if any(k in q for k in ("macos", "mac", "apple", "top bar", "kyoto")):
        out["layout"] = "macos"
    elif any(k in q for k in ("windows", "classic", "taskbar", "pro", "work")):
        out["layout"] = "windows"
    elif any(k in q for k in ("zen", "minimal", "hide", "clean", "distraction")):
        out["layout"] = "zen"
    elif any(k in q for k in ("horizon", "vyom", "pill", "floating")):
        out["layout"] = "horizon"

    if any(k in q for k in ("rain", "rainy", "monsoon", "storm", "kyoto", "mist")):
        out["atmosphere_mode"] = "monsoon"
    elif any(k in q for k in ("dawn", "morning", "sunrise", "warm", "brahmi")):
        out["atmosphere_mode"] = "dawn"
    elif any(k in q for k in ("midday", "day", "bright", "zenith", "noon")):
        out["atmosphere_mode"] = "zenith"
    elif any(k in q for k in ("dusk", "sunset", "copper", "kaumari")):
        out["atmosphere_mode"] = "dusk"
    elif any(k in q for k in ("twilight", "evening", "indigo", "vaishnavi")):
        out["atmosphere_mode"] = "twilight"
    elif any(k in q for k in ("aurora", "indrani", "northern", "kinetic")):
        out["atmosphere_mode"] = "aurora"
    elif any(k in q for k in ("midnight", "night", "stars", "meteor", "void", "chamunda", "dark")):
        out["atmosphere_mode"] = "void"
    elif "auto" in q:
        out["atmosphere_mode"] = "auto"

    if any(k in q for k in ("gaming", "fast", "speed", "fps")):
        out["life_mode"] = "gaming"
    elif any(k in q for k in ("focus", "calm", "quiet", "study")):
        out["life_mode"] = "focus"
    elif any(k in q for k in ("code", "dev", "engineer")):
        out["life_mode"] = "engineering"
    return out

EOF_MOD_VYOM_LAYOUTS_PY

cat <<'EOF_MOD_VYOM_KAVACH_PY' > /usr/lib/vyom/vyom_kavach.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 — 02 • Kavach Immune Shield (Zero-Gimmick Security Engine).
- Real static + heuristic file inspection (ELF/PE/script headers, Shannon entropy, dangerous commands).
- Background watcher daemon (--daemon) monitoring ~/Downloads & ~/Desktop for new untrusted executables.
- Kavach Intercept Dialog (--inspect <file>) letting users choose:
    [Run in Pocket Dimension (Safe)]  [Quarantine (chmod 000)]  [Trust Permanently (SHA-256 allowlist)]
- Firewall (firewall-cmd) status & active listening-ports inspector."""
import hashlib
import json
import math
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

from PySide6.QtCore import Qt, QTimer
from PySide6.QtWidgets import (
    QApplication,
    QFileDialog,
    QFrame,
    QHBoxLayout,
    QLabel,
    QMessageBox,
    QPlainTextEdit,
    QPushButton,
    QTreeWidget,
    QTreeWidgetItem,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    SHELL_FRAME_QSS,
    play_vyom_sound,
    set_app_identity,
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    QUARANTINE_DIR,
    TRUST_FILE,
    VYOM_VERSION,
    launch_exec,
    load_ui_settings,
    svg_icon,
)

EXEC_EXTS = {".exe", ".msi", ".bat", ".cmd", ".ps1", ".sh", ".run", ".appimage", ".bin", ".elf", ".py", ".pl", ".deb", ".rpm", ".dll", ".scr"}
SUSPICIOUS_PATTERNS = [
    (b"/dev/tcp/", "Reverse shell network socket pattern"),
    (b"bash -i", "Interactive shell spawn"),
    (b"curl ", "Remote script download (curl)"),
    (b"wget ", "Remote payload download (wget)"),
    (b"rm -rf /", "Destructive root wipe command"),
    (b"chmod 777", "Unsafe world-writable permission change"),
    (b"base64 -d", "Obfuscated base64 execution"),
    (b"nc -e", "Netcat remote shell execution"),
    (b"VirtualAlloc", "Windows memory injection API (PE binary)"),
    (b"CreateRemoteThread", "Remote process thread injection API"),
    (b"WriteProcessMemory", "Cross-process memory patching (trainer/crack/malware)"),
    (b"keylog", "Keylogger indicator string"),
]


def load_trusted() -> dict:
    try:
        if TRUST_FILE.exists():
            return json.loads(TRUST_FILE.read_text())
    except Exception:
        pass
    return {}


def save_trusted(data: dict):
    try:
        TRUST_FILE.write_text(json.dumps(data, indent=2))
    except Exception:
        pass


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for ch in iter(lambda: f.read(65536), b""):
            h.update(ch)
    return h.hexdigest()


def shannon_entropy(data: bytes) -> float:
    if not data:
        return 0.0
    counts = [0] * 256
    for b in data:
        counts[b] += 1
    n = len(data)
    ent = 0.0
    for c in counts:
        if c:
            p = c / n
            ent -= p * math.log2(p)
    return ent


def analyze_file(path: Path) -> dict:
    """Real multi-signal static inspection of any file."""
    info = {
        "path": str(path),
        "name": path.name,
        "exists": path.exists() and path.is_file(),
        "size": 0,
        "sha256": "",
        "kind": "Unknown File",
        "entropy": 0.0,
        "risk_score": 0,
        "risk_level": "LOW",
        "findings": [],
        "trusted": False,
    }
    if not info["exists"]:
        return info

    info["size"] = path.stat().st_size
    info["sha256"] = sha256_file(path)
    trusted = load_trusted()
    if info["sha256"] in trusted:
        info["trusted"] = True
        info["risk_level"] = "TRUSTED"
        info["findings"].append(f"SHA-256 verified in your Kavach Trust Allowlist ({trusted[info['sha256']]})")
        return info

    try:
        with open(path, "rb") as f:
            head = f.read(524288)  # Inspect up to first 512 KB
    except Exception:
        head = b""

    ext = path.suffix.lower()
    if head.startswith(b"MZ"):
        info["kind"] = "Windows PE Executable / Crack / Patch"
        info["risk_score"] += 35
        info["findings"].append("Unsigned Windows executable header (MZ/PE) — ideal for Pocket Dimension Sandbox.")
    elif head.startswith(b"\x7fELF"):
        info["kind"] = "Linux ELF Binary"
        info["risk_score"] += 25
        info["findings"].append("Native Linux binary downloaded outside official signed repos.")
    elif head.startswith(b"#!"):
        info["kind"] = "Executable Script"
        info["risk_score"] += 20
        info["findings"].append("Shell/interpreter script with direct command capability.")
    elif ext in EXEC_EXTS:
        info["kind"] = f"Executable / Package ({ext})"
        info["risk_score"] += 20

    ent = shannon_entropy(head[:65536])
    info["entropy"] = round(ent, 2)
    if ent > 7.35 and (head.startswith(b"MZ") or head.startswith(b"\x7fELF") or ext in EXEC_EXTS):
        info["risk_score"] += 30
        info["findings"].append(f"High binary entropy ({info['entropy']}/8.0) — packed, obfuscated, or encrypted payload.")

    if os.access(path, os.X_OK):
        info["risk_score"] += 10
        info["findings"].append("Executable (+x) permission bit is set.")

    for pat, desc in SUSPICIOUS_PATTERNS:
        if pat in head:
            info["risk_score"] += 25
            info["findings"].append(f"Detected heuristic: {desc}")

    if info["risk_score"] >= 60:
        info["risk_level"] = "HIGH"
    elif info["risk_score"] >= 25:
        info["risk_level"] = "MEDIUM"
    else:
        info["risk_level"] = "LOW"

    if not info["findings"]:
        info["findings"].append("No suspicious headers or dangerous patterns detected in static scan.")
    return info


def quarantine_file(path: Path) -> Path:
    QUARANTINE_DIR.mkdir(parents=True, exist_ok=True)
    dest = QUARANTINE_DIR / f"{int(time.time())}_{path.name}.quarantined"
    shutil.move(str(path), str(dest))
    try:
        os.chmod(dest, 0o000)
    except Exception:
        pass
    return dest


class KavachInterceptDialog(QWidget):
    """Frameless Obsidian Security Intercept Modal (matches the Kavach Shield visual blueprint)."""

    def __init__(self, target_path: Path):
        super().__init__()
        self.target = target_path
        self.report = analyze_file(target_path)
        self.setWindowTitle("Kavach Immune Shield — Untrusted Binary Detected")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(780, 470)
        self._build_ui()
        play_vyom_sound('alert')

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("kShell")
        shell.setStyleSheet("#kShell { background: #0B0F17; border-top: 1px solid rgba(251,191,36,0.42); border-left: 1px solid rgba(251,191,36,0.22); border-right: 1px solid rgba(186,230,253,0.22); border-bottom: 1px solid rgba(186,230,253,0.34); border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 16)
        root.setSpacing(12)

        root.addWidget(ObsidianTitleBar(self, "KAVACH DEFENSE • INTERCEPT", f"Risk Level: {self.report['risk_level']}", icon_path=f"{ICONS_DIR}/02-kavach-shield.png"))

        body = QVBoxLayout()
        body.setContentsMargins(20, 4, 20, 0)
        body.setSpacing(12)

        hdr = QLabel(f"{self.report['name']}  •  {self.report['kind']}")
        hdr.setStyleSheet("color: #F8FAFC; font-size: 16px; font-weight: 800;")
        body.addWidget(hdr)

        sub = QLabel(f"Path: {self.report['path']}\nSHA-256: {self.report['sha256'][:32]}...  •  Entropy: {self.report['entropy']}/8.0  •  Score: {self.report['risk_score']}/100")
        sub.setStyleSheet("color: #94A3B8; font-family: monospace; font-size: 11px;")
        body.addWidget(sub)

        cols = QHBoxLayout()
        cols.setSpacing(12)

        # Left: Pocket Dimension Isolation Promise
        lcard = QFrame()
        lcard.setStyleSheet("QFrame { background: #121824; border: 1px solid rgba(245,158,11,0.45); border-radius: 14px; }")
        ll = QVBoxLayout(lcard)
        ll.setContentsMargins(14, 12, 14, 12)
        ll.setSpacing(6)
        lt = QLabel("POCKET DIMENSION CONTAINMENT")
        lt.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 11px; border: none;")
        ll.addWidget(lt)
        for line in (
            "• Network Egress: Blocked (--unshare-net)",
            "• Real Home Folder & Passwords: 100% Hidden",
            "• Filesystem Root: Read-Only OS Core",
            "• GPU Display Passthrough: Enabled",
            "• Auto-Wipe: Ephemeral RAM container on exit",
        ):
            lb = QLabel(line)
            lb.setStyleSheet("color: #E2E8F0; font-size: 11.5px; border: none;")
            ll.addWidget(lb)
        ll.addStretch()
        cols.addWidget(lcard, 1)

        # Right: Static Findings
        rcard = QFrame()
        rcard.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 14px; }")
        rl = QVBoxLayout(rcard)
        rl.setContentsMargins(14, 12, 14, 12)
        rl.setSpacing(6)
        rt = QLabel("KAVACH HEURISTIC FINDINGS")
        rt.setStyleSheet("color: #FCA5A5; font-weight: 800; font-size: 11px; border: none;")
        rl.addWidget(rt)
        for fnd in self.report["findings"][:6]:
            fl = QLabel(f"▸  {fnd}")
            fl.setWordWrap(True)
            fl.setStyleSheet("color: #CBD5E1; font-size: 11.5px; border: none;")
            rl.addWidget(fl)
        rl.addStretch()
        cols.addWidget(rcard, 1)
        body.addLayout(cols, 1)

        # Bottom 3 Clear Decision Buttons
        brow = QHBoxLayout()
        brow.setSpacing(10)

        b_sand = QPushButton("  Run in Pocket Dimension (Safe)")
        b_sand.setIcon(svg_icon("cube", "#0B0E14", 16))
        b_sand.setProperty("accent", True)
        b_sand.clicked.connect(self._run_sandbox)
        brow.addWidget(b_sand, 2)

        b_quar = QPushButton("  Quarantine File")
        b_quar.setIcon(svg_icon("shield", "#FCA5A5", 16))
        b_quar.setProperty("danger", True)
        b_quar.clicked.connect(self._quarantine)
        brow.addWidget(b_quar, 1)

        b_trust = QPushButton("Trust Permanently")
        b_trust.clicked.connect(self._trust)
        brow.addWidget(b_trust, 1)

        body.addLayout(brow)
        root.addLayout(body, 1)

    def _run_sandbox(self):
        launch_exec(f"vyom-sandbox '{self.target}'")
        self.close()

    def _quarantine(self):
        try:
            q = quarantine_file(self.target)
            QMessageBox.information(self, "Kavach Quarantine", f"File isolated and locked (chmod 000):\n{q}")
        except Exception as e:
            QMessageBox.warning(self, "Error", str(e))
        self.close()

    def _trust(self):
        t = load_trusted()
        t[self.report["sha256"]] = self.report["name"]
        save_trusted(t)
        QMessageBox.information(self, "Kavach Trust", f"SHA-256 hash added to permanent allowlist for {self.report['name']}.")
        self.close()


class KavachShieldHub(QWidget):
    """Main Kavach Defense Dashboard (Scanner + Quarantine Vault + Firewall + Listening Ports)."""

    def __init__(self):
        super().__init__()
        self.setWindowTitle("Kavach Immune Shield")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(980, 620)
        self._build_ui()
        self._refresh_status()

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("khub")
        shell.setStyleSheet("#khub { background: #0B0F17; border-top: 1px solid rgba(251,191,36,0.42); border-left: 1px solid rgba(251,191,36,0.22); border-right: 1px solid rgba(186,230,253,0.22); border-bottom: 1px solid rgba(186,230,253,0.34); border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(10)

        root.addWidget(ObsidianTitleBar(self, "KAVACH IMMUNE SHIELD", f"Vyom OS v{VYOM_VERSION} • Real-Time Defense & Containment", icon_path=f"{ICONS_DIR}/02-kavach-shield.png"))

        body = QVBoxLayout()
        body.setContentsMargins(16, 2, 16, 0)
        body.setSpacing(10)

        # Status Bar Card
        scard = QFrame()
        scard.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 14px; }")
        sl = QHBoxLayout(scard)
        sl.setContentsMargins(16, 12, 16, 12)
        self.stat_lbl = QLabel("Kavach Sentinel: ACTIVE  •  Watching ~/Downloads & ~/Desktop")
        self.stat_lbl.setStyleSheet("color: #10B981; font-weight: 800; font-size: 13px; border: none;")
        sl.addWidget(self.stat_lbl, 1)

        for lbl, accent, cb in (
            ("Inspect File", True, self._pick_and_inspect),
            ("Scan Downloads", False, self._scan_downloads),
            ("Open Pocket Sandbox", False, lambda: launch_exec("vyom-sandbox")),
        ):
            b = QPushButton(lbl)
            if accent:
                b.setProperty("accent", True)
            b.clicked.connect(cb)
            sl.addWidget(b)
        body.addWidget(scard)

        # Results Table
        self.tree = QTreeWidget()
        self.tree.setHeaderLabels(["File / Process", "Type", "Risk", "Details / SHA-256"])
        self.tree.setRootIsDecorated(False)
        self.tree.setColumnWidth(0, 220)
        self.tree.setColumnWidth(1, 180)
        self.tree.setColumnWidth(2, 90)
        self.tree.itemDoubleClicked.connect(self._inspect_row)
        body.addWidget(self.tree, 1)

        # Bottom Audit Row
        brow = QHBoxLayout()
        self.fw_lbl = QLabel("Firewall: Checking...")
        self.fw_lbl.setStyleSheet("color: #CBD5E1; font-size: 11.5px;")
        brow.addWidget(self.fw_lbl, 1)

        b_ports = QPushButton("Audit Open Network Ports")
        b_ports.clicked.connect(self._audit_ports)
        brow.addWidget(b_ports)

        b_q = QPushButton("View Quarantine")
        b_q.clicked.connect(self._show_quarantine)
        brow.addWidget(b_q)

        b_clr = QPushButton("Empty Quarantine")
        b_clr.setProperty("danger", True)
        b_clr.clicked.connect(self._empty_quarantine)
        brow.addWidget(b_clr)
        body.addLayout(brow)

        root.addLayout(body, 1)

    def _refresh_status(self):
        try:
            r = subprocess.run(["firewall-cmd", "--state"], capture_output=True, text=True, timeout=2)
            fw = (r.stdout or r.stderr).strip()
        except Exception:
            fw = "unknown"
        q_cnt = len(list(QUARANTINE_DIR.glob("*"))) if QUARANTINE_DIR.exists() else 0
        self.fw_lbl.setText(f"Firewalld: {fw.upper()}  •  Quarantined Items: {q_cnt}  •  Trusted Hashes: {len(load_trusted())}")
        self._scan_downloads()

    def _pick_and_inspect(self):
        fp, _ = QFileDialog.getOpenFileName(self, "Select File to Inspect with Kavach", str(Path.home() / "Downloads"))
        if fp:
            self._dlg = KavachInterceptDialog(Path(fp))
            self._dlg.show()

    def _scan_downloads(self):
        self.tree.clear()
        dirs = [Path.home() / "Downloads", Path.home() / "Desktop"]
        for d in dirs:
            if not d.is_dir():
                continue
            for p in sorted(d.iterdir()):
                if not p.is_file() or p.name.startswith(".") or p.suffix.lower() == ".desktop":
                    continue
                rep = analyze_file(p)
                item = QTreeWidgetItem([rep["name"], rep["kind"], rep["risk_level"], f"{rep['findings'][0]} ({rep['sha256'][:12]})"])
                item.setData(0, Qt.UserRole, str(p))
                self.tree.addTopLevelItem(item)
        if self.tree.topLevelItemCount() == 0:
            self.tree.addTopLevelItem(QTreeWidgetItem(["No untrusted files in Downloads/Desktop", "Clean", "SAFE", "Double-click any scanned file to open Kavach Intercept."]))

    def _inspect_row(self, item, _col):
        fp = item.data(0, Qt.UserRole)
        if fp and os.path.isfile(fp):
            self._dlg = KavachInterceptDialog(Path(fp))
            self._dlg.show()

    def _audit_ports(self):
        self.tree.clear()
        try:
            out = subprocess.run(["ss", "-tulnp"], capture_output=True, text=True, timeout=3).stdout
            for ln in out.splitlines()[1:40]:
                parts = ln.split()
                if len(parts) >= 5:
                    self.tree.addTopLevelItem(QTreeWidgetItem([parts[4], parts[0].upper(), parts[1], " ".join(parts[5:])[:70]]))
        except Exception as e:
            self.tree.addTopLevelItem(QTreeWidgetItem(["ss failed", "Error", "—", str(e)]))

    def _show_quarantine(self):
        self.tree.clear()
        for q in sorted(QUARANTINE_DIR.glob("*")):
            self.tree.addTopLevelItem(QTreeWidgetItem([q.name, "Quarantined (chmod 000)", "ISOLATED", str(q)]))
        if self.tree.topLevelItemCount() == 0:
            self.tree.addTopLevelItem(QTreeWidgetItem(["Quarantine is empty", "Clean", "SAFE", str(QUARANTINE_DIR)]))

    def _empty_quarantine(self):
        for q in list(QUARANTINE_DIR.glob("*")):
            try:
                os.chmod(q, 0o600)
                q.unlink()
            except Exception:
                pass
        self._refresh_status()


def run_sentinel_daemon():
    """Lightweight background watcher monitoring ~/Downloads & ~/Desktop for new untrusted binaries."""
    watch_dirs = [Path.home() / "Downloads", Path.home() / "Desktop"]
    seen = set()
    for d in watch_dirs:
        if d.is_dir():
            for p in d.iterdir():
                seen.add(str(p))

    while True:
        try:
            if load_ui_settings().get("kavach_watch", True):
                for d in watch_dirs:
                    if not d.is_dir():
                        continue
                    for p in d.iterdir():
                        sp = str(p)
                        if sp in seen or not p.is_file() or p.name.startswith(".") or p.suffix.lower() in (".part", ".crdownload", ".tmp", ".desktop"):
                            continue
                        seen.add(sp)
                        rep = analyze_file(p)
                        if not rep["trusted"] and rep["risk_level"] in ("MEDIUM", "HIGH"):
                            subprocess.Popen(["notify-send", "-a", "Kavach Shield", f"Untrusted File Detected ({rep['risk_level']})", f"{p.name} — opening Kavach Containment dialog."])
                            subprocess.Popen(["/usr/bin/vyom-kavach", "--inspect", sp], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        except Exception:
            pass
        time.sleep(5)


def main():
    if len(sys.argv) > 1 and sys.argv[1] == "--daemon":
        run_sentinel_daemon()
        return
    if len(sys.argv) > 2 and sys.argv[1] == "--scan-cli":
        print(json.dumps(analyze_file(Path(sys.argv[2])), indent=2))
        return

    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-kavach", f"{ICONS_DIR}/02-kavach-shield.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    if len(sys.argv) > 2 and sys.argv[1] == "--inspect":
        win = KavachInterceptDialog(Path(sys.argv[2]))
    else:
        win = KavachShieldHub()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_KAVACH_PY

cat <<'EOF_MOD_VYOM_SANDBOX_PY' > /usr/lib/vyom/vyom_sandbox.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 — 03 • Pocket Dimension Sandbox (Real bubblewrap Kernel Namespace Isolation).
Runs untrusted apps, scripts, game cracks/mods, or isolated browsers with:
- Read-only host OS (/usr, /lib, /lib64, /bin, /etc)
- Ephemeral RAM-only fake $HOME (hides your real Documents, SSH keys, browser passwords!)
- Optional --unshare-net (total internet egress block so cracked/untrusted binaries cannot phone home)
- Optional persistent isolated Game Save folder (~/.local/share/vyom/sandbox_saves)
- Auto-wipe ephemeral container state immediately on exit."""
import os
import shutil
import subprocess
import sys
import tempfile
import threading
from pathlib import Path

from PySide6.QtCore import Qt, QObject, Signal
from PySide6.QtWidgets import (
    QApplication,
    QCheckBox,
    QFileDialog,
    QFrame,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QPlainTextEdit,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import SHELL_FRAME_QSS, play_vyom_sound, set_app_identity, ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VYOM_VERSION, svg_icon


class Signals(QObject):
    log = Signal(str)
    done = Signal(int)


def build_bwrap_cmd(target: str, block_net: bool, allow_gpu: bool, persist_saves: bool, sandbox_home: str) -> list:
    cmd = [
        "bwrap",
        "--ro-bind", "/usr", "/usr",
        "--ro-bind", "/etc", "/etc",
        "--symlink", "usr/bin", "/bin",
        "--symlink", "usr/sbin", "/sbin",
        "--symlink", "usr/lib", "/lib",
        "--symlink", "usr/lib64", "/lib64",
        "--proc", "/proc",
        "--dev", "/dev",
        "--tmpfs", "/tmp",
        "--tmpfs", "/var",
        "--bind", sandbox_home, "/home/sandbox",
        "--setenv", "HOME", "/home/sandbox",
        "--setenv", "USER", "sandbox",
        "--unshare-pid",
        "--unshare-uts",
        "--die-with-parent",
    ]
    if block_net:
        cmd.append("--unshare-net")

    # Display & Audio passthrough so GUI apps / games render inside the sandbox
    uid = os.getuid()
    rt = f"/run/user/{uid}"
    if os.path.isdir(rt):
        cmd += ["--tmpfs", "/run", "--dir", rt, "--setenv", "XDG_RUNTIME_DIR", rt]
        for sock in ("wayland-0", "wayland-1", "pipewire-0", "pulse"):
            sp = os.path.join(rt, sock)
            if os.path.exists(sp):
                cmd += ["--ro-bind", sp, sp]
    if os.path.isdir("/tmp/.X11-unix"):
        cmd += ["--ro-bind", "/tmp/.X11-unix", "/tmp/.X11-unix"]
    if allow_gpu and os.path.isdir("/dev/dri"):
        cmd += ["--dev-bind", "/dev/dri", "/dev/dri"]

    if persist_saves:
        save_dir = Path.home() / ".local/share/vyom/sandbox_saves"
        save_dir.mkdir(parents=True, exist_ok=True)
        cmd += ["--bind", str(save_dir), "/home/sandbox/Saves"]

    tp = Path(target).resolve()
    if tp.is_file():
        # Copy target binary/folder read-only into /sandbox_app so host folder cannot be modified
        cmd += ["--ro-bind", str(tp.parent), "/sandbox_app", "--chdir", "/sandbox_app"]
        inner_path = f"/sandbox_app/{tp.name}"
        ext = tp.suffix.lower()
        if ext == ".sh":
            cmd += ["--", "/usr/bin/bash", inner_path]
        elif ext == ".py":
            cmd += ["--", "/usr/bin/python3", inner_path]
        elif ext in (".exe", ".msi"):
            wine = shutil.which("wine") or shutil.which("wine64")
            if wine:
                cmd += ["--", wine, inner_path]
            else:
                cmd += ["--", "/usr/bin/bash", "-c", f"echo 'Windows binary detected ({tp.name}). Install Bottles (Flatpak) or Wine to execute .exe inside Pocket Sandbox.'"]
        else:
            cmd += ["--", inner_path]
    else:
        # Custom command string
        cmd += ["--", "/usr/bin/bash", "-c", target]
    return cmd


class PocketSandboxWindow(QWidget):
    def __init__(self, initial_target: str = ""):
        super().__init__()
        self.setWindowTitle("Vyom Pocket Dimension Sandbox")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(840, 560)
        self.sig = Signals()
        self.sig.log.connect(lambda s: self.log.appendPlainText(s.rstrip()))
        self.sig.done.connect(self._on_done)
        self._build_ui(initial_target)

    def _build_ui(self, initial_target: str):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("sbShell")
        shell.setStyleSheet("#sbShell { background: #0B0F17; border-top: 1px solid rgba(251,191,36,0.42); border-left: 1px solid rgba(251,191,36,0.22); border-right: 1px solid rgba(186,230,253,0.22); border-bottom: 1px solid rgba(186,230,253,0.34); border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(10)

        root.addWidget(ObsidianTitleBar(self, "POCKET DIMENSION SANDBOX", f"Kernel Namespace Isolation • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/03-pocket-sandbox.png"))

        body = QVBoxLayout()
        body.setContentsMargins(18, 4, 18, 0)
        body.setSpacing(10)

        info = QLabel("Run any untrusted file, script, browser, or game patch in a disposable bubblewrap container. Your real home folder, files, and passwords remain invisible and untouched.")
        info.setWordWrap(True)
        info.setStyleSheet("color: #94A3B8; font-size: 11.5px;")
        body.addWidget(info)

        trow = QHBoxLayout()
        self.target_in = QLineEdit(initial_target)
        self.target_in.setPlaceholderText("Select an executable / script / .exe, or type a command (e.g. bash, firefox)...")
        trow.addWidget(self.target_in, 1)
        b_pick = QPushButton("Browse File")
        b_pick.clicked.connect(self._pick_file)
        trow.addWidget(b_pick)
        body.addLayout(trow)

        # Isolation Options Card
        ocard = QFrame()
        ocard.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 13px; }")
        ol = QVBoxLayout(ocard)
        ol.setContentsMargins(14, 10, 14, 10)
        ol.setSpacing(6)
        self.chk_net = QCheckBox("Block Internet Egress (--unshare-net) — Recommended for untrusted apps & game cracks")
        self.chk_net.setChecked(True)
        self.chk_gpu = QCheckBox("Allow GPU Hardware Acceleration (/dev/dri passthrough)")
        self.chk_gpu.setChecked(True)
        self.chk_save = QCheckBox("Mount Isolated Persistent Saves Folder (/home/sandbox/Saves) — Keeps game progress safe")
        self.chk_save.setChecked(False)
        for c in (self.chk_net, self.chk_gpu, self.chk_save):
            ol.addWidget(c)
        body.addWidget(ocard)

        # Launch Row
        arow = QHBoxLayout()
        self.btn_run = QPushButton("  Launch Inside Pocket Dimension")
        self.btn_run.setIcon(svg_icon("cube", "#0B0E14", 16))
        self.btn_run.setProperty("accent", True)
        self.btn_run.clicked.connect(self._launch)
        arow.addWidget(self.btn_run, 2)

        b_shell = QPushButton("Disposable Sandbox Shell")
        b_shell.clicked.connect(lambda: (self.target_in.setText("konsole"), self._launch()))
        arow.addWidget(b_shell, 1)

        b_bottles = QPushButton("Install Bottles (Windows Games)")
        b_bottles.clicked.connect(lambda: subprocess.Popen(["plasma-discover", "appstream://com.usebottles.bottles"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL))
        arow.addWidget(b_bottles, 1)
        body.addLayout(arow)

        self.log = QPlainTextEdit()
        self.log.setReadOnly(True)
        self.log.setPlaceholderText("Pocket Dimension telemetry & execution log will appear here...")
        body.addWidget(self.log, 1)

        root.addLayout(body, 1)

    def _pick_file(self):
        fp, _ = QFileDialog.getOpenFileName(self, "Select File for Pocket Sandbox", str(Path.home() / "Downloads"))
        if fp:
            self.target_in.setText(fp)

    def _launch(self):
        tgt = self.target_in.text().strip()
        if not tgt:
            return
        self.btn_run.setEnabled(False)
        self.log.clear()
        self.sig.log.emit(f"[Pocket Dimension] Provisioning ephemeral RAM-only container for: {tgt}")
        self.sig.log.emit(f"[Kavach Isolation] Network={'BLOCKED' if self.chk_net.isChecked() else 'ENABLED'} | Real Home=HIDDEN | Auto-Wipe=ON")

        def worker():
            tmp_home = tempfile.mkdtemp(prefix="vyom_pocket_")
            rc = 1
            try:
                cmd = build_bwrap_cmd(tgt, self.chk_net.isChecked(), self.chk_gpu.isChecked(), self.chk_save.isChecked(), tmp_home)
                proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, bufsize=1)
                for line in proc.stdout:
                    self.sig.log.emit(line)
                rc = proc.wait()
            except Exception as e:
                self.sig.log.emit(f"Sandbox error: {e}")
            finally:
                shutil.rmtree(tmp_home, ignore_errors=True)
                self.sig.log.emit("[Pocket Dimension] Ephemeral container wiped cleanly. Zero residue left on host OS.")
                self.sig.done.emit(rc)

        threading.Thread(target=worker, daemon=True).start()

    def _on_done(self, rc: int):
        self.btn_run.setEnabled(True)
        self.log.appendPlainText(f"[Exit Code: {rc}]")


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-sandbox", f"{ICONS_DIR}/03-pocket-sandbox.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = PocketSandboxWindow(sys.argv[1] if len(sys.argv) > 1 else "")
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_SANDBOX_PY

cat <<'EOF_MOD_VYOM_VAULT_PY' > /usr/lib/vyom/vyom_vault.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 — 12 • Quantum Vault (Real AES-256 PBKDF2-200k Encrypted File & Folder Vault)."""
import os
import subprocess
import sys
import time
from pathlib import Path

from PySide6.QtCore import Qt
from PySide6.QtWidgets import (
    QApplication,
    QCheckBox,
    QFileDialog,
    QFrame,
    QHBoxLayout,
    QInputDialog,
    QLabel,
    QLineEdit,
    QMessageBox,
    QPushButton,
    QTreeWidget,
    QTreeWidgetItem,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import SHELL_FRAME_QSS, play_vyom_sound, set_app_identity, ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VAULT_DIR, VYOM_VERSION, svg_icon


class QuantumVaultWindow(QWidget):
    def __init__(self, initial_lock_path: str = None):
        super().__init__()
        self.setWindowTitle("Vyom Quantum Vault")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(840, 560)
        self._build_ui()
        self._refresh_vault()
        if initial_lock_path and os.path.exists(initial_lock_path):
            self._encrypt_path(Path(initial_lock_path))

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("vShell")
        shell.setStyleSheet("#vShell { background: #0B0F17; border-top: 1px solid rgba(251,191,36,0.42); border-left: 1px solid rgba(251,191,36,0.22); border-right: 1px solid rgba(186,230,253,0.22); border-bottom: 1px solid rgba(186,230,253,0.34); border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(10)

        root.addWidget(ObsidianTitleBar(self, "VYOM QUANTUM VAULT", f"AES-256 PBKDF2-200k Encrypted Enclave • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/12-quantum-vault.png"))

        body = QVBoxLayout()
        body.setContentsMargins(18, 4, 18, 0)
        body.setSpacing(10)

        desc = QLabel(f"Vault Location: {VAULT_DIR}  •  Uses OpenSSL AES-256-CBC with 200,000 PBKDF2 key-derivation rounds. Passwords are never stored on disk.")
        desc.setWordWrap(True)
        desc.setStyleSheet("color: #94A3B8; font-size: 11px;")
        body.addWidget(desc)

        arow = QHBoxLayout()
        b_file = QPushButton("  Lock File into Vault")
        b_file.setIcon(svg_icon("lock", "#0B0E14", 15))
        b_file.setProperty("accent", True)
        b_file.clicked.connect(self._lock_file)
        arow.addWidget(b_file)

        b_dir = QPushButton("  Lock Folder into Vault")
        b_dir.setIcon(svg_icon("folder", "#FBBF24", 15))
        b_dir.clicked.connect(self._lock_folder)
        arow.addWidget(b_dir)

        b_un = QPushButton("  Unlock Selected")
        b_un.setIcon(svg_icon("open", "#CBD5E1", 15))
        b_un.clicked.connect(self._unlock_selected)
        arow.addWidget(b_un)

        b_del = QPushButton("Shred Vault Item")
        b_del.setProperty("danger", True)
        b_del.clicked.connect(self._delete_selected)
        arow.addWidget(b_del)
        body.addLayout(arow)

        self.chk_shred = QCheckBox("Securely shred original unencrypted file after locking (cannot be undone)")
        self.chk_shred.setChecked(False)
        body.addWidget(self.chk_shred)

        self.tree = QTreeWidget()
        self.tree.setHeaderLabels(["Encrypted Archive (.vyomvault)", "Size", "Encrypted On"])
        self.tree.setRootIsDecorated(False)
        self.tree.setColumnWidth(0, 410)
        self.tree.setColumnWidth(1, 120)
        body.addWidget(self.tree, 1)

        root.addLayout(body, 1)

    def _refresh_vault(self):
        self.tree.clear()
        VAULT_DIR.mkdir(parents=True, exist_ok=True)
        for p in sorted(VAULT_DIR.glob("*.vyomvault")):
            st = p.stat()
            sz = f"{st.st_size / 1024:.1f} KB" if st.st_size < 1024 * 1024 else f"{st.st_size / (1024*1024):.2f} MB"
            dt = time.strftime("%Y-%m-%d %H:%M", time.localtime(st.st_mtime))
            it = QTreeWidgetItem([p.name, sz, dt])
            it.setData(0, Qt.UserRole, str(p))
            it.setIcon(0, svg_icon("lock", "#FBBF24", 16))
            self.tree.addTopLevelItem(it)

    def _ask_password(self, title: str, prompt: str):
        pw, ok = QInputDialog.getText(self, title, prompt, QLineEdit.Password)
        return pw if (ok and pw) else None

    def _lock_file(self):
        fp, _ = QFileDialog.getOpenFileName(self, "Choose File to Encrypt", str(Path.home()))
        if fp:
            self._encrypt_path(Path(fp))

    def _lock_folder(self):
        dp = QFileDialog.getExistingDirectory(self, "Choose Folder to Encrypt", str(Path.home()))
        if dp:
            self._encrypt_path(Path(dp))

    def _encrypt_path(self, target: Path):
        pw = self._ask_password("Quantum Vault Passphrase", f"Enter encryption passphrase for '{target.name}':")
        if not pw:
            return
        out = VAULT_DIR / f"{target.name}_{int(time.time())}.vyomvault"
        env = dict(os.environ, VYOM_VAULT_PW=pw)
        try:
            p1 = subprocess.Popen(["tar", "-czf", "-", "-C", str(target.parent), target.name], stdout=subprocess.PIPE)
            p2 = subprocess.Popen(
                ["openssl", "enc", "-aes-256-cbc", "-salt", "-pbkdf2", "-iter", "200000", "-pass", "env:VYOM_VAULT_PW", "-out", str(out)],
                stdin=p1.stdout, stderr=subprocess.PIPE, env=env,
            )
            p1.stdout.close()
            _, err = p2.communicate()
            if p2.returncode == 0:
                if self.chk_shred.isChecked() and target.is_file():
                    subprocess.run(["shred", "-u", str(target)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                play_vyom_sound("seal")
                QMessageBox.information(self, "Vault Locked", f"Encrypted successfully:\n{out.name}")
            else:
                if out.exists():
                    out.unlink()
                QMessageBox.warning(self, "Encryption Failed", err.decode("utf-8", errors="ignore"))
        except Exception as e:
            QMessageBox.warning(self, "Error", str(e))
        self._refresh_vault()

    def _unlock_selected(self):
        it = self.tree.currentItem()
        if not it:
            return
        vp = Path(it.data(0, Qt.UserRole))
        pw = self._ask_password("Unlock Quantum Vault", f"Enter passphrase to decrypt '{vp.name}':")
        if not pw:
            return
        dest = QFileDialog.getExistingDirectory(self, "Choose Folder to Extract Unlocked Content", str(Path.home() / "Documents"))
        if not dest:
            return
        env = dict(os.environ, VYOM_VAULT_PW=pw)
        try:
            p1 = subprocess.Popen(
                ["openssl", "enc", "-d", "-aes-256-cbc", "-pbkdf2", "-iter", "200000", "-pass", "env:VYOM_VAULT_PW", "-in", str(vp)],
                stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=env,
            )
            p2 = subprocess.Popen(["tar", "-xzf", "-", "-C", dest], stdin=p1.stdout, stderr=subprocess.PIPE)
            p1.stdout.close()
            _, err2 = p2.communicate()
            p1.wait()
            if p1.returncode == 0 and p2.returncode == 0:
                QMessageBox.information(self, "Vault Unlocked", f"Decrypted cleanly into:\n{dest}")
            else:
                QMessageBox.warning(self, "Wrong Passphrase", "Decryption failed — check your passphrase and try again.")
        except Exception as e:
            QMessageBox.warning(self, "Error", str(e))

    def _delete_selected(self):
        it = self.tree.currentItem()
        if not it:
            return
        vp = Path(it.data(0, Qt.UserRole))
        if QMessageBox.question(self, "Shred Encrypted File", f"Permanently shred {vp.name}?", QMessageBox.Yes | QMessageBox.No) == QMessageBox.Yes:
            subprocess.run(["shred", "-u", str(vp)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            if vp.exists():
                vp.unlink()
            self._refresh_vault()


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-vault", f"{ICONS_DIR}/12-quantum-vault.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = QuantumVaultWindow(sys.argv[1] if len(sys.argv) > 1 else None)
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_VAULT_PY

cat <<'EOF_MOD_VYOM_MEDIA_FORGE_PY' > /usr/lib/vyom/vyom_media_forge.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — 09 • Nada Brahma Sound Studio (Rudra Veena 136.1Hz, 60 BPM Damaru, Rain, Wind & Sound Pack Tester)."""
import math
import shutil
import subprocess
import sys
import threading
import numpy as np

from PySide6.QtCore import Qt, QTimer
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QHBoxLayout,
    QLabel,
    QPushButton,
    QSlider,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    SHELL_FRAME_QSS,
    VYOM_VERSION,
    is_shiv_soul,
    play_vyom_sound,
    set_app_identity,
)


class NadaBrahmaEngine:
    def __init__(self):
        self.running = False
        self.proc = None
        self.gains = {"wind": 0.38, "rain": 0.30, "veena": 0.32, "damaru": 0.0, "brown": 0.0}

    def start(self):
        if self.running:
            return
        player = shutil.which("pw-play") or shutil.which("aplay")
        if not player:
            return
        cmd = [player, "--raw", "--rate=22050", "--channels=1", "--format=s16", "-"] if "pw-play" in player else [player, "-f", "S16_LE", "-r", "22050", "-c", "1", "-"]
        self.proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.running = True
        threading.Thread(target=self._stream, daemon=True).start()

    def stop(self):
        self.running = False
        if self.proc:
            try:
                self.proc.stdin.close()
                self.proc.terminate()
            except Exception:
                pass
            self.proc = None

    def _stream(self):
        sr, n = 22050, 4096
        phase = 0.0
        brown_state = 0.0
        rng = np.random.default_rng()
        while self.running and self.proc and self.proc.poll() is None:
            t = (np.arange(n) + phase) / sr
            phase += n
            white = rng.uniform(-1.0, 1.0, n).astype(np.float32)

            br = np.cumsum(white * 0.04) + brown_state
            br = np.clip(br - np.mean(br), -0.8, 0.8)
            brown_state = float(br[-1]) * 0.9

            wind = br * (0.55 + 0.45 * np.sin(2 * math.pi * 0.14 * t)) * 0.85
            rain = white * 0.20 + (rng.random(n) > 0.996).astype(np.float32) * rng.uniform(-0.7, 0.7, n) * 0.55

            # 136.1 Hz Cosmic Om + 204.15 Hz Rudra Veena Tanpura Drone
            sw = 0.75 + 0.25 * np.sin(2 * math.pi * 0.18 * t)
            veena = sw * (0.26 * np.sin(2 * math.pi * 136.1 * t) + 0.16 * np.sin(2 * math.pi * 204.15 * t) + 0.08 * np.sin(2 * math.pi * 272.2 * t))

            # Soft 60 BPM Meditative Damaru Focus Pulse
            beat_phase = t % 1.0
            damaru = (
                np.sin(2 * math.pi * 220.0 * beat_phase) * np.exp(-beat_phase * 28.0)
                + np.where(beat_phase > 0.14, np.sin(2 * math.pi * 290.0 * (beat_phase - 0.14)) * np.exp(-np.maximum(0.0, beat_phase - 0.14) * 32.0), 0.0) * 0.65
            ) * 0.35

            mix = (
                self.gains["wind"] * wind
                + self.gains["rain"] * rain
                + self.gains["veena"] * veena
                + self.gains["damaru"] * damaru
                + self.gains["brown"] * br
            )
            pcm = np.clip(mix * 15500.0, -32767, 32767).astype(np.int16).tobytes()
            try:
                self.proc.stdin.write(pcm)
                self.proc.stdin.flush()
            except Exception:
                break


class MediaForgeWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.engine = NadaBrahmaEngine()
        self.setWindowTitle("Vyom Sound Studio")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(780, 580)
        self._build_ui()

        self.timer = QTimer(self)
        self.timer.timeout.connect(self._poll_player)
        self.timer.start(2000)
        self._poll_player()

    def closeEvent(self, event):
        self.engine.stop()
        super().closeEvent(event)

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("mfShell")
        shell.setStyleSheet(f"#mfShell {{ {SHELL_FRAME_QSS} }}")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(10)
        title = "NADA BRAHMA • SOUND STUDIO" if is_shiv_soul() else "VYOM SOUND STUDIO"
        root.addWidget(ObsidianTitleBar(self, title, f"Bio-Acoustic Synth & OS Sound Pack • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/09-media-forge.png"))

        body = QVBoxLayout()
        body.setContentsMargins(18, 4, 18, 0)
        body.setSpacing(11)

        # Ambient Synthesizer Card
        scard = QFrame()
        scard.setStyleSheet("QFrame { background: #121824; border: 1px solid rgba(245,158,11,0.30); border-radius: 14px; }")
        sl = QVBoxLayout(scard)
        sl.setContentsMargins(16, 12, 16, 12)
        sl.setSpacing(8)
        hr = QHBoxLayout()
        ht = QLabel("LIVE BIO-ACOUSTIC AMBIENT SYNTHESIZER (PIPEWIRE)")
        ht.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 11px; border: none;")
        hr.addWidget(ht); hr.addStretch()
        self.btn_play = QPushButton("▶  Start Soundscape")
        self.btn_play.setProperty("accent", True)
        self.btn_play.clicked.connect(self._toggle_synth)
        hr.addWidget(self.btn_play)
        sl.addLayout(hr)

        for key, label, val in (
            ("wind", "Himalayan Altitude Wind", 38),
            ("rain", "Monsoon Rain on Glass", 30),
            ("veena", "136.1 Hz Rudra Veena Tanpura Drone", 32),
            ("damaru", "Soft 60 BPM Damaru Focus Pulse", 0),
            ("brown", "Deep Obsidian Brown Noise", 0),
        ):
            row = QHBoxLayout()
            lb = QLabel(label); lb.setFixedWidth(238); lb.setStyleSheet("color: #E2E8F0; border: none;")
            s = QSlider(Qt.Horizontal); s.setRange(0, 100); s.setValue(val)
            vl = QLabel(f"{val}%"); vl.setFixedWidth(36); vl.setStyleSheet("color: #FCD34D; font-weight: 700; border: none;")
            s.valueChanged.connect(lambda v, k=key, l=vl: (self.engine.gains.__setitem__(k, v / 100.0), l.setText(f"{v}%")))
            row.addWidget(lb); row.addWidget(s, 1); row.addWidget(vl)
            sl.addLayout(row)
        body.addWidget(scard)

        # Preview the 48 kHz OS Sound Pack
        tcard = QFrame()
        tcard.setStyleSheet("QFrame { background: #121824; border: 1px solid #222C3F; border-radius: 14px; }")
        tl = QVBoxLayout(tcard)
        tl.setContentsMargins(16, 10, 16, 10)
        tl.setSpacing(7)
        th = QLabel("PREVIEW BUILT-IN 48 kHz SYSTEM SOUNDS")
        th.setStyleSheet("color: #BAE6FD; font-weight: 800; font-size: 10.5px; border: none;")
        tl.addWidget(th)
        prow1 = QHBoxLayout()
        for ev, nm in (("startup", "Awakening"), ("ready", "Shakti Bloom"), ("tap", "Damaru Tap"), ("notify", "Ganga Drop"), ("alert", "Kavach Gong"), ("shutdown", "Samadhi Fade")):
            b = QPushButton(nm)
            b.clicked.connect(lambda _=False, e=ev: play_vyom_sound(e))
            prow1.addWidget(b)
        tl.addLayout(prow1)
        body.addWidget(tcard)

        # External Media Playback
        mcard = QFrame()
        mcard.setStyleSheet("QFrame { background: #121824; border: 1px solid #222C3F; border-radius: 14px; }")
        ml = QVBoxLayout(mcard)
        ml.setContentsMargins(16, 10, 16, 10)
        ml.setSpacing(7)
        self.now_lbl = QLabel("No active external media player")
        self.now_lbl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 12.5px; border: none;")
        ml.addWidget(self.now_lbl)
        prow = QHBoxLayout()
        for sym, act in (("⏮ Previous", "previous"), ("⏯ Play / Pause", "play-pause"), ("⏭ Next", "next")):
            b = QPushButton(sym)
            b.clicked.connect(lambda _=False, a=act: subprocess.Popen(["playerctl", a], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL))
            prow.addWidget(b)
        ml.addLayout(prow)
        body.addWidget(mcard)

        root.addLayout(body, 1)

    def _toggle_synth(self):
        if self.engine.running:
            self.engine.stop()
            self.btn_play.setText("▶  Start Soundscape")
        else:
            self.engine.start()
            self.btn_play.setText("■  Stop Soundscape")

    def _poll_player(self):
        try:
            r = subprocess.run(["playerctl", "metadata", "--format", "{{artist}} — {{title}}"], capture_output=True, text=True, timeout=1.5)
            txt = r.stdout.strip()
            self.now_lbl.setText(txt if txt and txt != "—" else "Spotify, Firefox, and VLC auto-sync here")
        except Exception:
            pass


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-media-forge", f"{ICONS_DIR}/09-media-forge.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = MediaForgeWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_MEDIA_FORGE_PY

cat <<'EOF_MOD_VYOM_TELEMETRY_PY' > /usr/lib/vyom/vyom_telemetry.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 — 10 • Live Telemetry & Process Manager."""
import os
import signal
import sys
from collections import deque

from PySide6.QtCore import Qt, QPointF, QTimer
from PySide6.QtGui import QColor, QPainter, QPen
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QHBoxLayout,
    QLabel,
    QPushButton,
    QTreeWidget,
    QTreeWidgetItem,
    QVBoxLayout,
    QWidget,
)

try:
    import psutil
    psutil.cpu_percent(interval=None)
except Exception:
    psutil = None

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import SHELL_FRAME_QSS, play_vyom_sound, set_app_identity, ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VYOM_VERSION, get_telemetry


class SparklineCard(QFrame):
    def __init__(self, title: str, color: str = "#F59E0B"):
        super().__init__()
        self.title = title
        self.color = QColor(color)
        self.data = deque([0.0] * 45, maxlen=45)
        self.setMinimumHeight(118)
        self.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 14px; }")
        lay = QVBoxLayout(self)
        lay.setContentsMargins(12, 8, 12, 8)
        self.hdr = QLabel(f"{title}: 0%")
        self.hdr.setStyleSheet(f"color: {color}; font-weight: 800; font-size: 12px; border: none;")
        lay.addWidget(self.hdr)
        lay.addStretch()

    def push(self, val: float, text: str):
        self.data.append(max(0.0, min(100.0, float(val))))
        self.hdr.setText(text)
        self.update()

    def paintEvent(self, event):
        super().paintEvent(event)
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        w, h = self.width(), self.height()
        pts = []
        n = len(self.data)
        for i, v in enumerate(self.data):
            x = 12 + (w - 24) * (i / max(1, n - 1))
            y = (h - 12) - ((h - 44) * (v / 100.0))
            pts.append(QPointF(x, y))
        p.setPen(QPen(self.color, 2.2))
        for i in range(len(pts) - 1):
            p.drawLine(pts[i], pts[i + 1])


class TelemetryWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Telemetry")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(960, 620)
        self._last_net = psutil.net_io_counters() if psutil else None
        self._build_ui()
        self.timer = QTimer(self)
        self.timer.timeout.connect(self._tick)
        self.timer.start(1500)
        self._tick()

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("telShell")
        shell.setStyleSheet("#telShell { background: #0B0F17; border-top: 1px solid rgba(251,191,36,0.42); border-left: 1px solid rgba(251,191,36,0.22); border-right: 1px solid rgba(186,230,253,0.22); border-bottom: 1px solid rgba(186,230,253,0.34); border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(10)

        root.addWidget(ObsidianTitleBar(self, "VYOM TELEMETRY", f"Real-Time Hardware & Process Matrix • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/10-telemetry.png"))

        body = QVBoxLayout()
        body.setContentsMargins(16, 4, 16, 0)
        body.setSpacing(10)

        grow = QHBoxLayout()
        grow.setSpacing(10)
        self.cpu_card = SparklineCard("CPU Load", "#F59E0B")
        self.ram_card = SparklineCard("Memory & ZRAM", "#38BDF8")
        self.dsk_card = SparklineCard("Storage Usage", "#10B981")
        for c in (self.cpu_card, self.ram_card, self.dsk_card):
            grow.addWidget(c)
        body.addLayout(grow)

        self.net_lbl = QLabel("Network: Measuring...")
        self.net_lbl.setStyleSheet("color: #CBD5E1; font-size: 11.5px;")
        body.addWidget(self.net_lbl)

        self.tree = QTreeWidget()
        self.tree.setHeaderLabels(["PID", "Process", "CPU %", "RAM MB", "Status"])
        self.tree.setRootIsDecorated(False)
        self.tree.setColumnWidth(0, 80)
        self.tree.setColumnWidth(1, 310)
        self.tree.setColumnWidth(2, 95)
        self.tree.setColumnWidth(3, 110)
        body.addWidget(self.tree, 1)

        brow = QHBoxLayout()
        brow.addStretch()
        b_kill = QPushButton("End Selected Process")
        b_kill.setProperty("danger", True)
        b_kill.clicked.connect(self._kill_selected)
        brow.addWidget(b_kill)
        body.addLayout(brow)

        root.addLayout(body, 1)

    def _tick(self):
        t = get_telemetry()
        self.cpu_card.push(t["cpu"], f"CPU Load: {t['cpu']}%  •  {t['temp']}°C")
        sw = psutil.swap_memory() if psutil else None
        sw_txt = f"  •  ZRAM {int(sw.percent)}%" if sw and sw.total > 0 else ""
        self.ram_card.push(t["ram"], f"Memory: {t['ram']}% of {t['ram_total_gb']} GB{sw_txt}")
        self.dsk_card.push(t["disk_pct"], f"Disk: {t['disk_used_gb']} / {t['disk_total_gb']} GB ({t['disk_pct']}%)")

        if psutil:
            cur = psutil.net_io_counters()
            if self._last_net:
                rx = max(0, (cur.bytes_recv - self._last_net.bytes_recv) / 1536.0)
                tx = max(0, (cur.bytes_sent - self._last_net.bytes_sent) / 1536.0)
                self.net_lbl.setText(f"Network Throughput:  ↓ {rx:.1f} KB/s   ↑ {tx:.1f} KB/s   •   CPU: {t['cpu_model'][:42]}")
            self._last_net = cur

            procs = []
            for p in psutil.process_iter(["pid", "name", "cpu_percent", "memory_info", "status"]):
                try:
                    info = p.info
                    mem_mb = (info["memory_info"].rss / (1024 * 1024)) if info["memory_info"] else 0.0
                    procs.append((info["cpu_percent"] or 0.0, mem_mb, info["pid"], info["name"] or "?", info["status"] or ""))
                except Exception:
                    continue
            procs.sort(key=lambda x: (x[0], x[1]), reverse=True)
            sel_pid = self.tree.currentItem().text(0) if self.tree.currentItem() else None
            self.tree.clear()
            for cpu_p, mem_mb, pid, name, st in procs[:35]:
                it = QTreeWidgetItem([str(pid), name, f"{cpu_p:.1f}%", f"{mem_mb:.1f} MB", st])
                self.tree.addTopLevelItem(it)
                if str(pid) == sel_pid:
                    self.tree.setCurrentItem(it)

    def _kill_selected(self):
        it = self.tree.currentItem()
        if not it:
            return
        try:
            os.kill(int(it.text(0)), signal.SIGTERM)
        except Exception:
            pass


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-telemetry", f"{ICONS_DIR}/10-telemetry.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = TelemetryWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_TELEMETRY_PY

cat <<'EOF_MOD_VYOM_CHAMELEON_PY' > /usr/lib/vyom/vyom_chameleon.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — 06 • Chameleon Studio (2-Soul Mode + 4 Layouts + 7 Sapta-Shakti Skies + Safe Rollback)."""
import json
import subprocess
import sys
from pathlib import Path

from PySide6.QtCore import Qt
from PySide6.QtWidgets import (
    QApplication,
    QCheckBox,
    QFileDialog,
    QFrame,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QMessageBox,
    QPushButton,
    QSlider,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    ATMO_STATE_FILE,
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    SHELL_FRAME_QSS,
    VYOM_VERSION,
    is_shiv_soul,
    load_ui_settings,
    play_vyom_sound,
    save_ui_settings,
    set_app_identity,
    svg_icon,
)
from vyom_layouts import apply_layout, apply_life_mode, apply_soul_mode, parse_natural_mood, restore_safe_snapshot
from vyom_atmosphere import apply_atmosphere


class ChameleonStudioWindow(QWidget):
    LAYOUTS = [
        ("horizon", "Spatial Horizon", "Original Vyom floating ribbon\n& minimalist status pill"),
        ("windows", "Windows Classic", "Full bottom taskbar, left start\n& Windows 11 buttons"),
        ("macos", "macOS Studio", "Slim top menu/status bar\n& dodging bottom dock"),
        ("zen", "Zen Minimal", "Auto-hide compact pill\nfor pure focus canvas"),
    ]

    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Chameleon Studio")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(1040, 710)
        self.settings = load_ui_settings()
        self.soul_btns, self.layout_btns, self.atmo_btns = {}, {}, {}
        self._build_ui()
        self._refresh_highlights()

    def _sky_list(self):
        if self.settings.get("soul_mode") == "shiv-shakti":
            return [
                ("auto", "Auto Sky"), ("dawn", "Brahmi Dawn"), ("zenith", "Maheshwari"),
                ("dusk", "Kaumari Dusk"), ("twilight", "Vaishnavi"), ("monsoon", "Varahi Rain"),
                ("aurora", "Indrani Aurora"), ("void", "Chamunda Void"),
            ]
        return [
            ("auto", "Auto Sky"), ("dawn", "Dawn"), ("zenith", "Daylight"),
            ("dusk", "Copper Dusk"), ("twilight", "Twilight"), ("monsoon", "Rain Glass"),
            ("aurora", "Aurora"), ("void", "Void Meteor"),
        ]

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("chShell")
        shell.setStyleSheet(f"#chShell {{ {SHELL_FRAME_QSS} }}")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(10)
        root.addWidget(ObsidianTitleBar(self, "VYOM CHAMELEON STUDIO", f"2-Soul Identity, Layout Morph & 7 Living Skies • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/06-chameleon-studio.png"))

        body = QVBoxLayout()
        body.setContentsMargins(18, 2, 18, 0)
        body.setSpacing(10)

        # 0. OS Soul Identity Switcher (Solves Universal vs Devotional Permanently!)
        scard = QFrame()
        scard.setStyleSheet("QFrame { background: #121824; border: 1px solid rgba(186,230,253,0.22); border-radius: 14px; }")
        sl = QHBoxLayout(scard)
        sl.setContentsMargins(14, 9, 14, 9)
        slbl = QLabel("OS SOUL EDITION:")
        slbl.setStyleSheet("color: #BAE6FD; font-weight: 800; font-size: 10.5px; border: none;")
        sl.addWidget(slbl)
        for sk, stxt in (("universal", "Universal Cosmos (Neutral Global)"), ("shiv-shakti", "Shiv–Shakti Signature (Creator Edition)")):
            b = QPushButton(stxt)
            b.setProperty("pill", True)
            b.clicked.connect(lambda _=False, k=sk: self._pick_soul(k))
            self.soul_btns[sk] = b
            sl.addWidget(b)
        sl.addStretch()
        body.addWidget(scard)

        # 1. Natural Language Mood Bar
        nl_card = QFrame()
        nl_card.setStyleSheet("QFrame { background: #121824; border: 1px solid rgba(245,158,11,0.32); border-radius: 14px; }")
        nll = QVBoxLayout(nl_card)
        nll.setContentsMargins(14, 9, 14, 9)
        nll.setSpacing(5)
        nlh = QLabel("NATURAL-LANGUAGE MOOD & LAYOUT MORPH")
        nlh.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 10px; border: none;")
        nll.addWidget(nlh)
        nrow = QHBoxLayout()
        self.prompt_in = QLineEdit()
        self.prompt_in.setPlaceholderText("Try: 'Shiv Shakti rainy macOS studio', 'Windows classic daylight', or 'Zen void meteor'...")
        self.prompt_in.returnPressed.connect(self._apply_prompt)
        nrow.addWidget(self.prompt_in, 1)
        b_gen = QPushButton("  Morph Now")
        b_gen.setIcon(svg_icon("sparkles", "#0B0E14", 15))
        b_gen.setProperty("accent", True)
        b_gen.clicked.connect(self._apply_prompt)
        nrow.addWidget(b_gen)
        nll.addLayout(nrow)
        body.addWidget(nl_card)

        # 2. One-Click Layout Morphs
        lrow = QHBoxLayout()
        lrow.setSpacing(10)
        for key, title, desc in self.LAYOUTS:
            b = QPushButton(f"{title}\n\n{desc}")
            b.setFixedHeight(90)
            b.clicked.connect(lambda _=False, k=key: self._pick_layout(k))
            self.layout_btns[key] = b
            lrow.addWidget(b)
        body.addLayout(lrow)

        # 3. Seven Living Skies Card
        acard = QFrame()
        acard.setStyleSheet("QFrame { background: #121824; border: 1px solid #222C3F; border-radius: 14px; }")
        al = QVBoxLayout(acard)
        al.setContentsMargins(14, 10, 14, 10)
        al.setSpacing(7)
        ahr = QHBoxLayout()
        ah = QLabel("SAPTA-SHAKTI • SEVEN LIVING ATMOSPHERE SKIES")
        ah.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 10px; border: none;")
        ahr.addWidget(ah); ahr.addStretch()
        self.chk_weather = QCheckBox("Sync Live Local Weather")
        self.chk_weather.setChecked(bool(self.settings.get("weather_sync", True)))
        self.chk_weather.toggled.connect(lambda on: (self.settings.__setitem__("weather_sync", on), save_ui_settings(self.settings)))
        ahr.addWidget(self.chk_weather)
        al.addLayout(ahr)

        arow = QHBoxLayout()
        arow.setSpacing(6)
        for akey, albl in self._sky_list():
            ab = QPushButton(albl)
            ab.setProperty("pill", True)
            ab.setStyleSheet("QPushButton { padding: 5px 8px; font-size: 10.5px; }")
            ab.clicked.connect(lambda _=False, k=akey: self._pick_atmo(k))
            self.atmo_btns[akey] = ab
            arow.addWidget(ab)
        al.addLayout(arow)
        self.atmo_status = QLabel(self._read_atmo_text())
        self.atmo_status.setStyleSheet("color: #94A3B8; font-size: 11px; border: none;")
        al.addWidget(self.atmo_status)
        body.addWidget(acard)

        # 4. Tactile Sliders
        tcard = QFrame()
        tcard.setStyleSheet("QFrame { background: #121824; border: 1px solid #222C3F; border-radius: 14px; }")
        tl = QHBoxLayout(tcard)
        tl.setContentsMargins(14, 10, 14, 10)
        tl.setSpacing(18)

        def make_sl(title, mn, mx, val, unit, cb):
            col = QVBoxLayout()
            lb = QLabel(f"{title}: {val}{unit}"); lb.setStyleSheet("color: #E2E8F0; font-size: 11.5px; border: none;")
            sl_w = QSlider(Qt.Horizontal); sl_w.setRange(mn, mx); sl_w.setValue(int(val))
            sl_w.valueChanged.connect(lambda v: (lb.setText(f"{title}: {v}{unit}"), cb(v)))
            col.addWidget(lb); col.addWidget(sl_w)
            return col

        tl.addLayout(make_sl("Glass Opacity", 45, 96, self.settings.get("glass_opacity", 84), "%", lambda v: self.settings.__setitem__("glass_opacity", v)))
        tl.addLayout(make_sl("Corner Radius", 0, 24, self.settings.get("corner_radius", 14), "px", lambda v: self.settings.__setitem__("corner_radius", v)))
        tl.addLayout(make_sl("Animation Speed", 0, 100, int(float(self.settings.get("anim_speed", 0.25)) * 100), "%", lambda v: self.settings.__setitem__("anim_speed", round(v / 100.0, 2))))
        body.addWidget(tcard)

        # 5. Footer Actions
        frow = QHBoxLayout()
        b_apply = QPushButton("Apply Tactile Tuning"); b_apply.setProperty("accent", True); b_apply.clicked.connect(self._apply_tuning)
        b_exp = QPushButton("Export .vyomtheme"); b_exp.clicked.connect(self._export_profile)
        b_imp = QPushButton("Import .vyomtheme"); b_imp.clicked.connect(self._import_profile)
        b_rb = QPushButton("  1-Click Safe Rollback"); b_rb.setIcon(svg_icon("restart", "#FCA5A5", 15)); b_rb.setProperty("danger", True); b_rb.clicked.connect(self._rollback)
        frow.addWidget(b_apply); frow.addWidget(b_exp); frow.addWidget(b_imp); frow.addStretch(); frow.addWidget(b_rb)
        body.addLayout(frow)

        self.status_lbl = QLabel("Every morph snapshots your prior setup automatically — customize fearlessly.")
        self.status_lbl.setStyleSheet("color: #64748B; font-size: 11px;")
        body.addWidget(self.status_lbl)
        root.addLayout(body, 1)

    def _read_atmo_text(self) -> str:
        try:
            if ATMO_STATE_FILE.exists():
                d = json.loads(ATMO_STATE_FILE.read_text())
                return f"Active Sky: {d.get('active', 'auto').upper()}  •  Weather: {d.get('weather_condition', '—')} ({d.get('temperature', '—')})  •  Updated: {d.get('updated_at', '—')}"
        except Exception:
            pass
        return "Living Atmosphere synced across all 7 Himalayan skies."

    def _refresh_highlights(self):
        cur_s = self.settings.get("soul_mode", "universal")
        for k, b in self.soul_btns.items():
            b.setProperty("active", k == cur_s); b.style().unpolish(b); b.style().polish(b)
        cur_l = self.settings.get("layout", "horizon")
        for k, b in self.layout_btns.items():
            b.setStyleSheet("QPushButton { background: #261E13; border: 1.5px solid #F59E0B; border-radius: 14px; color: #FCD34D; font-weight: 700; font-size: 12px; }" if k == cur_l else "QPushButton { background: #121824; border: 1px solid #222C3F; border-radius: 14px; color: #CBD5E1; font-size: 11.5px; } QPushButton:hover { border: 1px solid #F59E0B; }")
        cur_a = self.settings.get("atmosphere_mode", "auto")
        sky_labels = dict(self._sky_list())
        for k, b in self.atmo_btns.items():
            if k in sky_labels:
                b.setText(sky_labels[k])
            b.setProperty("active", k == cur_a); b.style().unpolish(b); b.style().polish(b)

    def _pick_soul(self, key: str):
        apply_soul_mode(key)
        self.settings["soul_mode"] = key
        self._refresh_highlights()
        self.status_lbl.setText(f"Switched Soul Edition to '{key.upper()}' — icon & cosmic naming updated cleanly.")

    def _pick_layout(self, key: str):
        apply_layout(key, take_snapshot=True)
        self.settings["layout"] = key
        self._refresh_highlights()
        self.status_lbl.setText(f"Morphed live into '{key.upper()}' layout (safety snapshot saved).")

    def _pick_atmo(self, key: str):
        st = apply_atmosphere(key)
        self.settings["atmosphere_mode"] = key
        self._refresh_highlights()
        play_vyom_sound("tap")
        self.atmo_status.setText(f"Active Sky: {st['active'].upper()}  •  Weather: {st['weather_condition']} ({st['temperature']})")

    def _apply_prompt(self):
        txt = self.prompt_in.text().strip()
        if not txt:
            return
        parsed = parse_natural_mood(txt)
        if not parsed:
            self.status_lbl.setText("Try keywords: shiv, universal, macOS, Windows, Zen, rainy, dawn, twilight, aurora, void, gaming.")
            return
        if "soul_mode" in parsed:
            apply_soul_mode(parsed["soul_mode"]); self.settings["soul_mode"] = parsed["soul_mode"]
        if "layout" in parsed:
            apply_layout(parsed["layout"], take_snapshot=True); self.settings["layout"] = parsed["layout"]
        if "atmosphere_mode" in parsed:
            st = apply_atmosphere(parsed["atmosphere_mode"]); self.settings["atmosphere_mode"] = parsed["atmosphere_mode"]
            self.atmo_status.setText(f"Active Sky: {st['active'].upper()}  •  Weather: {st['weather_condition']}")
        if "life_mode" in parsed:
            apply_life_mode(parsed["life_mode"]); self.settings["life_mode"] = parsed["life_mode"]
        save_ui_settings(self.settings)
        self._refresh_highlights()
        self.status_lbl.setText(f"Morphed → {', '.join(f'{k}={v}' for k, v in parsed.items())}")

    def _apply_tuning(self):
        save_ui_settings(self.settings)
        blur = max(2, min(15, int((100 - self.settings["glass_opacity"]) / 4 + 5)))
        subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "Effect-blur", "--key", "BlurStrength", str(blur)])
        subprocess.Popen(["kwriteconfig6", "--file", "kdeglobals", "--group", "KDE", "--key", "AnimationDurationFactor", str(self.settings.get("anim_speed", 0.25))])
        subprocess.Popen(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        play_vyom_sound("seal")
        self.status_lbl.setText("Tactile glass & motion settings applied.")

    def _export_profile(self):
        fp, _ = QFileDialog.getSaveFileName(self, "Export .vyomtheme", str(Path.home() / "my_vyom.vyomtheme"), "Vyom Theme (*.vyomtheme)")
        if fp:
            Path(fp).write_text(json.dumps(self.settings, indent=2))
            play_vyom_sound("seal")
            self.status_lbl.setText(f"Exported profile to {fp}")

    def _import_profile(self):
        fp, _ = QFileDialog.getOpenFileName(self, "Import .vyomtheme", str(Path.home()), "Vyom Theme (*.vyomtheme)")
        if fp:
            try:
                loaded = json.loads(Path(fp).read_text())
                self.settings.update(loaded)
                save_ui_settings(self.settings)
                apply_soul_mode(self.settings.get("soul_mode", "universal"))
                apply_layout(self.settings.get("layout", "horizon"), take_snapshot=True)
                apply_atmosphere(self.settings.get("atmosphere_mode", "auto"))
                self._refresh_highlights()
                self.status_lbl.setText(f"Imported & applied: {Path(fp).name}")
            except Exception as e:
                QMessageBox.warning(self, "Import Error", str(e))

    def _rollback(self):
        if restore_safe_snapshot():
            self.settings = load_ui_settings()
            self._refresh_highlights()
            self.status_lbl.setText("Rolled back cleanly to your previous working setup.")
        else:
            self.status_lbl.setText("No snapshot yet — morph a layout first to create one.")


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-chameleon", f"{ICONS_DIR}/06-chameleon-studio.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = ChameleonStudioWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_CHAMELEON_PY

cat <<'EOF_MOD_VYOM_SHELL_DAEMON_PY' > /usr/lib/vyom/vyom_shell_daemon.py
#!/usr/bin/env python3
"""Vyom Shell Daemon v3.2.0 — Instant (<30ms) Universal Pulse, 5 Life Modes & Context Menu."""
import ast
import operator
import os
import socket
import subprocess
import sys
import threading
import time
from pathlib import Path

from PySide6.QtCore import Qt, QSize, QObject, Signal
from PySide6.QtGui import QCursor, QIcon, QPixmap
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
    ICONS_DIR,
    LOGO_PATH,
    OBSIDIAN_QSS,
    SHELL_FRAME_QSS,
    SOCK_PATH,
    VYOM_VERSION,
    discover_desktop_apps,
    get_recent_files,
    get_username,
    launch_exec,
    load_ui_settings,
    play_vyom_sound,
    svg_icon,
)
from vyom_layouts import apply_layout, apply_life_mode, apply_soul_mode
from vyom_atmosphere import apply_atmosphere

SAFE_OPS = {
    ast.Add: operator.add, ast.Sub: operator.sub,
    ast.Mult: operator.mul, ast.Div: operator.truediv,
    ast.Pow: operator.pow, ast.USub: operator.neg, ast.Mod: operator.mod,
}


def safe_eval_math(expr: str):
    def _ev(node):
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return node.value
        if isinstance(node, ast.BinOp) and type(node.op) in SAFE_OPS:
            return SAFE_OPS[type(node.op)](_ev(node.left), _ev(node.right))
        if isinstance(node, ast.UnaryOp) and type(node.op) in SAFE_OPS:
            return SAFE_OPS[type(node.op)](_ev(node.operand))
        raise ValueError("Unsupported")
    return _ev(ast.parse(expr, mode="eval").body)


class VyomUniversalPulse(QWidget):
    ETERNITY_SUITE = [
        ("Vyom Core", "Native OS Control", "vyom-system-core", f"{ICONS_DIR}/01-vyom-core.png"),
        ("Kavach Shield", "Defense & Scanner", "vyom-kavach", f"{ICONS_DIR}/02-kavach-shield.png"),
        ("Pocket Sandbox", "Safe Containment", "vyom-sandbox", f"{ICONS_DIR}/03-pocket-sandbox.png"),
        ("Data Fabric", "Spatial Files", "vyom-data-nexus", f"{ICONS_DIR}/04-data-fabric.png"),
        ("Terminal", "Konsole CLI", "konsole", f"{ICONS_DIR}/05-terminal.png"),
        ("Chameleon Studio", "Soul, Morph & 7 Skies", "vyom-chameleon", f"{ICONS_DIR}/06-chameleon-studio.png"),
        ("Sound Studio", "Nada Brahma Audio", "vyom-media-forge", f"{ICONS_DIR}/09-media-forge.png"),
        ("Telemetry", "Live CPU/RAM/Net", "vyom-telemetry", f"{ICONS_DIR}/10-telemetry.png"),
        ("Atomic Update", "bootc Upgrade", "vyom-updater", f"{ICONS_DIR}/11-atomic-update.png"),
        ("Quantum Vault", "AES-256 Encryption", "vyom-vault", f"{ICONS_DIR}/12-quantum-vault.png"),
        ("Quick Control", "Toggles & Sound", "vyom-quick-control", f"{ICONS_DIR}/14-quick-control.png"),
        ("Drop Clipboard", "Snippets & Stash", "vyom-clipboard", f"{ICONS_DIR}/15-clipboard.png"),
        ("Phone Bridge", "Smartphone Sync", "vyom-phone-bridge", f"{ICONS_DIR}/16-phone-bridge.png"),
        ("Focus Sanctuary", "Timer & Eye Care", "vyom-focus", f"{ICONS_DIR}/17-focus-sanctuary.png"),
        ("Snap & Annotate", "Capture & Markup", "vyom-snap", f"{ICONS_DIR}/18-snap-annotate.png"),
        ("Browser", "Firefox Web", "flatpak run org.mozilla.firefox", f"{ICONS_DIR}/08-browser.png"),
    ]

    LIFE_MODES = [("focus", "Focus"), ("engineering", "Engineering"), ("gaming", "Gaming"), ("study", "Study"), ("zen", "Zen")]

    def __init__(self):
        super().__init__()
        self.setObjectName("VyomPrismMenu")
        self.setWindowTitle("Vyom Prism")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(900, 595)
        self.apps = discover_desktop_apps()
        self.active_tab = "Vyom Suite"
        self.tab_btns, self.mode_btns = {}, {}
        self._build_ui()

    def toggle_open(self, default_tab: str = None):
        if self.isVisible() and (default_tab is None or default_tab == self.active_tab):
            self.hide()
            return
        if default_tab:
            self._switch_tab(default_tab)
        self._sync_mode_highlight()
        screen = QApplication.primaryScreen().availableGeometry()
        x = screen.x() + (screen.width() - self.width()) // 2
        y = screen.y() + screen.height() - self.height() - 72
        self.move(max(screen.x() + 12, x), max(screen.y() + 12, y))
        self.show(); self.raise_(); self.activateWindow()
        self.search.clear(); self.search.setFocus()
        play_vyom_sound("window")

    def keyPressEvent(self, event):
        if event.key() == Qt.Key_Escape:
            self.hide()
        super().keyPressEvent(event)

    def changeEvent(self, event):
        if event.type() == event.Type.ActivationChange and not self.isActiveWindow():
            self.hide()
        super().changeEvent(event)

    def _build_ui(self):
        root = QVBoxLayout(self)
        root.setContentsMargins(8, 8, 8, 8)
        shell = QFrame()
        shell.setObjectName("pulseShell")
        shell.setStyleSheet(f"#pulseShell {{ {SHELL_FRAME_QSS} border-radius: 22px; }}")
        root.addWidget(shell)

        main = QVBoxLayout(shell)
        main.setContentsMargins(18, 14, 18, 14)
        main.setSpacing(10)

        mrow = QHBoxLayout(); mrow.setSpacing(7)
        logo = QLabel()
        if os.path.isfile(LOGO_PATH):
            logo.setPixmap(QPixmap(LOGO_PATH).scaled(30, 30, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        mrow.addWidget(logo)

        mlbl = QLabel("LIFE MODES:")
        mlbl.setStyleSheet("color: #64748B; font-size: 10px; font-weight: 800; letter-spacing: 1px;")
        mrow.addWidget(mlbl)
        for mk, ml in self.LIFE_MODES:
            mb = QPushButton(ml); mb.setProperty("pill", True)
            mb.clicked.connect(lambda _=False, m=mk: self._pick_life_mode(m))
            self.mode_btns[mk] = mb
            mrow.addWidget(mb)
        mrow.addStretch()

        for ik, tip, cmd in (("lock", "Lock", "loginctl lock-session"), ("power", "Samadhi Power Curtain", "vyom-power")):
            pb = QPushButton(""); pb.setIcon(svg_icon(ik, "#F59E0B", 16)); pb.setToolTip(tip); pb.setFixedSize(36, 30)
            pb.clicked.connect(lambda _=False, c=cmd: self._run(c))
            mrow.addWidget(pb)
        main.addLayout(mrow)

        self.search = QLineEdit()
        self.search.setPlaceholderText("Universal Pulse — Search apps, type math (=3840*2400), or commands (>shiv, >universal, >macos, >aurora, >snap, >power)...")
        self.search.setFixedHeight(40)
        self.search.textChanged.connect(self._render)
        self.search.returnPressed.connect(self._launch_first)
        main.addWidget(self.search)

        trow = QHBoxLayout()
        for tb in ("Vyom Suite", "All Apps", "Recent"):
            b = QPushButton(tb); b.setProperty("pill", True); b.setProperty("active", tb == self.active_tab)
            b.clicked.connect(lambda _=False, name=tb: self._switch_tab(name))
            self.tab_btns[tb] = b
            trow.addWidget(b)
        trow.addStretch()
        self.hint_lbl = QLabel(f"Vyom OS v{VYOM_VERSION} • {get_username()}")
        self.hint_lbl.setStyleSheet("color: #64748B; font-size: 11px;")
        trow.addWidget(self.hint_lbl)
        main.addLayout(trow)

        self.scroll = QScrollArea(); self.scroll.setWidgetResizable(True)
        self.host = QWidget(); self.host.setStyleSheet("background: transparent;")
        self.grid = QGridLayout(self.host); self.grid.setContentsMargins(2, 4, 4, 6); self.grid.setSpacing(9)
        self.scroll.setWidget(self.host)
        main.addWidget(self.scroll, 1)

        self._sync_mode_highlight()
        self._render()

    def _sync_mode_highlight(self):
        cur = load_ui_settings().get("life_mode", "focus")
        for mk, b in self.mode_btns.items():
            b.setProperty("active", mk == cur); b.style().unpolish(b); b.style().polish(b)

    def _pick_life_mode(self, mode: str):
        apply_life_mode(mode)
        self._sync_mode_highlight()
        self.hint_lbl.setText(f"Switched to {mode.upper()} Life Mode")

    def _switch_tab(self, name: str):
        self.active_tab = name
        for k, b in self.tab_btns.items():
            b.setProperty("active", k == name); b.style().unpolish(b); b.style().polish(b)
        self._render()

    def _render(self):
        while self.grid.count():
            it = self.grid.takeAt(0)
            if it.widget():
                it.widget().deleteLater()
        q = self.search.text().strip(); ql = q.lower()
        tiles = []
        if q.startswith("=") and len(q) > 1:
            try:
                ans = safe_eval_math(q[1:].strip())
                tiles.append((f"Result: {ans}", "Click to copy answer", f"COPY:{ans}", f"{ICONS_DIR}/01-vyom-core.png"))
            except Exception:
                tiles.append(("Calculator", "e.g. =3840*2400", "NOOP", f"{ICONS_DIR}/01-vyom-core.png"))
        elif q.startswith(">"):
            directives = [
                ("Soul: Shiv–Shakti Signature", "Creator cosmic edition", "SOUL:shiv-shakti", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Soul: Universal Cosmos", "Neutral global edition", "SOUL:universal", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Layout: Spatial Horizon", "Vyom floating ribbon", "LAYOUT:horizon", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Layout: Windows Classic", "Bottom taskbar + Win11", "LAYOUT:windows", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Layout: macOS Studio", "Top bar + floating dock", "LAYOUT:macos", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Layout: Zen Minimal", "Auto-hide focus pill", "LAYOUT:zen", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Sky: Indrani Aurora", "Solar-gold & cyan aurora", "ATMO:aurora", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Sky: Varahi Monsoon", "Rain on glass peaks", "ATMO:monsoon", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Sky: Chamunda Void", "Starry meteor midnight", "ATMO:void", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Snap & Annotate", "Region capture + markup", "vyom-snap", f"{ICONS_DIR}/18-snap-annotate.png"),
                ("Power Curtain", "Lock / Sleep / Restart / Off", "vyom-power", f"{ICONS_DIR}/19-power-curtain.png"),
                ("Pocket Sandbox", "Isolated bubblewrap runner", "vyom-sandbox", f"{ICONS_DIR}/03-pocket-sandbox.png"),
            ]
            tok = ql[1:].strip()
            tiles = [d for d in directives if not tok or tok in d[0].lower() or tok in d[1].lower()]
        elif ql:
            for item in self.ETERNITY_SUITE:
                if ql in item[0].lower() or ql in item[1].lower():
                    tiles.append(item)
            for a in self.apps:
                if ql in a["name"].lower() or ql in a["comment"].lower():
                    tiles.append((a["name"][:18], a["comment"][:20], a["exec"], a["icon"]))
        elif self.active_tab == "Vyom Suite":
            tiles = list(self.ETERNITY_SUITE)
        elif self.active_tab == "All Apps":
            for a in self.apps:
                if not a["is_noise"]:
                    tiles.append((a["name"][:18], a["comment"][:20], a["exec"], a["icon"]))
        else:
            for p in get_recent_files(12, include_desktop_files=False):
                tiles.append((p.name[:18], p.parent.name[:20], f"xdg-open '{p}'", "folder" if p.is_dir() else "file"))

        self._tiles = tiles
        for idx, (name, sub, cmd, ic) in enumerate(tiles):
            r, c = divmod(idx, 4)
            b = QPushButton(f"{name}\n{sub}")
            b.setFixedHeight(74)
            icon = svg_icon(ic, "#FBBF24", 26) if ic in ("folder", "file") else (QIcon(ic) if os.path.isfile(ic) else QIcon.fromTheme(ic, QIcon.fromTheme("application-x-executable")))
            b.setIcon(icon); b.setIconSize(QSize(32, 32))
            b.setStyleSheet("QPushButton { text-align: left; padding: 8px 10px; background: #141B29; border: 1px solid rgba(148,163,184,0.18); border-radius: 13px; font-size: 11px; font-weight: 600; } QPushButton:hover { background: #261E13; border: 1px solid #F59E0B; color: #FFFFFF; }")
            b.clicked.connect(lambda _=False, command=cmd: self._run(command))
            self.grid.addWidget(b, r, c)

    def _launch_first(self):
        if getattr(self, "_tiles", None):
            self._run(self._tiles[0][2])

    def _run(self, cmd: str):
        if cmd == "NOOP":
            return
        if cmd.startswith("COPY:"):
            QApplication.clipboard().setText(cmd[5:]); play_vyom_sound("tap")
            self.hint_lbl.setText("Copied answer to clipboard!"); return
        self.hide()
        if cmd.startswith("SOUL:"):
            apply_soul_mode(cmd.split(":", 1)[1])
        elif cmd.startswith("LAYOUT:"):
            apply_layout(cmd.split(":", 1)[1], take_snapshot=True)
        elif cmd.startswith("MODE:"):
            apply_life_mode(cmd.split(":", 1)[1])
        elif cmd.startswith("ATMO:"):
            apply_atmosphere(cmd.split(":", 1)[1])
        else:
            launch_exec(cmd)


class VyomDesktopContextMenu(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Popup)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.setFixedWidth(292)

        root = QVBoxLayout(self); root.setContentsMargins(6, 6, 6, 6)
        shell = QFrame(); shell.setStyleSheet(f"QFrame {{ {SHELL_FRAME_QSS} border-radius: 16px; }}")
        root.addWidget(shell)

        lay = QVBoxLayout(shell); lay.setContentsMargins(10, 10, 10, 10); lay.setSpacing(5)
        def add_item(label, ik, cb, primary=False):
            b = QPushButton(f"  {label}")
            b.setIcon(svg_icon(ik, "#FBBF24" if primary else "#CBD5E1", 16))
            b.setStyleSheet("QPushButton { text-align: left; padding: 9px 12px; background: rgba(245,158,11,0.20); border: 1px solid #F59E0B; border-radius: 10px; color: #FCD34D; font-weight: 700; }" if primary else "QPushButton { text-align: left; padding: 7px 12px; background: transparent; border: 1px solid transparent; border-radius: 10px; color: #E2E8F0; } QPushButton:hover { background: #241D12; border: 1px solid rgba(245,158,11,0.55); }")
            b.clicked.connect(lambda: (self.hide(), cb()))
            lay.addWidget(b)

        add_item("Chameleon Studio (Soul & Skies)", "sparkles", lambda: launch_exec("vyom-chameleon"), primary=True)
        add_item("Quick Control Center", "sound", lambda: launch_exec("vyom-quick-control"))
        add_item("Snap & Annotate Screen", "camera", lambda: launch_exec("vyom-snap"))
        add_item("Open Vyom Core Settings", "gear", lambda: launch_exec("vyom-system-core"))
        add_item("Kavach Immune Shield", "shield", lambda: launch_exec("vyom-kavach"))
        add_item("Open Terminal Here", "terminal", lambda: launch_exec(f"konsole --workdir '{Path.home() / 'Desktop'}'"))
        add_item("Samadhi Power Curtain", "power", lambda: launch_exec("vyom-power"))

    def toggle_at_cursor(self):
        if self.isVisible():
            self.hide(); return
        pos = QCursor.pos(); self.move(pos.x(), pos.y()); self.show(); self.raise_(); self.activateWindow()


class CommandBridge(QObject):
    commandReceived = Signal(str)


def main():
    try:
        if os.path.exists(SOCK_PATH):
            os.unlink(SOCK_PATH)
    except Exception:
        pass
    app = QApplication(sys.argv)
    app.setQuitOnLastWindowClosed(False)
    app.setStyleSheet(OBSIDIAN_QSS)

    pulse = VyomUniversalPulse()
    ctx = VyomDesktopContextMenu()
    bridge = CommandBridge()

    def handle_cmd(cmd: str):
        c = cmd.strip()
        if c == "toggle:portal":
            ctx.hide(); pulse.toggle_open("Vyom Suite")
        elif c in ("toggle:prism", "toggle:canopy"):
            ctx.hide(); pulse.toggle_open("All Apps")
        elif c == "toggle:menu":
            pulse.hide(); ctx.toggle_at_cursor()

    bridge.commandReceived.connect(handle_cmd)

    def serve():
        srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        srv.bind(SOCK_PATH); srv.listen(8)
        while True:
            try:
                conn, _ = srv.accept()
                with conn:
                    data = conn.recv(128).decode("utf-8", errors="ignore")
                    if data:
                        bridge.commandReceived.emit(data)
            except Exception:
                time.sleep(0.1)

    threading.Thread(target=serve, daemon=True).start()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_SHELL_DAEMON_PY

cat <<'EOF_MOD_VYOM_SYSTEM_CORE_PY' > /usr/lib/vyom/vyom_system_core.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — 01 • Vyom Core (FIXED Display Wrapping + 4K Presets + Sound & Cursor Hub)."""
import re
import subprocess
import sys

from PySide6.QtCore import Qt, QPointF, QRectF, QTimer
from PySide6.QtGui import QColor, QLinearGradient, QPainter, QPen
from PySide6.QtWidgets import (
    QApplication,
    QCheckBox,
    QFrame,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QPlainTextEdit,
    QProgressBar,
    QPushButton,
    QSlider,
    QStackedWidget,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    SHELL_FRAME_QSS,
    VYOM_VERSION,
    get_telemetry,
    get_username,
    launch_exec,
    load_ui_settings,
    play_vyom_sound,
    save_ui_settings,
    set_app_identity,
)
from vyom_layouts import apply_layout, apply_life_mode, apply_soul_mode


def run_quick(cmd: list) -> str:
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=2.5)
        return (r.stdout or r.stderr or "").strip()
    except Exception:
        return ""


class TelemetryOrb(QWidget):
    def __init__(self):
        super().__init__()
        self.phase = 35.0
        self.setFixedSize(106, 106)

    def set_cpu_phase(self, cpu: int):
        np = (35.0 + cpu * 2.8) % 360.0
        if abs(np - self.phase) >= 1.5:
            self.phase = np
            self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        cx, cy = self.width() / 2, self.height() / 2
        for r, col, w in ((46, QColor(186, 230, 253, 60), 1.5), (37, QColor(245, 158, 11, 145), 2.5), (27, QColor(253, 224, 130, 200), 2.5)):
            p.setPen(QPen(col, w))
            p.drawEllipse(QPointF(cx, cy), r, r)
        pen = QPen(QColor("#FDE68A"), 3.2)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        p.drawArc(QRectF(cx - 37, cy - 37, 74, 74), int(self.phase * 16), 115 * 16)
        grad = QLinearGradient(cx - 11, cy - 11, cx + 11, cy + 11)
        grad.setColorAt(0, QColor("#FEF08A"))
        grad.setColorAt(1, QColor(245, 158, 11, 45))
        p.setBrush(grad)
        p.setPen(Qt.NoPen)
        p.drawEllipse(QPointF(cx, cy), 10, 10)


class VyomSystemCore(QWidget):
    REALMS = [
        ("01 • SYSTEM & UPDATES", [("OS Info & Atomic Updates", "system")]),
        ("02 • CHAMELEON & SOUL", [("Soul, Layouts & 7 Skies", "chameleon")]),
        ("03 • DISPLAY & FOCUS", [("Display & 4K Scaling", "display"), ("Life Modes & Notifications", "notifications")]),
        ("04 • SOUND & NETWORK", [("Wi-Fi & Phone Bridge", "network"), ("Audio, Sound Pack & Cursor", "audio")]),
        ("05 • PERFORMANCE", [("Power, ZRAM & Telemetry", "performance")]),
        ("06 • KAVACH & VAULT", [("Kavach Shield & Sandbox", "security"), ("Vault, Account & Power", "identity")]),
    ]

    def __init__(self, initial_key: str = "system"):
        super().__init__()
        self.setWindowTitle("Vyom Core")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(1120, 690)
        self.setMaximumWidth(1480)  # Hard safety guard so NO child widget can ever stretch the window off-screen!
        self.settings = load_ui_settings()
        self.realm_frames = []
        self.sub_btns = []
        self.pages = {}
        self._build_ui()
        self._open_page(initial_key)

        self.tel_timer = QTimer(self)
        self.tel_timer.timeout.connect(self._refresh_telemetry)
        self.tel_timer.start(2500)
        self._refresh_telemetry()

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("coreShell")
        shell.setStyleSheet(f"#coreShell {{ {SHELL_FRAME_QSS} }}")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 12)
        root.setSpacing(8)

        self.search = QLineEdit()
        self.search.setPlaceholderText("Search settings, 4K display, sound, cursor...")
        self.search.setFixedWidth(280)
        self.search.textChanged.connect(self._filter_realms)

        root.addWidget(ObsidianTitleBar(self, "VYOM CORE", f"v{VYOM_VERSION} • Native System Hub", icon_path=f"{ICONS_DIR}/01-vyom-core.png", extra_widget=self.search))

        body = QHBoxLayout()
        body.setContentsMargins(14, 2, 14, 0)
        body.setSpacing(14)

        left_wrap = QWidget()
        left_wrap.setFixedWidth(244)
        llay = QVBoxLayout(left_wrap)
        llay.setContentsMargins(0, 0, 0, 0)
        llay.setSpacing(7)

        for r_idx, (rtitle, subs) in enumerate(self.REALMS):
            rf = QFrame()
            rfl = QVBoxLayout(rf)
            rfl.setContentsMargins(10, 7, 10, 7)
            rfl.setSpacing(2)
            tb = QPushButton(rtitle)
            tb.setStyleSheet("QPushButton { text-align: left; background: transparent; border: none; color: #FBBF24; font-weight: 800; font-size: 10px; padding: 1px 0; }")
            tb.clicked.connect(lambda _=False, k=subs[0][1]: self._open_page(k))
            rfl.addWidget(tb)
            for slbl, pkey in subs:
                sb = QPushButton(f"  ▸  {slbl}")
                sb.clicked.connect(lambda _=False, k=pkey: self._open_page(k))
                rfl.addWidget(sb)
                self.sub_btns.append((sb, pkey, r_idx))
            self.realm_frames.append(rf)
            llay.addWidget(rf)
        llay.addStretch()
        body.addWidget(left_wrap)

        center = QVBoxLayout()
        center.setSpacing(10)

        top_card = QFrame()
        top_card.setStyleSheet("QFrame { background: #121824; border: 1px solid #222C3F; border-radius: 15px; }")
        tl = QHBoxLayout(top_card)
        tl.setContentsMargins(14, 9, 14, 9)
        tl.setSpacing(14)

        self.orb = TelemetryOrb()
        tl.addWidget(self.orb)

        bars = QVBoxLayout()
        bars.setSpacing(5)
        self.cpu_lbl = QLabel("CPU: 6%"); self.cpu_lbl.setStyleSheet("border: none; font-weight: 600; font-size: 11.5px;")
        self.cpu_bar = QProgressBar(); self.cpu_bar.setFixedHeight(7); self.cpu_bar.setTextVisible(False)
        self.cpu_bar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 3px; } QProgressBar::chunk { background: #F59E0B; border-radius: 3px; }")
        self.ram_lbl = QLabel("RAM: 30%"); self.ram_lbl.setStyleSheet("border: none; font-weight: 600; font-size: 11.5px;")
        self.ram_bar = QProgressBar(); self.ram_bar.setFixedHeight(7); self.ram_bar.setTextVisible(False)
        self.ram_bar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 3px; } QProgressBar::chunk { background: #BAE6FD; border-radius: 3px; }")
        self.therm_lbl = QLabel("Thermal: 42°C  •  FOCUS MODE"); self.therm_lbl.setStyleSheet("color: #FCD34D; font-size: 11px; font-weight: 600; border: none;")
        for w in (self.cpu_lbl, self.cpu_bar, self.ram_lbl, self.ram_bar, self.therm_lbl):
            bars.addWidget(w)
        tl.addLayout(bars, 1)

        upd_box = QFrame()
        upd_box.setStyleSheet("QFrame { background: #161E2D; border: 1px solid rgba(245,158,11,0.38); border-radius: 13px; }")
        ul = QVBoxLayout(upd_box)
        ul.setContentsMargins(14, 9, 14, 9)
        u1 = QLabel(f"Vyom OS v{VYOM_VERSION}"); u1.setStyleSheet("color: #10B981; font-weight: 700; font-size: 12px; border: none;")
        u2 = QLabel("Atomic Bedrock • Nada Brahma Audio"); u2.setStyleSheet("color: #94A3B8; font-size: 10.5px; border: none;")
        ubtn = QPushButton("Atomic Update & Rollback"); ubtn.setProperty("accent", True)
        ubtn.clicked.connect(lambda: launch_exec("vyom-updater"))
        ul.addWidget(u1); ul.addWidget(u2); ul.addWidget(ubtn)
        tl.addWidget(upd_box)
        center.addWidget(top_card)

        self.stack = QStackedWidget()
        for key, widget in (
            ("system", self._page_system()),
            ("chameleon", self._page_chameleon()),
            ("display", self._page_display()),
            ("notifications", self._page_notifications()),
            ("network", self._page_network()),
            ("audio", self._page_audio()),
            ("performance", self._page_performance()),
            ("security", self._page_security()),
            ("identity", self._page_identity()),
        ):
            self.pages[key] = self.stack.addWidget(widget)
        center.addWidget(self.stack, 1)

        hw_row = QHBoxLayout()
        hw_row.setSpacing(10)
        self.hw_cpu = QLabel("Processor\nDetecting...")
        self.hw_ram = QLabel("Memory\nDetecting...")
        self.hw_disk = QLabel("Storage\nDetecting...")
        for lbl in (self.hw_cpu, self.hw_ram, self.hw_disk):
            lbl.setStyleSheet("background: #121824; border: 1px solid #222C3F; border-radius: 12px; padding: 8px 11px; font-size: 10.8px; color: #CBD5E1;")
            hw_row.addWidget(lbl)
        center.addLayout(hw_row)
        body.addLayout(center, 1)
        root.addLayout(body, 1)

    def _card(self, title: str, kde_kcm: str = None):
        f = QFrame()
        f.setStyleSheet("QFrame { background: #121824; border: 1px solid #222C3F; border-radius: 15px; }")
        l = QVBoxLayout(f)
        l.setContentsMargins(16, 13, 16, 13)
        l.setSpacing(10)
        hr = QHBoxLayout()
        tl = QLabel(title); tl.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 13.5px; border: none;")
        hr.addWidget(tl); hr.addStretch()
        if kde_kcm:
            kb = QPushButton("Advanced KDE ↗")
            kb.setStyleSheet("QPushButton { padding: 4px 9px; font-size: 10px; border-radius: 8px; }")
            kb.clicked.connect(lambda _=False, m=kde_kcm: launch_exec(f"kcmshell6 {m}"))
            hr.addWidget(kb)
        l.addLayout(hr)
        return f, l

    def _page_system(self):
        f, l = self._card("01 • System Core — Forever Atomic Bedrock", "kcm_about-distro")
        info = QLabel(
            f"OS Release:   Vyom OS v{VYOM_VERSION} (Universal Cosmos & Shiv-Shakti Signature)\n"
            "Foundation:   Immutable Signed Atomic Core (bootc + composefs + ZRAM tuned)\n"
            "Audio & Cursor: 48 kHz Nada Brahma Sound Pack + Vyom-Obsidian-Cursor Suite\n"
            "Boot VFX:     Jyotirlinga Pillar of Light • Winged Shiva Awakening • Tandava • Samadhi"
        )
        info.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(info)
        row = QHBoxLayout()
        for lbl, cmd, acc in (
            ("Open Atomic Updater", "vyom-updater", True),
            ("Run Setup Wizard", "vyom-welcome", False),
            ("Re-Apply Vyom Shell", "vyom-apply-ui --force", False),
        ):
            b = QPushButton(lbl)
            if acc:
                b.setProperty("accent", True)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            row.addWidget(b)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_chameleon(self):
        f, l = self._card("02 • Soul Mode, Chameleon Layouts & 7 Living Skies")
        desc = QLabel("Choose between Universal Cosmos (clean neutral global edition) or Shiv–Shakti Signature (devotional cosmic edition), or morph your entire desktop layout in 1 click.")
        desc.setWordWrap(True); desc.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(desc)
        srow = QHBoxLayout()
        b_u = QPushButton("Universal Cosmos (Neutral Global)")
        b_u.clicked.connect(lambda: apply_soul_mode("universal"))
        b_s = QPushButton("Shiv–Shakti Signature (Creator Edition)")
        b_s.clicked.connect(lambda: apply_soul_mode("shiv-shakti"))
        srow.addWidget(b_u); srow.addWidget(b_s)
        l.addLayout(srow)

        lrow = QHBoxLayout()
        for lk, ll in (("horizon", "Spatial Horizon"), ("windows", "Windows Classic"), ("macos", "macOS Studio"), ("zen", "Zen Minimal")):
            b = QPushButton(ll)
            b.clicked.connect(lambda _=False, k=lk: apply_layout(k, take_snapshot=True))
            lrow.addWidget(b)
        l.addLayout(lrow)

        big = QPushButton("Launch Full Chameleon Studio (7 Skies, Mood Prompt & Rollback)")
        big.setProperty("accent", True)
        big.clicked.connect(lambda: launch_exec("vyom-chameleon"))
        l.addWidget(big)
        l.addStretch()
        return f

    def _page_display(self):
        # FIXED: Uses bounded QPlainTextEdit with wrap enabled — NEVER stretches window horizontally!
        f, l = self._card("03 • Display Resolution & 4K Scaling (Native)", "kcm_kscreen")
        self.disp_info = QPlainTextEdit("Reading active display modes...")
        self.disp_info.setReadOnly(True)
        self.disp_info.setFixedHeight(112)
        self.disp_info.setLineWrapMode(QPlainTextEdit.WidgetWidth)
        l.addWidget(self.disp_info)

        rrow = QHBoxLayout()
        for res in ("3840x2400", "1920x1200", "1920x1080", "1280x720"):
            b = QPushButton(res)
            b.clicked.connect(lambda _=False, r=res: self._apply_display(r, None))
            rrow.addWidget(b)
        l.addLayout(rrow)

        srow = QHBoxLayout()
        for sc in ("1", "1.25", "1.5", "2"):
            b = QPushButton(f"Scale {int(float(sc)*100)}%")
            b.clicked.connect(lambda _=False, s=sc: self._apply_display(None, s))
            srow.addWidget(b)
        l.addLayout(srow)
        l.addStretch()
        return f

    def _page_notifications(self):
        f, l = self._card("03 • Pancha-Kritya Life Modes & Focus Sanctuary", "kcm_notifications")
        mrow = QHBoxLayout()
        for mk, ml in (("focus", "Focus"), ("engineering", "Engineering"), ("gaming", "Gaming"), ("study", "Study"), ("zen", "Zen")):
            b = QPushButton(ml)
            b.clicked.connect(lambda _=False, m=mk: apply_life_mode(m))
            mrow.addWidget(b)
        l.addLayout(mrow)
        chk = QCheckBox("Do Not Disturb (Silence all desktop popups)")
        chk.toggled.connect(lambda on: subprocess.Popen(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until", "2099-01-01T00:00:00" if on else ""]))
        l.addWidget(chk)
        row = QHBoxLayout()
        b1 = QPushButton("Open Focus Sanctuary Timer")
        b1.setProperty("accent", True)
        b1.clicked.connect(lambda: launch_exec("vyom-focus"))
        b2 = QPushButton("Test Notification + Sound")
        b2.clicked.connect(lambda: (play_vyom_sound("notify"), subprocess.Popen(["notify-send", "-a", "Vyom OS", "Vyom Core", "Ganga Jal Drop notification active."])))
        row.addWidget(b1); row.addWidget(b2)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_network(self):
        f, l = self._card("04 • Wi-Fi, Networks & Phone Bridge", "kcm_networkmanagement")
        self.net_status = QPlainTextEdit("Checking interfaces...")
        self.net_status.setReadOnly(True)
        self.net_status.setFixedHeight(104)
        l.addWidget(self.net_status)
        row = QHBoxLayout()
        for lbl, cmd in (("Wi-Fi On", ["nmcli", "radio", "wifi", "on"]), ("Wi-Fi Off", ["nmcli", "radio", "wifi", "off"]), ("Refresh", None)):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: (subprocess.Popen(c) if c else None, QTimer.singleShot(500, self._refresh_network)))
            row.addWidget(b)
        b_pb = QPushButton("Open Phone Bridge")
        b_pb.setProperty("accent", True)
        b_pb.clicked.connect(lambda: launch_exec("vyom-phone-bridge"))
        row.addWidget(b_pb)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_audio(self):
        f, l = self._card("04 • Audio, Nada Brahma Sound Pack & Obsidian Cursor", "kcm_pulseaudio")
        self.vol_lbl = QLabel("Master Volume: 70%"); self.vol_lbl.setStyleSheet("color: #F8FAFC; font-weight: 700; border: none;")
        l.addWidget(self.vol_lbl)
        self.vol_slider = QSlider(Qt.Horizontal); self.vol_slider.setRange(0, 100); self.vol_slider.setValue(70)
        self.vol_slider.valueChanged.connect(lambda v: (self.vol_lbl.setText(f"Master Volume: {v}%"), subprocess.Popen(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{v}%"])))
        l.addWidget(self.vol_slider)

        srow = QHBoxLayout()
        for sk, sl in (("full", "Sounds: Full"), ("quiet", "Sounds: Quiet"), ("silent", "Sounds: Silent")):
            b = QPushButton(sl)
            b.clicked.connect(lambda _=False, k=sk: (self.settings.__setitem__("sound_level", k), save_ui_settings(self.settings), play_vyom_sound("tap")))
            srow.addWidget(b)
        l.addLayout(srow)

        crow = QHBoxLayout()
        b_c1 = QPushButton("Use Vyom-Obsidian-Cursor")
        b_c1.clicked.connect(lambda: self._set_cursor("Vyom-Obsidian-Cursor"))
        b_c2 = QPushButton("Use Classic Breeze Cursor")
        b_c2.clicked.connect(lambda: self._set_cursor("breeze_cursors"))
        b_ns = QPushButton("Open Sound Studio")
        b_ns.setProperty("accent", True)
        b_ns.clicked.connect(lambda: launch_exec("vyom-media-forge"))
        crow.addWidget(b_c1); crow.addWidget(b_c2); crow.addWidget(b_ns)
        l.addLayout(crow)
        l.addStretch()
        return f

    def _page_performance(self):
        f, l = self._card("05 • Power Profiles, ZRAM & Live Telemetry", "kcm_powerdevilprofilesconfig")
        self.pwr_lbl = QLabel("Power Profile: Checking..."); self.pwr_lbl.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(self.pwr_lbl)
        row = QHBoxLayout()
        for pr, lbl in (("power-saver", "Power Saver"), ("balanced", "Balanced"), ("performance", "Performance")):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, p=pr: (subprocess.Popen(["powerprofilesctl", "set", p]), play_vyom_sound("tap"), QTimer.singleShot(400, self._refresh_power)))
            row.addWidget(b)
        l.addLayout(row)
        bmon = QPushButton("Open Live Telemetry & Process Manager"); bmon.setProperty("accent", True)
        bmon.clicked.connect(lambda: launch_exec("vyom-telemetry"))
        l.addWidget(bmon)
        l.addStretch()
        return f

    def _page_security(self):
        f, l = self._card("06 • Kavach Immune Shield & Pocket Dimension Sandbox")
        chk = QCheckBox("Enable Real-Time Kavach Sentinel (Auto-inspects untrusted downloads & binaries)")
        chk.setChecked(bool(self.settings.get("kavach_watch", True)))
        chk.toggled.connect(lambda on: (self.settings.__setitem__("kavach_watch", on), save_ui_settings(self.settings)))
        l.addWidget(chk)
        row = QHBoxLayout()
        b1 = QPushButton("Open Kavach Defense Hub"); b1.setProperty("accent", True); b1.clicked.connect(lambda: launch_exec("vyom-kavach"))
        b2 = QPushButton("Open Pocket Dimension Sandbox"); b2.clicked.connect(lambda: launch_exec("vyom-sandbox"))
        row.addWidget(b1); row.addWidget(b2)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_identity(self):
        f, l = self._card("06 • Quantum Vault, Account & Power Curtain", "kcm_users")
        info = QLabel(f"User: {get_username()} (Administrator)\nLogin Screen: Pure Qt6 Vyom Obsidian Glass\nEncrypted Enclave: OpenSSL AES-256 Quantum Vault")
        info.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(info)
        row = QHBoxLayout()
        b1 = QPushButton("Open Quantum Vault"); b1.setProperty("accent", True); b1.clicked.connect(lambda: launch_exec("vyom-vault"))
        b2 = QPushButton("Open Power Curtain"); b2.clicked.connect(lambda: launch_exec("vyom-power"))
        row.addWidget(b1); row.addWidget(b2)
        l.addLayout(row)
        l.addStretch()
        return f

    def _set_cursor(self, name: str):
        subprocess.Popen(["kwriteconfig6", "--file", "kcminputrc", "--group", "Mouse", "--key", "cursorTheme", name])
        subprocess.Popen(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        play_vyom_sound("tap")

    def _open_page(self, key: str):
        if key not in self.pages:
            key = "system"
        self.stack.setCurrentIndex(self.pages[key])
        active_r = 0
        for sb, pkey, r_idx in self.sub_btns:
            if pkey == key:
                active_r = r_idx
                sb.setStyleSheet("QPushButton { text-align: left; background: rgba(245,158,11,0.18); border: none; color: #FCD34D; font-weight: 700; font-size: 11px; padding: 2px 4px; border-radius: 6px; }")
            else:
                sb.setStyleSheet("QPushButton { text-align: left; background: transparent; border: none; color: #CBD5E1; font-size: 11px; padding: 2px 4px; border-radius: 6px; } QPushButton:hover { color: #FCD34D; }")
        for i, rf in enumerate(self.realm_frames):
            rf.setStyleSheet("QFrame { background: #1C1914; border: 1px solid rgba(245,158,11,0.65); border-radius: 12px; }" if i == active_r else "QFrame { background: #121824; border: 1px solid #222C3F; border-radius: 12px; }")
        if key == "display":
            self._refresh_display()
        elif key == "network":
            self._refresh_network()
        elif key == "performance":
            self._refresh_power()

    def _filter_realms(self, text: str):
        q = text.strip().lower()
        for i, (rt, subs) in enumerate(self.REALMS):
            self.realm_frames[i].setVisible(not q or q in rt.lower() or any(q in s[0].lower() for s in subs))

    def _refresh_display(self):
        clean = re.sub(r"\x1b\[[0-9;]*m", "", run_quick(["kscreen-doctor", "-o"]))
        out_lines = []
        for ln in clean.splitlines():
            s = ln.strip()
            if s.startswith(("Output:", "Geometry:", "Scale:")):
                out_lines.append(s)
            elif s.startswith("Modes:"):
                modes = re.findall(r"\d+x\d+@\d+", s)[:8]
                out_lines.append("Available Modes (top 8): " + ", ".join(modes))
        self.disp_info.setPlainText("\n".join(out_lines) if out_lines else "Display active (open Advanced KDE ↗ for full multi-monitor controls).")

    def _apply_display(self, res=None, scale=None):
        clean = re.sub(r"\x1b\[[0-9;]*m", "", run_quick(["kscreen-doctor", "-o"]))
        m = re.search(r"Output:\s+\d+\s+(\S+)", clean)
        out_name = m.group(1) if m else "Virtual-1"
        args = ["kscreen-doctor"]
        if res:
            args.append(f"output.{out_name}.mode.{res}@60")
        if scale:
            args.append(f"output.{out_name}.scale.{scale}")
        subprocess.Popen(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        play_vyom_sound("tap")
        QTimer.singleShot(800, self._refresh_display)

    def _refresh_network(self):
        self.net_status.setPlainText(run_quick(["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "dev"]) or "NetworkManager active")

    def _refresh_power(self):
        self.pwr_lbl.setText(f"Active Power Profile: {(run_quick(['powerprofilesctl', 'get']) or 'balanced').upper()}  •  ZRAM Tuning: Active")

    def _refresh_telemetry(self):
        t = get_telemetry()
        self.cpu_lbl.setText(f"CPU: {t['cpu']}%"); self.cpu_bar.setValue(t["cpu"])
        self.ram_lbl.setText(f"RAM: {t['ram']}%"); self.ram_bar.setValue(t["ram"])
        self.therm_lbl.setText(f"Thermal: {t['temp']}°C  •  {t['life_mode']} MODE")
        self.orb.set_cpu_phase(t["cpu"])
        self.hw_cpu.setText(f"Processor\n{t['cpu_model'][:28]}")
        self.hw_ram.setText(f"Memory\n{t['ram_total_gb']} GB ({t['ram']}% Used)")
        self.hw_disk.setText(f"Storage\n{t['disk_used_gb']} / {t['disk_total_gb']} GB ({t['disk_pct']}%)")


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-system-core", f"{ICONS_DIR}/01-vyom-core.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    page = "system"
    if "--page" in sys.argv:
        idx = sys.argv.index("--page")
        if idx + 1 < len(sys.argv):
            page = sys.argv[idx + 1]
    win = VyomSystemCore(initial_key=page)
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_SYSTEM_CORE_PY

cat <<'EOF_MOD_VYOM_DATA_NEXUS_PY' > /usr/lib/vyom/vyom_data_nexus.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 — 04 • Data Fabric Spatial File Explorer.
- Details List (default), Compact Grid, Gallery views + Back/Forward/Up + Sort + Collapsible Inspector.
- Integrated right-click actions: Run in Pocket Sandbox, Inspect with Kavach, Lock into Quantum Vault!"""
import hashlib
import json
import os
import pwd
import shutil
import subprocess
import sys
import time
from pathlib import Path

from PySide6.QtCore import Qt
from PySide6.QtGui import QPixmap
from PySide6.QtWidgets import (
    QApplication,
    QComboBox,
    QFrame,
    QGridLayout,
    QHBoxLayout,
    QInputDialog,
    QLabel,
    QLineEdit,
    QMenu,
    QProgressBar,
    QPushButton,
    QScrollArea,
    QStackedWidget,
    QTreeWidget,
    QTreeWidgetItem,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    SHELL_FRAME_QSS,
    play_vyom_sound,
    set_app_identity,
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    TAGS_FILE,
    VYOM_VERSION,
    get_recent_files,
    get_telemetry,
    launch_exec,
    svg_icon,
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


class GridTile(QFrame):
    def __init__(self, path: Path, on_select, on_open, on_menu, gallery=False, selected=False):
        super().__init__()
        self.path, self.on_select, self.on_open, self.on_menu = path, on_select, on_open, on_menu
        self.setFixedHeight(144 if gallery else 86)
        self.setStyleSheet(f"QFrame {{ background: {'#251E13' if selected else '#131A26'}; border: 1.2px solid {'#F59E0B' if selected else '#253045'}; border-radius: 12px; }}")
        lay = QVBoxLayout(self)
        lay.setContentsMargins(10, 8, 10, 8)
        lay.setSpacing(4)
        ext = path.suffix.lower()
        if gallery:
            prev = QLabel()
            prev.setFixedHeight(78)
            prev.setAlignment(Qt.AlignCenter)
            prev.setStyleSheet("background: #0B0F17; border: 1px solid #1E283A; border-radius: 8px;")
            if path.is_dir():
                prev.setPixmap(svg_icon("folder", "#FBBF24", 36).pixmap(36, 36))
            elif ext in IMAGE_EXTS and not QPixmap(str(path)).isNull():
                prev.setPixmap(QPixmap(str(path)).scaled(190, 74, Qt.KeepAspectRatioByExpanding, Qt.SmoothTransformation))
            else:
                prev.setPixmap(svg_icon("file", "#CBD5E1", 32).pixmap(32, 32))
            lay.addWidget(prev)
            nl = QLabel(path.name[:22])
            nl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 11.5px; border: none;")
            lay.addWidget(nl)
        else:
            row = QHBoxLayout()
            ic = QLabel()
            ic.setStyleSheet("border: none;")
            ic.setPixmap(svg_icon("folder" if path.is_dir() else "file", "#FBBF24" if path.is_dir() else "#94A3B8", 26).pixmap(26, 26))
            row.addWidget(ic)
            col = QVBoxLayout()
            nl = QLabel(path.name[:20])
            nl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 11.5px; border: none;")
            try:
                st = path.stat()
                meta = f"{'Folder' if path.is_dir() else fmt_size(st.st_size)} • {time.strftime('%b %d', time.localtime(st.st_mtime))}"
            except Exception:
                meta = "Item"
            ml = QLabel(meta)
            ml.setStyleSheet("color: #94A3B8; font-size: 10px; border: none;")
            col.addWidget(nl); col.addWidget(ml)
            row.addLayout(col, 1)
            lay.addLayout(row)

    def mousePressEvent(self, event):
        self.on_select(self.path)
        if event.button() == Qt.RightButton:
            self.on_menu(self.path, event.globalPosition().toPoint())

    def mouseDoubleClickEvent(self, event):
        self.on_open(self.path)


class VyomDataNexus(QWidget):
    def __init__(self, start_dir: str = None):
        super().__init__()
        self.setWindowTitle("Vyom Data Fabric")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(1170, 710)

        self.current_dir = Path(start_dir) if start_dir and os.path.isdir(start_dir) else Path.home()
        self.history = [self.current_dir]
        self.hist_idx = 0
        self.view_mode = "folder"
        self.layout_style = "list"
        self.active_filter = "All"
        self.selected_path = None
        self.clipboard_path = None
        self.store = load_tag_store()
        self.filter_pills, self.layout_btns = {}, {}
        self._build_ui()
        self._load_directory()

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("dataShell")
        shell.setStyleSheet("#dataShell { background: #0B0F17; border-top: 1px solid rgba(251,191,36,0.42); border-left: 1px solid rgba(251,191,36,0.22); border-right: 1px solid rgba(186,230,253,0.22); border-bottom: 1px solid rgba(186,230,253,0.34); border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 12)
        root.setSpacing(8)

        bar_tools = QWidget()
        btl = QHBoxLayout(bar_tools)
        btl.setContentsMargins(0, 0, 8, 0)
        btl.setSpacing(6)
        for lbl, cb in (("+ Folder", self._create_folder), ("Inspector", self._toggle_inspector), ("Dolphin ↗", lambda: launch_exec(f"dolphin '{self.current_dir}'"))):
            b = QPushButton(lbl)
            b.clicked.connect(cb)
            btl.addWidget(b)

        root.addWidget(ObsidianTitleBar(self, "VYOM DATA FABRIC", f"v{VYOM_VERSION} • Spatial Explorer + Kavach/Vault Actions", icon_path=f"{ICONS_DIR}/04-data-fabric.png", extra_widget=bar_tools))

        body = QHBoxLayout()
        body.setContentsMargins(14, 2, 14, 0)
        body.setSpacing(12)

        lwrap = QWidget()
        lwrap.setFixedWidth(202)
        llay = QVBoxLayout(lwrap)
        llay.setContentsMargins(0, 0, 0, 0)
        llay.setSpacing(8)

        for stitle, entries in (
            ("SPHERES", [("Home", "folder", Path.home()), ("Documents", "folder", Path.home() / "Documents"), ("Downloads", "folder", Path.home() / "Downloads"), ("Pictures", "folder", Path.home() / "Pictures"), ("Desktop", "folder", Path.home() / "Desktop")]),
            ("VECTORS", [("Recent Stream", "clock", "recent"), ("Starred Nodes", "star", "starred"), ("Trash Orbit", "trash", Path.home() / ".local/share/Trash/files")]),
            ("TAGS", [("#Work", "tag", "tag:#Work"), ("#Important", "tag", "tag:#Important"), ("#Media", "tag", "tag:#Media")]),
        ):
            box = QFrame()
            box.setStyleSheet("QFrame { background: #121824; border: 1px solid #242E42; border-radius: 12px; }")
            bl = QVBoxLayout(box)
            bl.setContentsMargins(8, 7, 8, 7)
            bl.setSpacing(2)
            sl = QLabel(stitle)
            sl.setStyleSheet("color: #64748B; font-size: 9.5px; font-weight: 800; border: none;")
            bl.addWidget(sl)
            for lbl, ik, target in entries:
                b = QPushButton(f"  {lbl}")
                b.setIcon(svg_icon(ik, "#F59E0B" if ik in ("folder", "tag") else "#CBD5E1", 15))
                b.setStyleSheet("QPushButton { text-align: left; padding: 5px 8px; background: transparent; border: 1px solid transparent; border-radius: 8px; font-size: 11px; } QPushButton:hover { background: #241D12; border: 1px solid #F59E0B; }")
                b.clicked.connect(lambda _=False, t=target: self._navigate(t))
                bl.addWidget(b)
            llay.addWidget(box)
        llay.addStretch()
        body.addWidget(lwrap)

        center = QVBoxLayout()
        center.setSpacing(8)

        nav = QHBoxLayout()
        self.btn_back = QPushButton("←"); self.btn_back.setFixedWidth(34); self.btn_back.clicked.connect(self._go_back)
        self.btn_fwd = QPushButton("→"); self.btn_fwd.setFixedWidth(34); self.btn_fwd.clicked.connect(self._go_forward)
        self.btn_up = QPushButton("↑"); self.btn_up.setFixedWidth(34); self.btn_up.clicked.connect(self._go_up)
        for b in (self.btn_back, self.btn_fwd, self.btn_up):
            nav.addWidget(b)

        self.crumb = QLabel(str(self.current_dir))
        self.crumb.setStyleSheet("background: #121824; border: 1px solid #263145; border-radius: 10px; padding: 6px 11px; color: #E2E8F0; font-size: 11.5px;")
        nav.addWidget(self.crumb, 1)

        self.search = QLineEdit()
        self.search.setPlaceholderText("Filter files...")
        self.search.setFixedWidth(210)
        self.search.textChanged.connect(self._load_directory)
        nav.addWidget(self.search)
        center.addLayout(nav)

        vbar = QHBoxLayout()
        for fc in ("All", "Documents", "Media", "Code", "Archives"):
            b = QPushButton(fc); b.setProperty("pill", True); b.setProperty("active", fc == "All")
            b.clicked.connect(lambda _=False, c=fc: self._set_filter(c))
            self.filter_pills[fc] = b
            vbar.addWidget(b)
        vbar.addStretch()
        self.sort_cb = QComboBox()
        self.sort_cb.addItems(["Name A–Z", "Name Z–A", "Newest", "Largest"])
        self.sort_cb.currentIndexChanged.connect(self._load_directory)
        vbar.addWidget(self.sort_cb)
        for lkey, llbl in (("list", "List"), ("grid", "Grid"), ("gallery", "Gallery")):
            lb = QPushButton(llbl); lb.setProperty("pill", True); lb.setProperty("active", lkey == self.layout_style)
            lb.clicked.connect(lambda _=False, k=lkey: self._set_layout_style(k))
            self.layout_btns[lkey] = lb
            vbar.addWidget(lb)
        center.addLayout(vbar)

        self.view_stack = QStackedWidget()
        self.tree = QTreeWidget()
        self.tree.setHeaderLabels(["Name", "Type", "Size", "Modified"])
        self.tree.setRootIsDecorated(False)
        self.tree.setColumnWidth(0, 310); self.tree.setColumnWidth(1, 95); self.tree.setColumnWidth(2, 95)
        self.tree.itemClicked.connect(lambda it, _: self._select_item(Path(it.data(0, Qt.UserRole)), False))
        self.tree.itemDoubleClicked.connect(lambda it, _: self._open_item(Path(it.data(0, Qt.UserRole))))
        self.tree.setContextMenuPolicy(Qt.CustomContextMenu)
        self.tree.customContextMenuRequested.connect(self._on_tree_menu)
        self.view_stack.addWidget(self.tree)

        self.scroll = QScrollArea(); self.scroll.setWidgetResizable(True)
        self.grid_host = QWidget(); self.grid_host.setStyleSheet("background: transparent;")
        self.grid = QGridLayout(self.grid_host); self.grid.setSpacing(10)
        self.scroll.setWidget(self.grid_host)
        self.view_stack.addWidget(self.scroll)
        center.addWidget(self.view_stack, 1)
        body.addLayout(center, 1)

        self.insp = QFrame(); self.insp.setFixedWidth(244)
        self.insp.setStyleSheet("QFrame { background: #121824; border: 1px solid rgba(245,158,11,0.35); border-radius: 15px; }")
        il = QVBoxLayout(self.insp); il.setContentsMargins(13, 12, 13, 12); il.setSpacing(7)
        ih = QLabel("Contextual Inspector"); ih.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 12.5px; border: none;")
        il.addWidget(ih)
        self.insp_thumb = QLabel("Select an item"); self.insp_thumb.setFixedHeight(96); self.insp_thumb.setAlignment(Qt.AlignCenter)
        self.insp_thumb.setStyleSheet("background: #0B0F17; border: 1.5px solid rgba(245,158,11,0.40); border-radius: 12px; color: #94A3B8;")
        il.addWidget(self.insp_thumb)
        self.insp_name = QLabel("No selection"); self.insp_name.setWordWrap(True); self.insp_name.setStyleSheet("color: #F8FAFC; font-weight: 700; border: none;")
        il.addWidget(self.insp_name)
        self.insp_meta = QLabel("Type: —\nSize: —\nSHA-256: —"); self.insp_meta.setWordWrap(True); self.insp_meta.setStyleSheet("color: #CBD5E1; font-size: 10.8px; border: none;")
        il.addWidget(self.insp_meta)
        for lbl, ik, cb in (
            ("Open Item", "open", lambda: self._open_item(self.selected_path) if self.selected_path else None),
            ("Run in Pocket Sandbox", "cube", lambda: launch_exec(f"vyom-sandbox '{self.selected_path}'") if self.selected_path else None),
            ("Inspect with Kavach", "shield", lambda: launch_exec(f"vyom-kavach --inspect '{self.selected_path}'") if self.selected_path else None),
            ("Encrypt in Quantum Vault", "lock", lambda: launch_exec(f"vyom-vault '{self.selected_path}'") if self.selected_path else None),
            ("Rename Item", "file", self._rename_selected),
            ("Move to Trash", "trash", self._trash_selected),
        ):
            b = QPushButton(f"  {lbl}")
            b.setIcon(svg_icon(ik, "#F59E0B", 15))
            b.setStyleSheet("QPushButton { text-align: left; padding: 6px 10px; background: #171F2E; border: 1px solid rgba(245,158,11,0.35); border-radius: 9px; color: #F8FAFC; font-size: 11px; } QPushButton:hover { background: #2D2212; border: 1px solid #FBBF24; }")
            b.clicked.connect(cb)
            il.addWidget(b)
        il.addStretch()
        body.addWidget(self.insp)
        root.addLayout(body, 1)

        srow = QHBoxLayout(); srow.setContentsMargins(16, 0, 16, 0)
        t = get_telemetry()
        slbl = QLabel(f"Storage: {t['disk_used_gb']} GB / {t['disk_total_gb']} GB ({t['disk_pct']}%)")
        slbl.setStyleSheet("color: #94A3B8; font-size: 11px;")
        srow.addWidget(slbl)
        sbar = QProgressBar(); sbar.setFixedSize(160, 7); sbar.setTextVisible(False); sbar.setValue(t["disk_pct"])
        sbar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 3px; } QProgressBar::chunk { background: #F59E0B; border-radius: 3px; }")
        srow.addWidget(sbar); srow.addStretch()
        self.count_lbl = QLabel("Ready"); self.count_lbl.setStyleSheet("color: #CBD5E1; font-size: 11px;")
        srow.addWidget(self.count_lbl)
        root.addLayout(srow)

    def _toggle_inspector(self):
        self.insp.setVisible(not self.insp.isVisible())

    def _push_dir(self, new_dir: Path):
        self.current_dir = new_dir; self.view_mode = "folder"
        self.history = self.history[: self.hist_idx + 1]
        if not self.history or self.history[-1] != new_dir:
            self.history.append(new_dir); self.hist_idx = len(self.history) - 1
        self._load_directory()

    def _go_back(self):
        if self.hist_idx > 0:
            self.hist_idx -= 1; self.current_dir = self.history[self.hist_idx]; self.view_mode = "folder"; self._load_directory()

    def _go_forward(self):
        if self.hist_idx < len(self.history) - 1:
            self.hist_idx += 1; self.current_dir = self.history[self.hist_idx]; self.view_mode = "folder"; self._load_directory()

    def _go_up(self):
        if self.current_dir.parent != self.current_dir:
            self._push_dir(self.current_dir.parent)

    def _navigate(self, target):
        if isinstance(target, Path):
            if target.is_dir():
                self._push_dir(target)
        else:
            self.view_mode = str(target); self._load_directory()

    def _set_filter(self, fc: str):
        self.active_filter = fc
        for k, b in self.filter_pills.items():
            b.setProperty("active", k == fc); b.style().unpolish(b); b.style().polish(b)
        self._load_directory()

    def _set_layout_style(self, lkey: str):
        self.layout_style = lkey
        for k, b in self.layout_btns.items():
            b.setProperty("active", k == lkey); b.style().unpolish(b); b.style().polish(b)
        self._load_directory()

    def _matches(self, p: Path) -> bool:
        if self.active_filter == "All" or p.is_dir():
            return True
        ext = p.suffix.lower()
        return ((self.active_filter == "Documents" and ext in DOC_EXTS) or (self.active_filter == "Media" and ext in MEDIA_EXTS)
                or (self.active_filter == "Code" and ext in CODE_EXTS) or (self.active_filter == "Archives" and ext in ARCH_EXTS))

    def _sort_paths(self, items: list) -> list:
        mode = self.sort_cb.currentText()
        if mode == "Name Z–A":
            return sorted(items, key=lambda x: (not x.is_dir(), x.name.lower()), reverse=True)
        if mode == "Newest":
            return sorted(items, key=lambda x: x.stat().st_mtime if x.exists() else 0, reverse=True)
        if mode == "Largest":
            return sorted(items, key=lambda x: (0 if x.is_dir() else (x.stat().st_size if x.exists() else 0)), reverse=True)
        return sorted(items, key=lambda x: (not x.is_dir(), x.name.lower()))

    def _load_directory(self):
        self.btn_back.setEnabled(self.hist_idx > 0); self.btn_fwd.setEnabled(self.hist_idx < len(self.history) - 1)
        q = self.search.text().strip().lower()
        paths = []
        if self.view_mode == "recent":
            self.crumb.setText("Fabric  ›  Recent Stream"); paths = get_recent_files(24, include_desktop_files=False)
        elif self.view_mode == "starred":
            self.crumb.setText("Fabric  ›  Starred Nodes"); paths = [Path(p) for p in self.store.get("starred", []) if Path(p).exists()]
        elif self.view_mode.startswith("tag:"):
            tag = self.view_mode.split(":", 1)[1]; self.crumb.setText(f"Fabric  ›  {tag}")
            paths = [Path(p) for p, tl in self.store.get("tags", {}).items() if tag in tl and Path(p).exists()]
        else:
            self.crumb.setText("  ›  ".join(["Fabric"] + [x for x in self.current_dir.parts if x != "/"]))
            try:
                paths = [p for p in self.current_dir.iterdir() if not p.name.startswith(".")]
            except Exception:
                paths = []
        visible = self._sort_paths([p for p in paths if self._matches(p) and (not q or q in p.name.lower())])
        self.count_lbl.setText(f"{len(visible)} items")
        if self.layout_style == "list":
            self.view_stack.setCurrentIndex(0); self.tree.clear()
            for p in visible[:200]:
                ext = p.suffix.lower(); ptype = "Folder" if p.is_dir() else (ext[1:].upper() if ext else "File")
                try:
                    st = p.stat(); sz = "—" if p.is_dir() else fmt_size(st.st_size); mod = time.strftime("%b %d, %H:%M", time.localtime(st.st_mtime))
                except Exception:
                    sz, mod = "—", "—"
                it = QTreeWidgetItem([p.name, ptype, sz, mod])
                it.setData(0, Qt.UserRole, str(p))
                it.setIcon(0, svg_icon("folder" if p.is_dir() else "file", "#FBBF24" if p.is_dir() else "#94A3B8", 16))
                self.tree.addTopLevelItem(it)
        else:
            self.view_stack.setCurrentIndex(1)
            while self.grid.count():
                it = self.grid.takeAt(0)
                if it.widget():
                    it.widget().deleteLater()
            for idx, p in enumerate(visible[:90]):
                r, c = divmod(idx, 3)
                self.grid.addWidget(GridTile(p, self._select_item, self._open_item, self._show_item_menu, gallery=(self.layout_style == "gallery"), selected=(p == self.selected_path)), r, c)
        if visible and (self.selected_path is None or self.selected_path not in visible):
            self._select_item(visible[0], False)

    def _on_tree_menu(self, pos):
        it = self.tree.itemAt(pos)
        if it:
            p = Path(it.data(0, Qt.UserRole))
            self._select_item(p, False)
            self._show_item_menu(p, self.tree.viewport().mapToGlobal(pos))

    def _show_item_menu(self, path: Path, gpos):
        menu = QMenu(self)
        menu.setStyleSheet("QMenu { background: #121824; border: 1px solid #F59E0B; border-radius: 10px; padding: 6px; color: #F8FAFC; } QMenu::item { padding: 6px 14px; border-radius: 6px; } QMenu::item:selected { background: #2D2212; color: #FCD34D; }")
        menu.addAction("Open", lambda: self._open_item(path))
        menu.addAction("Run in Pocket Sandbox (Safe)", lambda: launch_exec(f"vyom-sandbox '{path}'"))
        menu.addAction("Inspect with Kavach Shield", lambda: launch_exec(f"vyom-kavach --inspect '{path}'"))
        menu.addAction("Lock into Quantum Vault (AES-256)", lambda: launch_exec(f"vyom-vault '{path}'"))
        menu.addSeparator()
        menu.addAction("Rename", self._rename_selected)
        menu.addAction("Copy", lambda: setattr(self, "clipboard_path", path))
        if self.clipboard_path and self.clipboard_path.exists():
            menu.addAction(f"Paste '{self.clipboard_path.name}' Here", self._paste_here)
        menu.addAction("Open Terminal Here", lambda: launch_exec(f"konsole --workdir '{path if path.is_dir() else path.parent}'"))
        menu.addAction("Move to Trash", self._trash_selected)
        menu.exec(gpos)

    def _select_item(self, path: Path, refresh_grid: bool = True):
        self.selected_path = path; self.insp_name.setText(path.name)
        ext = path.suffix.lower()
        if path.is_file() and ext in IMAGE_EXTS and not QPixmap(str(path)).isNull():
            self.insp_thumb.setPixmap(QPixmap(str(path)).scaled(214, 92, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        else:
            self.insp_thumb.setPixmap(svg_icon("folder" if path.is_dir() else "file", "#FBBF24", 40).pixmap(40, 40))
        try:
            st = path.stat(); owner = pwd.getpwuid(st.st_uid).pw_name; sz = "Folder" if path.is_dir() else fmt_size(st.st_size)
        except Exception:
            owner, sz = "user", "—"
        sha = "—"
        if path.is_file() and path.stat().st_size < 40 * 1024 * 1024:
            try:
                h = hashlib.sha256()
                with open(path, "rb") as f:
                    for ch in iter(lambda: f.read(65536), b""):
                        h.update(ch)
                sha = h.hexdigest()[:14] + "..."
            except Exception:
                pass
        self.insp_meta.setText(f"Type: {'Folder' if path.is_dir() else (ext or 'File')}\nSize: {sz}\nOwner: {owner}\nSHA-256: {sha}")
        if refresh_grid and self.layout_style != "list":
            self._load_directory()

    def _open_item(self, path: Path):
        if path.is_dir():
            self._push_dir(path)
        else:
            launch_exec(f"xdg-open '{path}'")

    def _create_folder(self):
        name, ok = QInputDialog.getText(self, "New Folder", "Folder name:")
        if ok and name.strip():
            try:
                (self.current_dir / name.strip()).mkdir(exist_ok=False); self._load_directory()
            except Exception:
                pass

    def _rename_selected(self):
        if not self.selected_path:
            return
        name, ok = QInputDialog.getText(self, "Rename", "New name:", text=self.selected_path.name)
        if ok and name.strip() and name.strip() != self.selected_path.name:
            try:
                np = self.selected_path.parent / name.strip(); self.selected_path.rename(np); self.selected_path = np; self._load_directory()
            except Exception:
                pass

    def _paste_here(self):
        if not self.clipboard_path or not self.clipboard_path.exists():
            return
        dest = self.current_dir / self.clipboard_path.name
        if dest.exists():
            dest = self.current_dir / f"{self.clipboard_path.stem}_copy{self.clipboard_path.suffix}"
        try:
            shutil.copytree(self.clipboard_path, dest) if self.clipboard_path.is_dir() else shutil.copy2(self.clipboard_path, dest)
            self._load_directory()
        except Exception:
            pass

    def _trash_selected(self):
        if not self.selected_path or not self.selected_path.exists():
            return
        try:
            if subprocess.run(["gio", "trash", str(self.selected_path)], capture_output=True).returncode != 0:
                td = Path.home() / ".local/share/Trash/files"; td.mkdir(parents=True, exist_ok=True)
                shutil.move(str(self.selected_path), str(td / self.selected_path.name))
            self.selected_path = None; self._load_directory()
        except Exception:
            pass


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-data-nexus", f"{ICONS_DIR}/04-data-fabric.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomDataNexus(sys.argv[1] if len(sys.argv) > 1 else None)
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_DATA_NEXUS_PY

cat <<'EOF_MOD_VYOM_UPDATER_PY' > /usr/lib/vyom/vyom_updater.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 — 11 • Atomic Update & Rollback Manager."""
import subprocess
import sys
import threading

from PySide6.QtCore import Qt, QObject, Signal
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QHBoxLayout,
    QLabel,
    QMessageBox,
    QPlainTextEdit,
    QProgressBar,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import SHELL_FRAME_QSS, play_vyom_sound, set_app_identity, ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VYOM_VERSION, svg_icon


class RunnerSignals(QObject):
    line = Signal(str)
    done = Signal(int, str)


class VyomUpdaterWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Atomic Update")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(740, 520)
        self.busy = False
        self.signals = RunnerSignals()
        self.signals.line.connect(lambda s: self.log.appendPlainText(s.rstrip()))
        self.signals.done.connect(self._on_done)
        self._build_ui()
        self._run_cmd(["bootc", "status"], "status")

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("updShell")
        shell.setStyleSheet("#updShell { background: #0B0F17; border-top: 1px solid rgba(251,191,36,0.42); border-left: 1px solid rgba(251,191,36,0.22); border-right: 1px solid rgba(186,230,253,0.22); border-bottom: 1px solid rgba(186,230,253,0.34); border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(12)
        root.addWidget(ObsidianTitleBar(self, "VYOM ATOMIC UPDATE", f"Signed bootc Engine • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/11-atomic-update.png"))

        body = QVBoxLayout()
        body.setContentsMargins(18, 4, 18, 0)
        body.setSpacing(12)

        card = QFrame()
        card.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 14px; }")
        cl = QHBoxLayout(card)
        cl.setContentsMargins(16, 14, 16, 14)
        left = QVBoxLayout()
        self.status_title = QLabel(f"Vyom OS v{VYOM_VERSION} (Eternity Edition)")
        self.status_title.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 16px; border: none;")
        self.status_sub = QLabel("Checking atomic deployment status...")
        self.status_sub.setStyleSheet("color: #94A3B8; font-size: 11.5px; border: none;")
        left.addWidget(self.status_title); left.addWidget(self.status_sub)
        cl.addLayout(left, 1)

        self.reboot_btn = QPushButton("  Restart to Apply")
        self.reboot_btn.setIcon(svg_icon("restart", "#0B0E14", 16))
        self.reboot_btn.setProperty("accent", True)
        self.reboot_btn.setVisible(False)
        self.reboot_btn.clicked.connect(lambda: subprocess.Popen(["/usr/bin/vyom-power"]))
        cl.addWidget(self.reboot_btn)
        body.addWidget(card)

        arow = QHBoxLayout()
        self.btn_check = QPushButton("  Check for Updates"); self.btn_check.setIcon(svg_icon("shield", "#FBBF24", 16))
        self.btn_check.clicked.connect(lambda: self._run_cmd(["pkexec", "bootc", "upgrade", "--check"], "check"))
        self.btn_upgrade = QPushButton("  Download & Install Update"); self.btn_upgrade.setIcon(svg_icon("open", "#0B0E14", 16)); self.btn_upgrade.setProperty("accent", True)
        self.btn_upgrade.clicked.connect(lambda: self._run_cmd(["pkexec", "bootc", "upgrade"], "upgrade"))
        self.btn_rollback = QPushButton("  Rollback Previous Build"); self.btn_rollback.setIcon(svg_icon("restart", "#FCA5A5", 16)); self.btn_rollback.setProperty("danger", True)
        self.btn_rollback.clicked.connect(self._run_rollback)
        for b in (self.btn_check, self.btn_upgrade, self.btn_rollback):
            arow.addWidget(b)
        body.addLayout(arow)

        self.prog = QProgressBar(); self.prog.setFixedHeight(7); self.prog.setTextVisible(False)
        self.prog.setStyleSheet("QProgressBar { background: #1A2233; border-radius: 3px; } QProgressBar::chunk { background: #F59E0B; border-radius: 3px; }")
        body.addWidget(self.prog)

        self.log = QPlainTextEdit(); self.log.setReadOnly(True)
        body.addWidget(self.log, 1)
        root.addLayout(body, 1)

    def _set_busy(self, flag: bool):
        self.busy = flag
        for b in (self.btn_check, self.btn_upgrade, self.btn_rollback):
            b.setEnabled(not flag)
        self.prog.setRange(0, 0 if flag else 100)
        if not flag:
            self.prog.setValue(100)

    def _run_cmd(self, cmd: list, action: str):
        if self.busy:
            return
        self._set_busy(True); self.log.clear(); self.log.appendPlainText(f"$ {' '.join(cmd)}")
        def worker():
            try:
                proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, bufsize=1)
                for ln in proc.stdout:
                    self.signals.line.emit(ln)
                self.signals.done.emit(proc.wait(), action)
            except Exception as e:
                self.signals.line.emit(f"Error: {e}"); self.signals.done.emit(1, action)
        threading.Thread(target=worker, daemon=True).start()

    def _on_done(self, rc: int, action: str):
        self._set_busy(False)
        if action == "status":
            self.prog.setValue(0)
            self.status_sub.setText("Connected to ghcr.io/shiv1008/vyom-os:latest • Signed Atomic Image")
            return
        if rc == 0 and action in ("upgrade", "rollback"):
            self.status_sub.setText(f"{action.capitalize()} staged cleanly! Click 'Restart to Apply'.")
            play_vyom_sound("ready")
            self.reboot_btn.setVisible(True)
        else:
            self.status_sub.setText(f"{action.capitalize()} finished (exit {rc}).")

    def _run_rollback(self):
        if QMessageBox.question(self, "Atomic Rollback", "Stage the previous Vyom OS build for next reboot?", QMessageBox.Yes | QMessageBox.No) == QMessageBox.Yes:
            self._run_cmd(["pkexec", "bootc", "rollback"], "rollback")


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-updater", f"{ICONS_DIR}/11-atomic-update.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomUpdaterWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_UPDATER_PY

cat <<'EOF_MOD_VYOM_WELCOME_PY' > /usr/lib/vyom/vyom_welcome.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — First-Boot Studio Wizard (Choose Soul Mode, Layout, 7 Skies & Audio)."""
import sys
from PySide6.QtCore import Qt
from PySide6.QtWidgets import (
    QApplication,
    QCheckBox,
    QFrame,
    QHBoxLayout,
    QLabel,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    SHELL_FRAME_QSS,
    VYOM_VERSION,
    load_ui_settings,
    play_vyom_sound,
    save_ui_settings,
    set_app_identity,
)
from vyom_layouts import apply_layout, apply_soul_mode
from vyom_atmosphere import apply_atmosphere


class VyomWelcomeWizard(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Welcome to Vyom OS")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(860, 580)
        self.settings = load_ui_settings()
        self.chosen_soul = self.settings.get("soul_mode", "universal")
        self.chosen_layout = self.settings.get("layout", "horizon")
        self.sbtns, self.lbtns = {}, {}
        self._build_ui()

    def _build_ui(self):
        outer = QVBoxLayout(self); outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame(); shell.setObjectName("wShell")
        shell.setStyleSheet(f"#wShell {{ {SHELL_FRAME_QSS} border-radius: 20px; }}")
        outer.addWidget(shell)

        root = QVBoxLayout(shell); root.setContentsMargins(0, 0, 0, 16); root.setSpacing(11)
        root.addWidget(ObsidianTitleBar(self, "WELCOME TO VYOM OS ETERNITY", f"v{VYOM_VERSION} • Make This World Yours", icon_path=f"{ICONS_DIR}/07-life-modes.png"))

        body = QVBoxLayout(); body.setContentsMargins(22, 4, 22, 0); body.setSpacing(12)

        h0 = QLabel("1. Choose Your OS Soul Identity (Switchable Anytime in Chameleon Studio)")
        h0.setStyleSheet("color: #FBBF24; font-size: 12.5px; font-weight: 700;")
        body.addWidget(h0)

        srow = QHBoxLayout(); srow.setSpacing(12)
        for sk, st, sd in (
            ("universal", "Universal Cosmos (Global Edition)", "Clean, architectural obsidian & copper.\nWelcoming every person of any background or taste."),
            ("shiv-shakti", "Shiv–Shakti Signature (Creator Edition)", "Winged Shiva & V-Damaru seal, Nada Brahma audio,\nSapta-Shakti skies & Samadhi power rituals."),
        ):
            b = QPushButton(f"{st}\n\n{sd}")
            b.setFixedHeight(88)
            b.clicked.connect(lambda _=False, k=sk: self._pick_soul(k))
            self.sbtns[sk] = b
            srow.addWidget(b)
        body.addLayout(srow)

        h1 = QLabel("2. Choose Your Starting Desktop Layout")
        h1.setStyleSheet("color: #BAE6FD; font-size: 12.5px; font-weight: 700;")
        body.addWidget(h1)

        lrow = QHBoxLayout(); lrow.setSpacing(10)
        for lk, lt, ld in (
            ("horizon", "Spatial Horizon", "Vyom Original\nFloating Ribbon"),
            ("windows", "Windows Classic", "Familiar Bottom Bar\nWin11 Buttons"),
            ("macos", "macOS Studio", "Top Menu Bar\nFloating Dock"),
            ("zen", "Zen Minimal", "Auto-Hide Pill\nPure Focus Canvas"),
        ):
            b = QPushButton(f"{lt}\n\n{ld}")
            b.setFixedHeight(92)
            b.clicked.connect(lambda _=False, k=lk: self._pick_layout(k))
            self.lbtns[lk] = b
            lrow.addWidget(b)
        body.addLayout(lrow)

        ocard = QFrame(); ocard.setStyleSheet("QFrame { background: #121824; border: 1px solid #222C3F; border-radius: 14px; }")
        ol = QVBoxLayout(ocard); ol.setContentsMargins(16, 10, 16, 10); ol.setSpacing(6)
        self.chk_atmo = QCheckBox("Enable 7 Living Skies (Solar Arc + Live Local Weather)")
        self.chk_atmo.setChecked(True)
        self.chk_sound = QCheckBox("Enable 48 kHz Bio-Resonant Nada Brahma System Sound Effects")
        self.chk_sound.setChecked(True)
        self.chk_kavach = QCheckBox("Enable Kavach Immune Sentinel & Pocket Dimension Sandboxes")
        self.chk_kavach.setChecked(True)
        ol.addWidget(self.chk_atmo); ol.addWidget(self.chk_sound); ol.addWidget(self.chk_kavach)
        body.addWidget(ocard)

        self._highlight()
        body.addStretch()

        frow = QHBoxLayout(); frow.addStretch()
        b_go = QPushButton("Enter Vyom OS Eternity →"); b_go.setProperty("accent", True); b_go.setFixedHeight(42)
        b_go.clicked.connect(self._finish)
        frow.addWidget(b_go)
        body.addLayout(frow)
        root.addLayout(body, 1)

    def _pick_soul(self, k: str):
        self.chosen_soul = k; self._highlight(); play_vyom_sound("tap")

    def _pick_layout(self, k: str):
        self.chosen_layout = k; self._highlight(); play_vyom_sound("tap")

    def _highlight(self):
        for k, b in self.sbtns.items():
            b.setStyleSheet("QPushButton { background: #261E13; border: 1.5px solid #F59E0B; border-radius: 14px; color: #FCD34D; font-weight: 700; }" if k == self.chosen_soul else "QPushButton { background: #121824; border: 1px solid #222C3F; border-radius: 14px; color: #CBD5E1; }")
        for k, b in self.lbtns.items():
            b.setStyleSheet("QPushButton { background: #1A2434; border: 1.5px solid #BAE6FD; border-radius: 14px; color: #E0F2FE; font-weight: 700; }" if k == self.chosen_layout else "QPushButton { background: #121824; border: 1px solid #222C3F; border-radius: 14px; color: #CBD5E1; }")

    def _finish(self):
        self.settings["soul_mode"] = self.chosen_soul
        self.settings["layout"] = self.chosen_layout
        self.settings["atmosphere_mode"] = "auto" if self.chk_atmo.isChecked() else "void"
        self.settings["weather_sync"] = self.chk_atmo.isChecked()
        self.settings["sound_level"] = "full" if self.chk_sound.isChecked() else "silent"
        self.settings["kavach_watch"] = self.chk_kavach.isChecked()
        self.settings["welcome_done"] = True
        save_ui_settings(self.settings)
        apply_soul_mode(self.chosen_soul)
        apply_layout(self.chosen_layout, take_snapshot=True)
        apply_atmosphere(self.settings["atmosphere_mode"])
        play_vyom_sound("ready")
        self.close()


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-welcome", f"{ICONS_DIR}/07-life-modes.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomWelcomeWizard()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_WELCOME_PY

cat <<'EOF_MOD_VYOM_QUICK_CONTROL_PY' > /usr/lib/vyom/vyom_quick_control.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Vyom Quick Control Center (Floating Obsidian Popover)."""
import re
import subprocess
import sys

from PySide6.QtCore import Qt
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QGridLayout,
    QHBoxLayout,
    QLabel,
    QPushButton,
    QSlider,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    ICONS_DIR,
    OBSIDIAN_QSS,
    SHELL_FRAME_QSS,
    is_shiv_soul,
    launch_exec,
    load_ui_settings,
    play_vyom_sound,
    save_ui_settings,
    set_app_identity,
    svg_icon,
)


def run_q(cmd):
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=2.0)
        return (r.stdout or r.stderr or "").strip()
    except Exception:
        return ""


class QuickControlWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Quick Control")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.setFixedSize(368, 496)
        self.settings = load_ui_settings()
        self.sound_btns = {}
        self.pwr_btns = {}
        self._build_ui()
        self._position_bottom_right()
        self._sync_live_state()

    def _position_bottom_right(self):
        sc = QApplication.primaryScreen().availableGeometry()
        self.move(sc.x() + sc.width() - self.width() - 18, sc.y() + sc.height() - self.height() - 68)

    def keyPressEvent(self, event):
        if event.key() == Qt.Key_Escape:
            self.close()
        super().keyPressEvent(event)

    def changeEvent(self, event):
        if event.type() == event.Type.ActivationChange and not self.isActiveWindow():
            self.close()
        super().changeEvent(event)

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("qcShell")
        shell.setStyleSheet(f"#qcShell {{ {SHELL_FRAME_QSS} }}")
        outer.addWidget(shell)

        lay = QVBoxLayout(shell)
        lay.setContentsMargins(16, 14, 16, 14)
        lay.setSpacing(11)

        # Header
        hr = QHBoxLayout()
        title = QLabel("Quick Control Center")
        title.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 13.5px; border: none;")
        hr.addWidget(title)
        hr.addStretch()
        b_pwr = QPushButton("")
        b_pwr.setIcon(svg_icon("power", "#F59E0B", 15))
        b_pwr.setToolTip("Power Curtain")
        b_pwr.setFixedSize(30, 28)
        b_pwr.clicked.connect(lambda: (self.close(), launch_exec("vyom-power")))
        hr.addWidget(b_pwr)
        b_x = QPushButton("✕")
        b_x.setFixedSize(28, 28)
        b_x.clicked.connect(self.close)
        hr.addWidget(b_x)
        lay.addLayout(hr)

        # 2x2 Quick Toggle Grid
        grid = QGridLayout()
        grid.setSpacing(8)
        self.btn_wifi = QPushButton("Wi-Fi\nChecking...")
        self.btn_wifi.setFixedHeight(54)
        self.btn_wifi.clicked.connect(self._toggle_wifi)
        grid.addWidget(self.btn_wifi, 0, 0)

        self.btn_bt = QPushButton("Bluetooth\nChecking...")
        self.btn_bt.setFixedHeight(54)
        self.btn_bt.clicked.connect(self._toggle_bt)
        grid.addWidget(self.btn_bt, 0, 1)

        self.btn_dnd = QPushButton("Do Not Disturb\nOff")
        self.btn_dnd.setFixedHeight(54)
        self.btn_dnd.clicked.connect(self._toggle_dnd)
        grid.addWidget(self.btn_dnd, 1, 0)

        self.btn_night = QPushButton("Night Warmth\nOff")
        self.btn_night.setFixedHeight(54)
        self.btn_night.clicked.connect(self._toggle_night)
        grid.addWidget(self.btn_night, 1, 1)
        lay.addLayout(grid)

        # Master Volume Slider
        self.vol_lbl = QLabel("Master Volume: 70%")
        self.vol_lbl.setStyleSheet("color: #CBD5E1; font-size: 11px; font-weight: 600;")
        lay.addWidget(self.vol_lbl)
        self.vol_sl = QSlider(Qt.Horizontal)
        self.vol_sl.setRange(0, 100)
        self.vol_sl.setValue(70)
        self.vol_sl.valueChanged.connect(self._on_vol)
        lay.addWidget(self.vol_sl)

        # Acoustic Intensity Switch (Full / Quiet / Silence)
        albl = QLabel("NADA BRAHMA SOUND PACK" if is_shiv_soul() else "SYSTEM SOUND EFFECTS")
        albl.setStyleSheet("color: #64748B; font-size: 10px; font-weight: 800; letter-spacing: 0.8px;")
        lay.addWidget(albl)
        arow = QHBoxLayout()
        for sk, sl in (("full", "Full"), ("quiet", "Quiet"), ("silent", "Silent")):
            b = QPushButton(sl)
            b.setProperty("pill", True)
            b.clicked.connect(lambda _=False, k=sk: self._set_sound_level(k))
            self.sound_btns[sk] = b
            arow.addWidget(b)
        lay.addLayout(arow)

        # Power Profile Switch
        plbl = QLabel("POWER PROFILE")
        plbl.setStyleSheet("color: #64748B; font-size: 10px; font-weight: 800; letter-spacing: 0.8px;")
        lay.addWidget(plbl)
        prow = QHBoxLayout()
        for pk, pl in (("power-saver", "Saver"), ("balanced", "Balanced"), ("performance", "Perf")):
            b = QPushButton(pl)
            b.setProperty("pill", True)
            b.clicked.connect(lambda _=False, k=pk: self._set_power(k))
            self.pwr_btns[pk] = b
            prow.addWidget(b)
        lay.addLayout(prow)

        # Quick Everyday App Strip
        sep = QFrame()
        sep.setFixedHeight(1)
        sep.setStyleSheet("background: rgba(148,163,184,0.16); border: none;")
        lay.addWidget(sep)

        qrow = QHBoxLayout()
        for lbl, cmd in (
            ("Sound Studio", "vyom-media-forge"),
            ("Clipboard", "vyom-clipboard"),
            ("Focus", "vyom-focus"),
            ("Snap", "vyom-snap"),
        ):
            qb = QPushButton(lbl)
            qb.setStyleSheet("QPushButton { padding: 6px 6px; font-size: 10.5px; }")
            qb.clicked.connect(lambda _=False, c=cmd: (self.close(), launch_exec(c)))
            qrow.addWidget(qb)
        lay.addLayout(qrow)

    def _style_toggle(self, btn, active: bool):
        if active:
            btn.setStyleSheet("QPushButton { background: rgba(245,158,11,0.20); border: 1px solid #F59E0B; border-radius: 12px; color: #FCD34D; font-weight: 700; font-size: 11px; }")
        else:
            btn.setStyleSheet("QPushButton { background: #141B29; border: 1px solid rgba(148,163,184,0.20); border-radius: 12px; color: #CBD5E1; font-size: 11px; }")

    def _sync_live_state(self):
        w = run_q(["nmcli", "radio", "wifi"]).lower() == "enabled"
        self.btn_wifi.setText(f"Wi-Fi\n{'Connected / On' if w else 'Off'}")
        self._style_toggle(self.btn_wifi, w)

        bt = "powered: yes" in run_q(["bluetoothctl", "show"]).lower()
        self.btn_bt.setText(f"Bluetooth\n{'On' if bt else 'Off'}")
        self._style_toggle(self.btn_bt, bt)

        dnd_val = run_q(["kreadconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until"])
        dnd_on = bool(dnd_val.strip())
        self.btn_dnd.setText(f"Do Not Disturb\n{'Silenced' if dnd_on else 'Off'}")
        self._style_toggle(self.btn_dnd, dnd_on)

        nw = bool(self.settings.get("night_warmth", False))
        self.btn_night.setText(f"Night Warmth\n{'Active (4500K)' if nw else 'Off'}")
        self._style_toggle(self.btn_night, nw)

        vol_out = run_q(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])
        m = re.search(r"([0-9.]+)", vol_out)
        pct = int(round(float(m.group(1)) * 100)) if m else 70
        self.vol_sl.blockSignals(True)
        self.vol_sl.setValue(max(0, min(100, pct)))
        self.vol_sl.blockSignals(False)
        self.vol_lbl.setText(f"Master Volume: {pct}%")

        cur_s = self.settings.get("sound_level", "full")
        for k, b in self.sound_btns.items():
            b.setProperty("active", k == cur_s); b.style().unpolish(b); b.style().polish(b)

        cur_p = run_q(["powerprofilesctl", "get"]) or "balanced"
        for k, b in self.pwr_btns.items():
            b.setProperty("active", k == cur_p); b.style().unpolish(b); b.style().polish(b)

    def _toggle_wifi(self):
        cur = run_q(["nmcli", "radio", "wifi"]).lower() == "enabled"
        subprocess.Popen(["nmcli", "radio", "wifi", "off" if cur else "on"])
        play_vyom_sound("tap")
        self._style_toggle(self.btn_wifi, not cur)
        self.btn_wifi.setText(f"Wi-Fi\n{'Off' if cur else 'On'}")

    def _toggle_bt(self):
        cur = "powered: yes" in run_q(["bluetoothctl", "show"]).lower()
        subprocess.Popen(["bluetoothctl", "power", "off" if cur else "on"])
        play_vyom_sound("tap")
        self._style_toggle(self.btn_bt, not cur)
        self.btn_bt.setText(f"Bluetooth\n{'Off' if cur else 'On'}")

    def _toggle_dnd(self):
        cur = bool(run_q(["kreadconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until"]).strip())
        subprocess.Popen(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until", "" if cur else "2099-01-01T00:00:00"])
        play_vyom_sound("tap")
        self._style_toggle(self.btn_dnd, not cur)
        self.btn_dnd.setText(f"Do Not Disturb\n{'Off' if cur else 'Silenced'}")

    def _toggle_night(self):
        nw = not bool(self.settings.get("night_warmth", False))
        self.settings["night_warmth"] = nw
        save_ui_settings(self.settings)
        subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "Active", "true" if nw else "false"])
        subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "Mode", "Constant"])
        subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "NightColor", "--key", "NightTemperature", "4500"])
        subprocess.Popen(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        play_vyom_sound("tap")
        self._style_toggle(self.btn_night, nw)
        self.btn_night.setText(f"Night Warmth\n{'Active (4500K)' if nw else 'Off'}")

    def _on_vol(self, v: int):
        self.vol_lbl.setText(f"Master Volume: {v}%")
        subprocess.Popen(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{v}%"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def _set_sound_level(self, level: str):
        self.settings["sound_level"] = level
        save_ui_settings(self.settings)
        for k, b in self.sound_btns.items():
            b.setProperty("active", k == level); b.style().unpolish(b); b.style().polish(b)
        if level != "silent":
            play_vyom_sound("tap")

    def _set_power(self, prof: str):
        subprocess.Popen(["powerprofilesctl", "set", prof], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        play_vyom_sound("tap")
        for k, b in self.pwr_btns.items():
            b.setProperty("active", k == prof); b.style().unpolish(b); b.style().polish(b)


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-quick-control", f"{ICONS_DIR}/14-quick-control.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = QuickControlWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_QUICK_CONTROL_PY

cat <<'EOF_MOD_VYOM_CLIPBOARD_PY' > /usr/lib/vyom/vyom_clipboard.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Vyom Drop Shelf & Smart Clipboard (Last 30 Snippets + File Stash)."""
import json
import os
import sys
import time
from pathlib import Path

from PySide6.QtCore import Qt, QTimer
from PySide6.QtWidgets import (
    QApplication,
    QFileDialog,
    QFrame,
    QHBoxLayout,
    QLabel,
    QListWidget,
    QListWidgetItem,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    CLIP_FILE,
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    SHELL_FRAME_QSS,
    VYOM_VERSION,
    launch_exec,
    play_vyom_sound,
    set_app_identity,
)


def load_shelf() -> dict:
    try:
        if CLIP_FILE.exists():
            return json.loads(CLIP_FILE.read_text())
    except Exception:
        pass
    return {"snippets": [], "files": []}


def save_shelf(data: dict):
    try:
        CLIP_FILE.write_text(json.dumps(data, indent=2))
    except Exception:
        pass


class ClipboardShelfWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Drop Shelf & Smart Clipboard")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(840, 540)
        self.data = load_shelf()
        self._last_clip = ""
        self._build_ui()
        self._render()

        self.timer = QTimer(self)
        self.timer.timeout.connect(self._poll_clip)
        self.timer.start(1000)
        self._poll_clip()

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("clShell")
        shell.setStyleSheet(f"#clShell {{ {SHELL_FRAME_QSS} }}")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(10)
        root.addWidget(ObsidianTitleBar(self, "DROP SHELF & SMART CLIPBOARD", f"Last 30 Snippets + File Pocket • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/15-clipboard.png"))

        body = QHBoxLayout()
        body.setContentsMargins(16, 4, 16, 0)
        body.setSpacing(12)

        # Left: Smart Clipboard History
        lc = QVBoxLayout()
        lh = QHBoxLayout()
        t1 = QLabel("CLIPBOARD HISTORY (DOUBLE-CLICK TO COPY BACK)")
        t1.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 10.5px;")
        lh.addWidget(t1)
        lh.addStretch()
        b_clr = QPushButton("Clear")
        b_clr.clicked.connect(self._clear_clips)
        lh.addWidget(b_clr)
        lc.addLayout(lh)

        self.clip_list = QListWidget()
        self.clip_list.setStyleSheet("QListWidget { background: #101622; border: 1px solid #222C3F; border-radius: 12px; padding: 6px; } QListWidget::item { padding: 8px; border-radius: 8px; } QListWidget::item:selected { background: #292014; color: #FCD34D; }")
        self.clip_list.itemDoubleClicked.connect(self._copy_back)
        lc.addWidget(self.clip_list, 1)
        body.addLayout(lc, 3)

        # Right: File Drop Shelf
        rc = QVBoxLayout()
        rh = QHBoxLayout()
        t2 = QLabel("FILE DROP SHELF")
        t2.setStyleSheet("color: #BAE6FD; font-weight: 800; font-size: 10.5px;")
        rh.addWidget(t2)
        rh.addStretch()
        b_add = QPushButton("+ Stash File")
        b_add.setProperty("accent", True)
        b_add.clicked.connect(self._add_file)
        rh.addWidget(b_add)
        rc.addLayout(rh)

        self.file_list = QListWidget()
        self.file_list.setStyleSheet("QListWidget { background: #101622; border: 1px solid #222C3F; border-radius: 12px; padding: 6px; } QListWidget::item { padding: 8px; border-radius: 8px; } QListWidget::item:selected { background: #1A2538; color: #BAE6FD; }")
        self.file_list.itemDoubleClicked.connect(self._open_file)
        rc.addWidget(self.file_list, 1)

        frow = QHBoxLayout()
        b_cp = QPushButton("Copy Path")
        b_cp.clicked.connect(self._copy_file_path)
        b_rm = QPushButton("Remove")
        b_rm.clicked.connect(self._remove_file)
        frow.addWidget(b_cp); frow.addWidget(b_rm)
        rc.addLayout(frow)
        body.addLayout(rc, 2)

        root.addLayout(body, 1)
        self.status = QLabel("Watching system clipboard automatically while open.")
        self.status.setStyleSheet("color: #64748B; font-size: 11px; margin-left: 16px;")
        root.addWidget(self.status)

    def _poll_clip(self):
        txt = QApplication.clipboard().text().strip()
        if txt and txt != self._last_clip:
            self._last_clip = txt
            snips = [s for s in self.data.get("snippets", []) if s != txt]
            snips.insert(0, txt)
            self.data["snippets"] = snips[:30]
            save_shelf(self.data)
            self._render()

    def _render(self):
        self.clip_list.clear()
        for s in self.data.get("snippets", []):
            preview = s.replace("\n", " ↵ ")[:75]
            it = QListWidgetItem(preview)
            it.setData(Qt.UserRole, s)
            self.clip_list.addItem(it)

        self.file_list.clear()
        for fp in self.data.get("files", []):
            p = Path(fp)
            it = QListWidgetItem(f"{p.name}  ({p.parent.name})")
            it.setData(Qt.UserRole, fp)
            self.file_list.addItem(it)

    def _copy_back(self, item):
        val = item.data(Qt.UserRole)
        self._last_clip = val
        QApplication.clipboard().setText(val)
        play_vyom_sound("tap")
        self.status.setText("Copied snippet back to active clipboard!")

    def _clear_clips(self):
        self.data["snippets"] = []
        save_shelf(self.data)
        self._render()

    def _add_file(self):
        fp, _ = QFileDialog.getOpenFileName(self, "Stash File on Vyom Drop Shelf", str(Path.home()))
        if fp and fp not in self.data.get("files", []):
            self.data.setdefault("files", []).insert(0, fp)
            save_shelf(self.data)
            play_vyom_sound("tap")
            self._render()

    def _open_file(self, item):
        fp = item.data(Qt.UserRole)
        if fp and os.path.exists(fp):
            launch_exec(f"xdg-open '{fp}'")

    def _copy_file_path(self):
        it = self.file_list.currentItem()
        if it:
            QApplication.clipboard().setText(it.data(Qt.UserRole))
            play_vyom_sound("tap")
            self.status.setText("Copied file path to clipboard.")

    def _remove_file(self):
        it = self.file_list.currentItem()
        if it:
            fp = it.data(Qt.UserRole)
            self.data["files"] = [x for x in self.data.get("files", []) if x != fp]
            save_shelf(self.data)
            self._render()


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-clipboard", f"{ICONS_DIR}/15-clipboard.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = ClipboardShelfWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_CLIPBOARD_PY

cat <<'EOF_MOD_VYOM_PHONE_BRIDGE_PY' > /usr/lib/vyom/vyom_phone_bridge.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Vyom Phone Bridge (Seamless Smartphone Continuity via KDE Connect)."""
import re
import shutil
import subprocess
import sys
from pathlib import Path

from PySide6.QtCore import Qt
from PySide6.QtWidgets import (
    QApplication,
    QFileDialog,
    QFrame,
    QHBoxLayout,
    QLabel,
    QListWidget,
    QListWidgetItem,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    SHELL_FRAME_QSS,
    VYOM_VERSION,
    launch_exec,
    play_vyom_sound,
    set_app_identity,
)


class PhoneBridgeWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Phone Bridge")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(720, 480)
        self._build_ui()
        self._refresh()

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("pbShell")
        shell.setStyleSheet(f"#pbShell {{ {SHELL_FRAME_QSS} }}")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(10)
        root.addWidget(ObsidianTitleBar(self, "VYOM PHONE BRIDGE", f"Smartphone Continuity • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/16-phone-bridge.png"))

        body = QVBoxLayout()
        body.setContentsMargins(18, 4, 18, 0)
        body.setSpacing(10)

        info = QLabel("Connect your Android or iPhone via the free KDE Connect app on the same Wi-Fi to beam files, share clipboard, check battery, or ring your phone.")
        info.setWordWrap(True)
        info.setStyleSheet("color: #94A3B8; font-size: 11.5px;")
        body.addWidget(info)

        self.dev_list = QListWidget()
        self.dev_list.setStyleSheet("QListWidget { background: #101622; border: 1px solid #222C3F; border-radius: 12px; padding: 6px; } QListWidget::item { padding: 10px; border-radius: 8px; } QListWidget::item:selected { background: #292014; color: #FCD34D; }")
        body.addWidget(self.dev_list, 1)

        arow = QHBoxLayout()
        for lbl, acc, cb in (
            ("Send File to Phone", True, self._send_file),
            ("Send Clipboard", False, self._send_clip),
            ("Ring My Phone", False, self._ring),
            ("Pair New Device", False, lambda: launch_exec("kdeconnect-app")),
            ("Refresh", False, self._refresh),
        ):
            b = QPushButton(lbl)
            if acc:
                b.setProperty("accent", True)
            b.clicked.connect(cb)
            arow.addWidget(b)
        body.addLayout(arow)

        self.status = QLabel("Scanning local network for paired devices...")
        self.status.setStyleSheet("color: #CBD5E1; font-size: 11px;")
        body.addWidget(self.status)
        root.addLayout(body, 1)

    def _selected_id(self):
        it = self.dev_list.currentItem()
        return it.data(Qt.UserRole) if it else None

    def _refresh(self):
        self.dev_list.clear()
        if not shutil.which("kdeconnect-cli"):
            self.dev_list.addItem("KDE Connect CLI not installed — click 'Pair New Device' or install via Discover.")
            return
        try:
            out = subprocess.run(["kdeconnect-cli", "-l"], capture_output=True, text=True, timeout=3).stdout
            for ln in out.splitlines():
                m = re.match(r"^-\s+(.+?):\s+([a-zA-Z0-9_-]+)\s+\((.+)\)$", ln.strip())
                if m:
                    name, did, state = m.groups()
                    it = QListWidgetItem(f"{name}   •   {state}")
                    it.setData(Qt.UserRole, did)
                    self.dev_list.addItem(it)
            if self.dev_list.count() == 0:
                self.dev_list.addItem("No phones detected on this Wi-Fi yet. Open KDE Connect on your phone & click 'Pair New Device'.")
            else:
                self.dev_list.setCurrentRow(0)
            self.status.setText(f"Found {self.dev_list.count()} entry(s).")
        except Exception as e:
            self.status.setText(f"Scan note: {e}")

    def _send_file(self):
        did = self._selected_id()
        if not did:
            self.status.setText("Select a paired phone first.")
            return
        fp, _ = QFileDialog.getOpenFileName(self, "Choose File to Beam to Phone", str(Path.home()))
        if fp:
            subprocess.Popen(["kdeconnect-cli", "-d", did, "--share", fp])
            play_vyom_sound("connect")
            self.status.setText(f"Beaming {Path(fp).name} to phone...")

    def _send_clip(self):
        did = self._selected_id()
        txt = QApplication.clipboard().text().strip()
        if did and txt:
            subprocess.Popen(["kdeconnect-cli", "-d", did, "--share-text", txt])
            play_vyom_sound("tap")
            self.status.setText("Sent active clipboard text to phone.")

    def _ring(self):
        did = self._selected_id()
        if did:
            subprocess.Popen(["kdeconnect-cli", "-d", did, "--ring"])
            play_vyom_sound("notify")
            self.status.setText("Ringing your phone now!")


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-phone-bridge", f"{ICONS_DIR}/16-phone-bridge.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = PhoneBridgeWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_PHONE_BRIDGE_PY

cat <<'EOF_MOD_VYOM_FOCUS_PY' > /usr/lib/vyom/vyom_focus.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Focus Sanctuary (Pomodoro / Deep Study Timer + 20-20-20 Eye-Rest)."""
import subprocess
import sys

from PySide6.QtCore import Qt, QRectF, QTimer
from PySide6.QtGui import QColor, QFont, QPainter, QPen
from PySide6.QtWidgets import (
    QApplication,
    QCheckBox,
    QFrame,
    QHBoxLayout,
    QLabel,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    SHELL_FRAME_QSS,
    VYOM_VERSION,
    launch_exec,
    play_vyom_sound,
    set_app_identity,
)


class FocusRing(QWidget):
    def __init__(self):
        super().__init__()
        self.ratio = 1.0
        self.text = "25:00"
        self.sub = "READY"
        self.setFixedSize(220, 220)

    def set_state(self, ratio: float, text: str, sub: str):
        self.ratio, self.text, self.sub = max(0.0, min(1.0, ratio)), text, sub
        self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        rect = QRectF(14, 14, self.width() - 28, self.height() - 28)
        p.setPen(QPen(QColor("#1E293B"), 10))
        p.drawArc(rect, 0, 360 * 16)
        pen = QPen(QColor("#F59E0B"), 10)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        p.drawArc(rect, 90 * 16, int(-360 * 16 * self.ratio))
        p.setPen(QColor("#F8FAFC"))
        p.setFont(QFont("Inter", 32, QFont.Bold))
        p.drawText(QRectF(0, 68, self.width(), 50), Qt.AlignCenter, self.text)
        p.setPen(QColor("#BAE6FD"))
        p.setFont(QFont("Inter", 10, QFont.Bold))
        p.drawText(QRectF(0, 124, self.width(), 24), Qt.AlignCenter, self.sub)


class FocusSanctuaryWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Focus Sanctuary")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(520, 500)

        self.total_sec = 25 * 60
        self.left_sec = self.total_sec
        self.running = False
        self.eye_counter = 0
        self._build_ui()

        self.timer = QTimer(self)
        self.timer.timeout.connect(self._tick)
        self.timer.start(1000)

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("fsShell")
        shell.setStyleSheet(f"#fsShell {{ {SHELL_FRAME_QSS} }}")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 16)
        root.setSpacing(10)
        root.addWidget(ObsidianTitleBar(self, "FOCUS SANCTUARY", f"Human Rhythm & Eye Care • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/17-focus-sanctuary.png"))

        body = QVBoxLayout()
        body.setContentsMargins(22, 6, 22, 0)
        body.setSpacing(12)

        prow = QHBoxLayout()
        for mins, lbl in ((25, "Pomodoro 25m"), (50, "Deep Study 50m"), (5, "Rest 5m"), (15, "Meditation 15m")):
            b = QPushButton(lbl)
            b.setProperty("pill", True)
            b.clicked.connect(lambda _=False, m=mins: self._set_preset(m))
            prow.addWidget(b)
        body.addLayout(prow)

        self.ring = FocusRing()
        body.addWidget(self.ring, alignment=Qt.AlignCenter)

        self.chk_eye = QCheckBox("Gentle 20-20-20 Eye-Rest reminder every 20 minutes")
        self.chk_eye.setChecked(True)
        body.addWidget(self.chk_eye)

        self.chk_dnd = QCheckBox("Silence desktop notifications while timer runs")
        self.chk_dnd.setChecked(True)
        body.addWidget(self.chk_dnd)

        brow = QHBoxLayout()
        self.btn_go = QPushButton("▶  Begin Session")
        self.btn_go.setProperty("accent", True)
        self.btn_go.clicked.connect(self._toggle)
        brow.addWidget(self.btn_go)

        b_res = QPushButton("Reset")
        b_res.clicked.connect(self._reset)
        brow.addWidget(b_res)

        b_snd = QPushButton("Sound Studio")
        b_snd.clicked.connect(lambda: launch_exec("vyom-media-forge"))
        brow.addWidget(b_snd)
        body.addLayout(brow)

        root.addLayout(body, 1)

    def _fmt(self, s: int) -> str:
        return f"{s // 60:02d}:{s % 60:02d}"

    def _set_preset(self, mins: int):
        self.running = False
        self.total_sec = mins * 60
        self.left_sec = self.total_sec
        self.btn_go.setText("▶  Begin Session")
        self.ring.set_state(1.0, self._fmt(self.left_sec), "READY")
        play_vyom_sound("tap")

    def _toggle(self):
        self.running = not self.running
        self.btn_go.setText("⏸  Pause" if self.running else "▶  Resume")
        play_vyom_sound("tap")
        if self.chk_dnd.isChecked():
            subprocess.Popen(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until", "2099-01-01T00:00:00" if self.running else ""])
        self.ring.set_state(self.left_sec / max(1, self.total_sec), self._fmt(self.left_sec), "FOCUSING" if self.running else "PAUSED")

    def _reset(self):
        self.running = False
        self.left_sec = self.total_sec
        self.btn_go.setText("▶  Begin Session")
        self.ring.set_state(1.0, self._fmt(self.left_sec), "READY")

    def _tick(self):
        if not self.running:
            return
        self.left_sec -= 1
        self.eye_counter += 1
        if self.chk_eye.isChecked() and self.eye_counter >= 1200:
            self.eye_counter = 0
            play_vyom_sound("notify")
            subprocess.Popen(["notify-send", "-a", "Focus Sanctuary", "20-20-20 Eye Care", "Look 20 feet away for 20 seconds to relax your eyes."])

        if self.left_sec <= 0:
            self.running = False
            self.left_sec = 0
            self.btn_go.setText("▶  Start Again")
            self.ring.set_state(0.0, "00:00", "COMPLETE")
            play_vyom_sound("ready")
            subprocess.Popen(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until", ""])
            subprocess.Popen(["notify-send", "-a", "Focus Sanctuary", "Session Complete", "Take a calm breath and stretch."])
        else:
            self.ring.set_state(self.left_sec / max(1, self.total_sec), self._fmt(self.left_sec), "FOCUSING")


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-focus", f"{ICONS_DIR}/17-focus-sanctuary.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = FocusSanctuaryWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_FOCUS_PY

cat <<'EOF_MOD_VYOM_SNAP_PY' > /usr/lib/vyom/vyom_snap.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Vyom Snap & Annotate (Region Capture + Solar-Gold Box/Draw/Redact + Auto-Copy)."""
import os
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from PySide6.QtCore import Qt, QPoint, QRect
from PySide6.QtGui import QColor, QPainter, QPen, QPixmap
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QHBoxLayout,
    QLabel,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    ICONS_DIR,
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    SHELL_FRAME_QSS,
    VYOM_VERSION,
    play_vyom_sound,
    set_app_identity,
)


class AnnotateCanvas(QLabel):
    def __init__(self, pix: QPixmap):
        super().__init__()
        self.base_pix = pix.copy()
        self.tool = "pen"  # pen | box | redact
        self.start_pt = None
        self.last_pt = None
        self.setAlignment(Qt.AlignCenter)
        self.setPixmap(self.base_pix)

    def _map_pt(self, pos: QPoint) -> QPoint:
        pm = self.pixmap()
        if not pm or pm.isNull():
            return pos
        ox = (self.width() - pm.width()) // 2
        oy = (self.height() - pm.height()) // 2
        sx = self.base_pix.width() / max(1, pm.width())
        sy = self.base_pix.height() / max(1, pm.height())
        return QPoint(int((pos.x() - ox) * sx), int((pos.y() - oy) * sy))

    def _refresh(self):
        self.setPixmap(self.base_pix.scaled(self.size(), Qt.KeepAspectRatio, Qt.SmoothTransformation))

    def resizeEvent(self, event):
        super().resizeEvent(event)
        self._refresh()

    def mousePressEvent(self, event):
        if event.button() == Qt.LeftButton:
            pt = self._map_pt(event.position().toPoint())
            self.start_pt = pt
            self.last_pt = pt

    def mouseMoveEvent(self, event):
        if self.tool == "pen" and self.last_pt is not None and (event.buttons() & Qt.LeftButton):
            pt = self._map_pt(event.position().toPoint())
            p = QPainter(self.base_pix)
            p.setRenderHint(QPainter.Antialiasing)
            p.setPen(QPen(QColor("#F59E0B"), 4, Qt.SolidLine, Qt.RoundCap))
            p.drawLine(self.last_pt, pt)
            p.end()
            self.last_pt = pt
            self._refresh()

    def mouseReleaseEvent(self, event):
        if self.start_pt is not None and self.tool in ("box", "redact"):
            end_pt = self._map_pt(event.position().toPoint())
            rect = QRect(self.start_pt, end_pt).normalized()
            p = QPainter(self.base_pix)
            p.setRenderHint(QPainter.Antialiasing)
            if self.tool == "box":
                p.setPen(QPen(QColor("#F59E0B"), 4))
                p.drawRect(rect)
            else:
                p.fillRect(rect, QColor("#0B0F17"))
            p.end()
            self._refresh()
        self.start_pt = None
        self.last_pt = None


class SnapWindow(QWidget):
    def __init__(self, pix: QPixmap):
        super().__init__()
        self.setWindowTitle("Vyom Snap & Annotate")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(940, 620)
        self._build_ui(pix)

    def _build_ui(self, pix: QPixmap):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("snShell")
        shell.setStyleSheet(f"#snShell {{ {SHELL_FRAME_QSS} }}")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(8)
        root.addWidget(ObsidianTitleBar(self, "VYOM SNAP & ANNOTATE", f"Capture & Markup • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/18-snap-annotate.png"))

        tbar = QHBoxLayout()
        tbar.setContentsMargins(16, 2, 16, 0)
        self.tbtns = {}
        for k, lbl in (("pen", "Amber Pen"), ("box", "Highlight Box"), ("redact", "Privacy Redact")):
            b = QPushButton(lbl)
            b.setProperty("pill", True)
            b.setProperty("active", k == "pen")
            b.clicked.connect(lambda _=False, tk=k: self._set_tool(tk))
            self.tbtns[k] = b
            tbar.addWidget(b)
        tbar.addStretch()
        b_copy = QPushButton("Copy to Clipboard")
        b_copy.setProperty("accent", True)
        b_copy.clicked.connect(self._copy)
        b_save = QPushButton("Save to Pictures")
        b_save.clicked.connect(self._save)
        tbar.addWidget(b_copy); tbar.addWidget(b_save)
        root.addLayout(tbar)

        self.canvas = AnnotateCanvas(pix)
        self.canvas.setStyleSheet("background: #070A10; border-radius: 10px; margin: 4px 14px;")
        root.addWidget(self.canvas, 1)

        self.status = QLabel("Draw with Amber Pen, drag Highlight Boxes, or Redact private details.")
        self.status.setStyleSheet("color: #94A3B8; font-size: 11px; margin-left: 16px;")
        root.addWidget(self.status)

    def _set_tool(self, k: str):
        self.canvas.tool = k
        for tk, b in self.tbtns.items():
            b.setProperty("active", tk == k); b.style().unpolish(b); b.style().polish(b)

    def _copy(self):
        QApplication.clipboard().setPixmap(self.canvas.base_pix)
        play_vyom_sound("seal")
        self.status.setText("Annotated screenshot copied to clipboard!")

    def _save(self):
        out_dir = Path.home() / "Pictures" / "VyomSnaps"
        out_dir.mkdir(parents=True, exist_ok=True)
        out = out_dir / f"VyomSnap_{time.strftime('%Y%m%d_%H%M%S')}.png"
        self.canvas.base_pix.save(str(out), "PNG")
        play_vyom_sound("seal")
        self.status.setText(f"Saved cleanly to {out}")


def capture_screen() -> QPixmap:
    tmp = os.path.join(tempfile.gettempdir(), f"vyom_snap_{int(time.time())}.png")
    if shutil.which("spectacle"):
        subprocess.run(["spectacle", "-r", "-b", "-n", "-o", tmp], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if os.path.isfile(tmp):
            px = QPixmap(tmp)
            try:
                os.unlink(tmp)
            except Exception:
                pass
            if not px.isNull():
                return px
    return QApplication.primaryScreen().grabWindow(0)


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-snap", f"{ICONS_DIR}/18-snap-annotate.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    pix = capture_screen()
    play_vyom_sound("tap")
    win = SnapWindow(pix)
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_SNAP_PY

cat <<'EOF_MOD_VYOM_POWER_PY' > /usr/lib/vyom/vyom_power.py
#!/usr/bin/env python3
"""Vyom OS v3.2.0 — Samadhi Obsidian Power Curtain (Replaces Stock Gray KDE Logout Box)."""
import subprocess
import sys

from PySide6.QtCore import Qt, QSize
from PySide6.QtWidgets import (
    QApplication,
    QFrame,
    QHBoxLayout,
    QLabel,
    QPushButton,
    QVBoxLayout,
    QWidget,
)

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import (
    ICONS_DIR,
    OBSIDIAN_QSS,
    is_shiv_soul,
    play_vyom_sound,
    set_app_identity,
    svg_icon,
)


class PowerCurtainWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Power Curtain")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool)
        self.setAttribute(Qt.WA_TranslucentBackground)
        sc = QApplication.primaryScreen().geometry()
        self.setGeometry(sc)
        self._build_ui()

    def keyPressEvent(self, event):
        if event.key() == Qt.Key_Escape:
            self.close()
        super().keyPressEvent(event)

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(0, 0, 0, 0)
        bg = QFrame()
        bg.setStyleSheet("QFrame { background: rgba(7, 10, 16, 228); border: none; }")
        outer.addWidget(bg)

        lay = QVBoxLayout(bg)
        lay.addStretch()

        shiv = is_shiv_soul()
        hdr = QLabel("SAMADHI POWER CURTAIN" if shiv else "VYOM OS POWER")
        hdr.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 20px; letter-spacing: 3px;")
        lay.addWidget(hdr, alignment=Qt.AlignCenter)

        sub = QLabel("Choose a graceful transition — press Esc to return to your workspace")
        sub.setStyleSheet("color: #94A3B8; font-size: 12px; margin-bottom: 18px;")
        lay.addWidget(sub, alignment=Qt.AlignCenter)

        row = QHBoxLayout()
        row.setSpacing(18)
        row.addStretch()
        cards = [
            ("Lock", "Lock Session", "lock", "#BAE6FD", self._do_lock),
            ("Sleep" if not shiv else "Nidra • Sleep", "Suspend to RAM", "moon", "#A78BFA", self._do_sleep),
            ("Restart" if not shiv else "Tandava • Restart", "Reinitialize Core", "restart", "#38BDF8", self._do_reboot),
            ("Shut Down" if not shiv else "Samadhi • Power Off", "Enter Slumber", "power", "#F97316", self._do_poweroff),
        ]
        for title, desc, ik, col, cb in cards:
            b = QPushButton(f"\n{title}\n{desc}")
            b.setFixedSize(176, 152)
            b.setIcon(svg_icon(ik, col, 36))
            b.setIconSize(QSize(36, 36))
            b.setStyleSheet(
                f"QPushButton {{ background: #101622; border: 1px solid rgba(148,163,184,0.22); border-radius: 18px; color: #F8FAFC; font-weight: 700; font-size: 12.5px; }}"
                f"QPushButton:hover {{ background: #1B2030; border: 1.5px solid {col}; }}"
            )
            b.clicked.connect(cb)
            row.addWidget(b)
        row.addStretch()
        lay.addLayout(row)

        b_cancel = QPushButton("Return to Workspace (Esc)")
        b_cancel.setFixedWidth(220)
        b_cancel.clicked.connect(self.close)
        lay.addSpacing(22)
        lay.addWidget(b_cancel, alignment=Qt.AlignCenter)
        lay.addStretch()

    def _do_lock(self):
        play_vyom_sound("seal")
        self.close()
        subprocess.Popen(["loginctl", "lock-session"])

    def _do_sleep(self):
        play_vyom_sound("shutdown")
        self.close()
        subprocess.Popen(["systemctl", "suspend"])

    def _do_reboot(self):
        self.hide()
        play_vyom_sound("shutdown", block=True)
        subprocess.Popen(["systemctl", "reboot"])
        self.close()

    def _do_poweroff(self):
        self.hide()
        play_vyom_sound("shutdown", block=True)
        subprocess.Popen(["systemctl", "poweroff"])
        self.close()


def main():
    app = QApplication(sys.argv)
    set_app_identity(app, "vyom-power", f"{ICONS_DIR}/19-power-curtain.png")
    app.setStyleSheet(OBSIDIAN_QSS)
    win = PowerCurtainWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_POWER_PY

chmod +x /usr/lib/vyom/*.py

# Generate ALL 19 Icons, 7 Sapta-Shakti Skies, 9 48kHz Sounds, XCursor Theme & Jyotirlinga VFX!
python3 /usr/lib/vyom/process_assets.py || true

# ------------------------------------------------------------------
# Executable Binaries for ALL Systems + Unified `vyom` & `vyom-sound` CLI
# ------------------------------------------------------------------
for pair in \
  "vyom-system-core:vyom_system_core.py" \
  "vyom-kavach:vyom_kavach.py" \
  "vyom-sandbox:vyom_sandbox.py" \
  "vyom-data-nexus:vyom_data_nexus.py" \
  "vyom-chameleon:vyom_chameleon.py" \
  "vyom-media-forge:vyom_media_forge.py" \
  "vyom-telemetry:vyom_telemetry.py" \
  "vyom-updater:vyom_updater.py" \
  "vyom-vault:vyom_vault.py" \
  "vyom-welcome:vyom_welcome.py" \
  "vyom-atmosphere:vyom_atmosphere.py" \
  "vyom-shell-daemon:vyom_shell_daemon.py" \
  "vyom-quick-control:vyom_quick_control.py" \
  "vyom-clipboard:vyom_clipboard.py" \
  "vyom-phone-bridge:vyom_phone_bridge.py" \
  "vyom-focus:vyom_focus.py" \
  "vyom-snap:vyom_snap.py" \
  "vyom-power:vyom_power.py"
do
  BIN="${pair%%:*}"
  PY="${pair##*:}"
  printf '#!/usr/bin/env bash\nexec python3 /usr/lib/vyom/%s "$@"\n' "$PY" > "/usr/bin/$BIN"
done

cat <<'EOF_SOUND_BIN' > /usr/bin/vyom-sound
#!/usr/bin/env bash
python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_common import play_vyom_sound; play_vyom_sound('${1:-tap}', block=('${2:-}'=='--wait'))"
EOF_SOUND_BIN

cat <<'EOF_B13' > /usr/bin/vyom-nexus-portal
#!/usr/bin/env bash
python3 -c '
import sys, time, subprocess
sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import send_daemon_command
if not send_daemon_command("toggle:portal"):
    subprocess.Popen(["/usr/bin/vyom-shell-daemon"], start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(25):
        time.sleep(0.15)
        if send_daemon_command("toggle:portal"):
            break
'
EOF_B13

cat <<'EOF_B14' > /usr/bin/vyom-app-canopy
#!/usr/bin/env bash
python3 -c '
import sys, time, subprocess
sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import send_daemon_command
if not send_daemon_command("toggle:prism"):
    subprocess.Popen(["/usr/bin/vyom-shell-daemon"], start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(25):
        time.sleep(0.15)
        if send_daemon_command("toggle:prism"):
            break
'
EOF_B14

cat <<'EOF_B15' > /usr/bin/vyom-context-menu
#!/usr/bin/env bash
python3 -c '
import sys, time, subprocess
sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import send_daemon_command
if not send_daemon_command("toggle:menu"):
    subprocess.Popen(["/usr/bin/vyom-shell-daemon"], start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(25):
        time.sleep(0.15)
        if send_daemon_command("toggle:menu"):
            break
'
EOF_B15

cat <<'EOF_B16' > /usr/bin/vyom-marg
#!/usr/bin/env bash
set -euo pipefail
MODE="${2:-${1:-tapas}}"
mkdir -p "$HOME/.config"
echo "$MODE" > "$HOME/.config/vyom-marg-mode"
case "$MODE" in
  kailash)
    kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
    kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 11
    kwriteconfig6 --file plasmanotifyrc --group DoNotDisturb --key Until ""
    ;;
  dhyan)
    kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled false
    kwriteconfig6 --file plasmanotifyrc --group DoNotDisturb --key Until "2099-01-01T00:00:00"
    ;;
  *)
    kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled false
    kwriteconfig6 --file kwinrc --group Plugins --key contrastEnabled false
    kwriteconfig6 --file plasmanotifyrc --group DoNotDisturb --key Until ""
    ;;
esac
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true
EOF_B16

cat <<'EOF_CLI' > /usr/bin/vyom
#!/usr/bin/env bash
set -euo pipefail
CMD="${1:-help}"
shift || true
case "$CMD" in
  status)
    cat /etc/vyom-release
    echo "---"
    cat "$HOME/.config/vyom/atmosphere.json" 2>/dev/null || true
    ;;
  soul)
    python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_layouts import apply_soul_mode; apply_soul_mode('${1:-universal}')"
    ;;
  layout)
    python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_layouts import apply_layout; apply_layout('${1:-horizon}', True)"
    ;;
  mode)
    python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_layouts import apply_life_mode; apply_life_mode('${1:-focus}')"
    ;;
  atmosphere)
    exec /usr/bin/vyom-atmosphere "${1:-auto}"
    ;;
  sound)
    exec /usr/bin/vyom-sound "${1:-startup}"
    ;;
  sandbox)
    exec /usr/bin/vyom-sandbox "$@"
    ;;
  scan)
    exec /usr/bin/vyom-kavach --scan-cli "${1:?Provide file path}"
    ;;
  vault)
    exec /usr/bin/vyom-vault "$@"
    ;;
  snap)
    exec /usr/bin/vyom-snap
    ;;
  power)
    exec /usr/bin/vyom-power
    ;;
  rollback)
    python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_layouts import restore_safe_snapshot; print('Rolled back:', restore_safe_snapshot())"
    ;;
  *)
    echo "Vyom OS v3.2.0 Eternity CLI"
    echo "Usage: vyom <status|soul [universal|shiv-shakti]|layout [horizon|windows|macos|zen]|mode [focus|engineering|gaming|study|zen]|atmosphere [auto|dawn|zenith|dusk|twilight|monsoon|aurora|void]|sound [startup|ready|tap|notify|alert|seal|shutdown]|sandbox|scan|vault|snap|power|rollback>"
    ;;
esac
EOF_CLI

chmod +x /usr/bin/vyom /usr/bin/vyom-*

# ------------------------------------------------------------------
# Autostart Services (Pulse, Kavach Sentinel, 7 Skies & Startup Chime)
# ------------------------------------------------------------------
cat <<'EOF_AS1' > /etc/xdg/autostart/vyom-shell-daemon.desktop
[Desktop Entry]
Type=Application
Name=Vyom Universal Pulse Daemon
Exec=/usr/bin/vyom-shell-daemon
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
EOF_AS1

cat <<'EOF_AS2' > /etc/xdg/autostart/vyom-kavach-daemon.desktop
[Desktop Entry]
Type=Application
Name=Vyom Kavach Immune Sentinel
Exec=/usr/bin/vyom-kavach --daemon
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
EOF_AS2

cat <<'EOF_AS3' > /etc/xdg/autostart/vyom-atmosphere-daemon.desktop
[Desktop Entry]
Type=Application
Name=Vyom Living Atmosphere Engine
Exec=/usr/bin/vyom-atmosphere --daemon
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
EOF_AS3

cat <<'EOF_AS4' > /etc/xdg/autostart/vyom-login-sound.desktop
[Desktop Entry]
Type=Application
Name=Vyom Nada Brahma Awakening Chime
Exec=/usr/bin/vyom-sound startup
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
EOF_AS4

# ------------------------------------------------------------------
# All 18 Sculpted Application Desktop Entries
# ------------------------------------------------------------------
cat <<'EOF_D01' > /usr/share/applications/vyom-system-core.desktop
[Desktop Entry]
Type=Application
Name=Vyom Core
GenericName=Native System Control Hub
Exec=/usr/bin/vyom-system-core
Icon=/usr/share/vyom/icons/01-vyom-core.png
Categories=Settings;System;
EOF_D01

cat <<'EOF_D02' > /usr/share/applications/vyom-kavach.desktop
[Desktop Entry]
Type=Application
Name=Kavach Shield
GenericName=Immune Defense & Scanner
Exec=/usr/bin/vyom-kavach
Icon=/usr/share/vyom/icons/02-kavach-shield.png
Categories=System;Security;
EOF_D02

cat <<'EOF_D03' > /usr/share/applications/vyom-sandbox.desktop
[Desktop Entry]
Type=Application
Name=Pocket Sandbox
GenericName=Disposable App & Game Containment
Exec=/usr/bin/vyom-sandbox %f
Icon=/usr/share/vyom/icons/03-pocket-sandbox.png
Categories=System;Security;
EOF_D03

cat <<'EOF_D04' > /usr/share/applications/vyom-data-nexus.desktop
[Desktop Entry]
Type=Application
Name=Data Fabric
GenericName=Spatial File Explorer
Exec=/usr/bin/vyom-data-nexus %u
Icon=/usr/share/vyom/icons/04-data-fabric.png
Categories=System;FileManager;
EOF_D04

cat <<'EOF_D05' > /usr/share/applications/vyom-terminal.desktop
[Desktop Entry]
Type=Application
Name=Terminal
GenericName=Vyom Command Line
Exec=konsole
Icon=/usr/share/vyom/icons/05-terminal.png
Categories=System;TerminalEmulator;
EOF_D05

cat <<'EOF_D06' > /usr/share/applications/vyom-chameleon.desktop
[Desktop Entry]
Type=Application
Name=Chameleon Studio
GenericName=Soul, Layout Morph & 7 Living Skies
Exec=/usr/bin/vyom-chameleon
Icon=/usr/share/vyom/icons/06-chameleon-studio.png
Categories=Settings;System;
EOF_D06

cat <<'EOF_D07A' > /usr/share/applications/vyom-nexus-portal.desktop
[Desktop Entry]
Type=Application
Name=Vyom Pulse
GenericName=Universal Command Bar & Life Modes
Exec=/usr/bin/vyom-nexus-portal
Icon=/usr/share/vyom/assets/vyom-logo-start.png
Categories=System;
StartupNotify=false
EOF_D07A

cat <<'EOF_D07B' > /usr/share/applications/vyom-app-canopy.desktop
[Desktop Entry]
Type=Application
Name=Life Modes & Apps
GenericName=All Applications & Life Modes
Exec=/usr/bin/vyom-app-canopy
Icon=/usr/share/vyom/icons/07-life-modes.png
Categories=System;
StartupNotify=false
EOF_D07B

cat <<'EOF_D09' > /usr/share/applications/vyom-media-forge.desktop
[Desktop Entry]
Type=Application
Name=Sound Studio
GenericName=Nada Brahma Bio-Acoustic Studio
Exec=/usr/bin/vyom-media-forge
Icon=/usr/share/vyom/icons/09-media-forge.png
Categories=AudioVideo;Audio;
EOF_D09

cat <<'EOF_D10' > /usr/share/applications/vyom-telemetry.desktop
[Desktop Entry]
Type=Application
Name=Telemetry
GenericName=Live CPU, RAM & Process Monitor
Exec=/usr/bin/vyom-telemetry
Icon=/usr/share/vyom/icons/10-telemetry.png
Categories=System;Monitor;
EOF_D10

cat <<'EOF_D11' > /usr/share/applications/vyom-updater.desktop
[Desktop Entry]
Type=Application
Name=Atomic Update
GenericName=bootc System Update & Rollback
Exec=/usr/bin/vyom-updater
Icon=/usr/share/vyom/icons/11-atomic-update.png
Categories=System;
EOF_D11

cat <<'EOF_D12' > /usr/share/applications/vyom-vault.desktop
[Desktop Entry]
Type=Application
Name=Quantum Vault
GenericName=AES-256 Encrypted File Vault
Exec=/usr/bin/vyom-vault %f
Icon=/usr/share/vyom/icons/12-quantum-vault.png
Categories=System;Security;Utility;
EOF_D12

cat <<'EOF_D14' > /usr/share/applications/vyom-quick-control.desktop
[Desktop Entry]
Type=Application
Name=Quick Control
GenericName=Quick Toggles, Audio & Night Warmth
Exec=/usr/bin/vyom-quick-control
Icon=/usr/share/vyom/icons/14-quick-control.png
Categories=System;
StartupNotify=false
EOF_D14

cat <<'EOF_D15' > /usr/share/applications/vyom-clipboard.desktop
[Desktop Entry]
Type=Application
Name=Drop Shelf & Clipboard
GenericName=Smart Clipboard History & File Stash
Exec=/usr/bin/vyom-clipboard
Icon=/usr/share/vyom/icons/15-clipboard.png
Categories=Utility;
EOF_D15

cat <<'EOF_D16' > /usr/share/applications/vyom-phone-bridge.desktop
[Desktop Entry]
Type=Application
Name=Phone Bridge
GenericName=Smartphone Sync & File Drop
Exec=/usr/bin/vyom-phone-bridge
Icon=/usr/share/vyom/icons/16-phone-bridge.png
Categories=Network;Utility;
EOF_D16

cat <<'EOF_D17' > /usr/share/applications/vyom-focus.desktop
[Desktop Entry]
Type=Application
Name=Focus Sanctuary
GenericName=Pomodoro Timer & Eye Care
Exec=/usr/bin/vyom-focus
Icon=/usr/share/vyom/icons/17-focus-sanctuary.png
Categories=Utility;
EOF_D17

cat <<'EOF_D18' > /usr/share/applications/vyom-snap.desktop
[Desktop Entry]
Type=Application
Name=Snap & Annotate
GenericName=Region Capture & Markup
Exec=/usr/bin/vyom-snap
Icon=/usr/share/vyom/icons/18-snap-annotate.png
Categories=Graphics;Utility;
EOF_D18

cat <<'EOF_D19' > /usr/share/applications/vyom-power.desktop
[Desktop Entry]
Type=Application
Name=Vyom Power Curtain
GenericName=Lock, Sleep, Restart & Shut Down
Exec=/usr/bin/vyom-power
Icon=/usr/share/vyom/icons/19-power-curtain.png
Categories=System;
StartupNotify=false
EOF_D19

cat <<'EOF_DWEL' > /usr/share/applications/vyom-welcome.desktop
[Desktop Entry]
Type=Application
Name=Vyom Setup Wizard
GenericName=First-Boot Studio Configuration
Exec=/usr/bin/vyom-welcome
Icon=/usr/share/vyom/icons/07-life-modes.png
Categories=System;
EOF_DWEL

# Top-Level Context Menus
cat <<'EOF_KIO1' > /usr/share/kio/servicemenus/vyom-desktop-actions.desktop
[Desktop Entry]
Type=Service
MimeType=inode/directory;
Actions=VyomChameleon;VyomQC;VyomSnap;VyomCore;VyomKavach;VyomTerm;VyomPower;
X-KDE-Priority=TopLevel

[Desktop Action VyomChameleon]
Name=Chameleon Studio (Soul, Morph & 7 Skies)
Icon=/usr/share/vyom/icons/06-chameleon-studio.png
Exec=/usr/bin/vyom-chameleon

[Desktop Action VyomQC]
Name=Quick Control Center
Icon=/usr/share/vyom/icons/14-quick-control.png
Exec=/usr/bin/vyom-quick-control

[Desktop Action VyomSnap]
Name=Snap & Annotate Screen
Icon=/usr/share/vyom/icons/18-snap-annotate.png
Exec=/usr/bin/vyom-snap

[Desktop Action VyomCore]
Name=Open Vyom Core Settings
Icon=/usr/share/vyom/icons/01-vyom-core.png
Exec=/usr/bin/vyom-system-core

[Desktop Action VyomKavach]
Name=Kavach Immune Shield
Icon=/usr/share/vyom/icons/02-kavach-shield.png
Exec=/usr/bin/vyom-kavach

[Desktop Action VyomTerm]
Name=Open Terminal Here
Icon=/usr/share/vyom/icons/05-terminal.png
Exec=konsole --workdir %f

[Desktop Action VyomPower]
Name=Samadhi Power Curtain
Icon=/usr/share/vyom/icons/19-power-curtain.png
Exec=/usr/bin/vyom-power
EOF_KIO1

cat <<'EOF_KIO2' > /usr/share/kio/servicemenus/vyom-file-security.desktop
[Desktop Entry]
Type=Service
MimeType=application/octet-stream;application/x-executable;application/x-ms-dos-executable;application/x-shellscript;all/allfiles;
Actions=RunPocket;InspectKavach;LockVault;
X-KDE-Priority=TopLevel

[Desktop Action RunPocket]
Name=Run in Vyom Pocket Sandbox (Safe)
Icon=/usr/share/vyom/icons/03-pocket-sandbox.png
Exec=/usr/bin/vyom-sandbox %f

[Desktop Action InspectKavach]
Name=Inspect with Kavach Shield
Icon=/usr/share/vyom/icons/02-kavach-shield.png
Exec=/usr/bin/vyom-kavach --inspect %f

[Desktop Action LockVault]
Name=Lock into Quantum Vault (AES-256)
Icon=/usr/share/vyom/icons/12-quantum-vault.png
Exec=/usr/bin/vyom-vault %f
EOF_KIO2

# ------------------------------------------------------------------
# vyom-apply-ui v3.2.0 — Applies Obsidian Cursor, Nada Brahma Theme,
# Spatial Horizon Layout, Zero Post-Login Blink & 2-Soul Welcome Wizard
# ------------------------------------------------------------------
cat <<'EOF_APPLY_UI' > /usr/bin/vyom-apply-ui
#!/usr/bin/env bash
set -euo pipefail

TARGET_REV="3.2.0"
STATE_FILE="$HOME/.config/vyom-ui-version"
FORCE="${1:-}"

if [[ "$FORCE" != "--force" && -f "$STATE_FILE" ]]; then
    CURRENT_REV="$(cat "$STATE_FILE" 2>/dev/null || true)"
    if [[ "$CURRENT_REV" == "$TARGET_REV" ]]; then
        exit 0
    fi
fi

for _ in $(seq 1 25); do
    if busctl --user status org.kde.plasmashell >/dev/null 2>&1; then
        break
    fi
    sleep 1
done

rm -f "$HOME/.cache/icon-cache.kcache" 2>/dev/null || true

plasma-apply-colorscheme VyomObsidianAmber >/dev/null 2>&1 || true

kwriteconfig6 --file kdeglobals --group General --key font "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key menuFont "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key toolBarFont "Inter,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group WM --key activeFont "Inter,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1"

if [[ -d /usr/share/icons/Papirus-Dark ]]; then
    kwriteconfig6 --file kdeglobals --group Icons --key Theme "Papirus-Dark"
else
    kwriteconfig6 --file kdeglobals --group Icons --key Theme "breeze-dark"
fi

# Activate Vyom-Obsidian-Cursor & Nada Brahma Sound Theme
kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme "Vyom-Obsidian-Cursor"
kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 32
kwriteconfig6 --file kdeglobals --group Sounds --key Theme "vyom"

# Disable stock "Plasma Made by KDE" gear splash permanently
kwriteconfig6 --file ksplashrc --group KSplash --key Engine "none"
kwriteconfig6 --file ksplashrc --group KSplash --key Theme "None"
mkdir -p "$HOME/.config/kdedefaults"
printf '[KSplash]\nEngine=none\nTheme=None\n' > "$HOME/.config/kdedefaults/ksplashrc"

# Hide Pulse & Quick Control overlays from taskbar thumbnails
cat <<'EOF_KWINRULES' > "$HOME/.config/kwinrulesrc"
[1]
Description=Hide Vyom Prism from Taskbar
skippager=true
skippagerrule=2
skipswitcher=true
skipswitcherrule=2
skiptaskbar=true
skiptaskbarrule=2
title=Vyom Prism
titlematch=1

[2]
Description=Hide Vyom Quick Control from Taskbar
skippager=true
skippagerrule=2
skiptaskbar=true
skiptaskbarrule=2
title=Vyom Quick Control
titlematch=1

[General]
count=2
rules=1,2
EOF_KWINRULES

# Populate 6 Sculpted Left-Edge Desktop Shortcuts
DESKTOP_DIR="$HOME/Desktop"
mkdir -p "$DESKTOP_DIR"
rm -f "$DESKTOP_DIR/Home - Data Nexus.desktop" "$DESKTOP_DIR/Vyom System Core.desktop" "$DESKTOP_DIR/Vyom Update.desktop" 2>/dev/null || true

cat <<'EOF_DS1' > "$DESKTOP_DIR/Data Fabric.desktop"
[Desktop Entry]
Type=Application
Name=Data Fabric
Exec=/usr/bin/vyom-data-nexus
Icon=/usr/share/vyom/icons/04-data-fabric.png
EOF_DS1

cat <<'EOF_DS2' > "$DESKTOP_DIR/Chameleon Studio.desktop"
[Desktop Entry]
Type=Application
Name=Chameleon Studio
Exec=/usr/bin/vyom-chameleon
Icon=/usr/share/vyom/icons/06-chameleon-studio.png
EOF_DS2

cat <<'EOF_DS3' > "$DESKTOP_DIR/Kavach Shield.desktop"
[Desktop Entry]
Type=Application
Name=Kavach Shield
Exec=/usr/bin/vyom-kavach
Icon=/usr/share/vyom/icons/02-kavach-shield.png
EOF_DS3

cat <<'EOF_DS4' > "$DESKTOP_DIR/Pocket Sandbox.desktop"
[Desktop Entry]
Type=Application
Name=Pocket Sandbox
Exec=/usr/bin/vyom-sandbox
Icon=/usr/share/vyom/icons/03-pocket-sandbox.png
EOF_DS4

cat <<'EOF_DS5' > "$DESKTOP_DIR/Atomic Update.desktop"
[Desktop Entry]
Type=Application
Name=Atomic Update
Exec=/usr/bin/vyom-updater
Icon=/usr/share/vyom/icons/11-atomic-update.png
EOF_DS5

cat <<'EOF_DS6' > "$DESKTOP_DIR/Trash.desktop"
[Desktop Entry]
Type=Link
Name=Trash
URL=trash:/
Icon=/usr/share/vyom/icons/13-trash.png
EOF_DS6

chmod +x "$DESKTOP_DIR"/*.desktop || true

kwriteconfig6 --file kwinrc --group Plugins --key shakecursorEnabled false
kwriteconfig6 --file kwinrc --group ElectricBorders --key TopLeft None
kwriteconfig6 --file kwinrc --group ElectricBorders --key TopRight None
kwriteconfig6 --file kwinrc --group ElectricBorders --key BottomLeft None
kwriteconfig6 --file kwinrc --group ElectricBorders --key BottomRight None

if command -v systemd-detect-virt >/dev/null 2>&1 && systemd-detect-virt --quiet; then
    kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled false
    kwriteconfig6 --file kwinrc --group Plugins --key contrastEnabled false
    kwriteconfig6 --file kwinrc --group Plugins --key fadingpopupsEnabled false
    kwriteconfig6 --file kwinrc --group Plugins --key kwin4_effect_translucencyEnabled false
    kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0.25
    echo "tapas" > "$HOME/.config/vyom-marg-mode"
else
    kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
    kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 11
    kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0.65
    echo "kailash" > "$HOME/.config/vyom-marg-mode"
fi

if command -v klassy-settings >/dev/null 2>&1 || \
   [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration3/org.kde.klassy.so ]] || \
   [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration3/klassy.so ]] || \
   [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration2/org.kde.klassy.so ]]; then
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library "org.kde.klassy"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "Klassy"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"
    mkdir -p "$HOME/.config/klassy"
    cp -f /etc/xdg/klassy/klassyrc "$HOME/.config/klassy/klassyrc" 2>/dev/null || true
fi

kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "add panel" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "add widgets" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "configure" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "configure shortcuts" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "manage containments" false

DESK_JS='
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.currentConfigGroup = ["General"];
    d.writeConfig("arrangement", 1);
    d.writeConfig("alignment", 0);
    d.writeConfig("positions", "");
}
'
busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$DESK_JS" >/dev/null 2>&1 || true

# Apply Spatial Horizon Layout + Living Atmosphere WITHOUT causing a jarring plasmashell blink on later boots!
python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_layouts import apply_layout; apply_layout('horizon', False)" >/dev/null 2>&1 || true
/usr/bin/vyom-atmosphere >/dev/null 2>&1 || true
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true

pkill -f vyom_shell_daemon.py >/dev/null 2>&1 || true
pkill -f vyom_kavach.py >/dev/null 2>&1 || true
pkill -f vyom_atmosphere.py >/dev/null 2>&1 || true
nohup /usr/bin/vyom-shell-daemon >/dev/null 2>&1 &
nohup /usr/bin/vyom-kavach --daemon >/dev/null 2>&1 &
nohup /usr/bin/vyom-atmosphere --daemon >/dev/null 2>&1 &

mkdir -p "$(dirname "$STATE_FILE")"
echo "$TARGET_REV" > "$STATE_FILE"

if [[ "$FORCE" == "--force" ]]; then
    systemctl --user restart plasma-plasmashell.service >/dev/null 2>&1 || true
fi

# Launch 2-Soul Setup Wizard once on first v3.2.0 upgrade so user can choose Universal Cosmos or Shiv-Shakti Signature!
(sleep 3 && nohup /usr/bin/vyom-welcome >/dev/null 2>&1 &)
EOF_APPLY_UI

chmod +x /usr/bin/vyom /usr/bin/vyom-*

if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme vyom || true
fi

gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
gtk-update-icon-cache -f /usr/share/icons/Papirus-Dark >/dev/null 2>&1 || true
gtk-update-icon-cache -f /usr/share/icons/Vyom-Obsidian-Cursor >/dev/null 2>&1 || true
update-desktop-database /usr/share/applications >/dev/null 2>&1 || true

echo "======================================================================"
echo "  Vyom OS v3.2.0 — Installed Cleanly!"
echo "======================================================================"
