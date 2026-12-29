#!/usr/bin/env bash
set -euo pipefail

echo "==================================================================="
echo "  Vyom OS v3.0.0 — ETERNITY EDITION Complete Installer"
echo "  All 4 Pillars • All 12 Real Functional Systems • Zero Gimmicks"
echo "==================================================================="

mkdir -p /usr/lib/vyom /usr/share/vyom/assets /usr/share/vyom/icons /usr/share/vyom/atmosphere
mkdir -p /usr/share/applications /usr/share/plymouth/themes/vyom /usr/share/sddm/themes/vyom-obsidian
mkdir -p /usr/share/kio/servicemenus /etc/plymouth /etc/sddm.conf.d /etc/xdg/klassy /etc/xdg/autostart /etc/sysctl.d

# ------------------------------------------------------------------
# LAYER 0: Invisible Atomic Bedrock (Branding, ZRAM Tuning, No KDE Splash)
# ------------------------------------------------------------------
cat <<'EOF_RELEASE' > /etc/vyom-release
VYOM_NAME="Vyom OS"
VYOM_VERSION="3.0.0"
VYOM_CODENAME="Eternity Edition"
VYOM_UI_REVISION="2026.12.29-v300"
EOF_RELEASE

cat <<'EOF_ABOUT' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/vyom/assets/vyom-logo.png
Website=https://github.com/shiv1008/vyom-os
Variant=Eternity Edition (v3.0.0)
EOF_ABOUT

# ZRAM & VFS kernel tuning for instant responsiveness on 8GB-16GB systems
cat <<'EOF_SYSCTL' > /etc/sysctl.d/99-vyom-eternity.conf
vm.swappiness = 150
vm.page-cluster = 0
vm.vfs_cache_pressure = 50
EOF_SYSCTL

# Disable stock "Plasma Made by KDE" post-login loading splash system-wide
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
# Dynamic Auto-Centered 3-Mode 3D VFX Plymouth Splash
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
Description=Vyom OS v3.0.0 Eternity Dynamic Auto-Centered 3D VFX Splash
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/vyom
ScriptFile=/usr/share/plymouth/themes/vyom/vyom.script
EOF_PLYMOUTH

cat <<'EOF_PLYMOUTH_SCRIPT' > /usr/share/plymouth/themes/vyom/vyom.script
Window.SetBackgroundTopColor(0.0, 0.0, 0.0);
Window.SetBackgroundBottomColor(0.0, 0.0, 0.0);

mode = Plymouth.GetMode();
if (mode == "reboot") {
    flare_img = Image("flare_reboot.png");
    ring_inner_base = Image("ring_reboot.png");
    ring_outer_base = Image("ring_outer.png");
    ember_img = Image("ember_reboot.png");
    bar_fg_img = Image("bar_fg_reboot.png");
    sub_img = Image("txt_reboot.png");
} else if (mode == "shutdown") {
    flare_img = Image("flare_shutdown.png");
    ring_inner_base = Image("ring_shutdown.png");
    ring_outer_base = Image("ring_outer.png");
    ember_img = Image("ember_shutdown.png");
    bar_fg_img = Image("bar_fg_shutdown.png");
    sub_img = Image("txt_shutdown.png");
} else {
    flare_img = Image("flare.png");
    ring_inner_base = Image("ring_inner.png");
    ring_outer_base = Image("ring_outer.png");
    ember_img = Image("ember.png");
    bar_fg_img = Image("bar_fg_boot.png");
    if (mode == "updates") sub_img = Image("txt_updates.png");
    else sub_img = Image("txt_boot.png");
}

hero_img = Image("hero.png");
bar_bg_img = Image("bar_bg.png");

flare_sp = Sprite(flare_img); flare_sp.SetZ(2);
ring_outer_sp = Sprite(ring_outer_base); ring_outer_sp.SetZ(4);
ring_inner_sp = Sprite(ring_inner_base); ring_inner_sp.SetZ(6);
hero_sp = Sprite(hero_img); hero_sp.SetZ(12);
bar_bg_sp = Sprite(bar_bg_img); bar_bg_sp.SetZ(20);
bar_fg_sp = Sprite(bar_fg_img); bar_fg_sp.SetZ(21);
sub_sp = Sprite(sub_img); sub_sp.SetZ(22);

ember_count = 14;
for (i = 0; i < ember_count; i++) {
    e[i].sp = Sprite(ember_img);
    e[i].dx = -340 + ((i * 197) % 680);
    e[i].dy = -200 + ((i * 131) % 400);
    e[i].speed = 0.8 + ((i % 4) * 0.4);
    e[i].phase = i * 0.65;
    e[i].sp.SetZ(15);
}

last_w = -1; last_h = -1;
cx = Window.GetWidth() / 2; cy = Window.GetHeight() / 2;

fun relayout() {
    cur_w = Window.GetWidth(); cur_h = Window.GetHeight();
    if (cur_w != last_w || cur_h != last_h) {
        last_w = cur_w; last_h = cur_h;
        cx = Window.GetX() + (cur_w / 2);
        cy = Window.GetY() + (cur_h / 2);
        flare_sp.SetX(cx - flare_img.GetWidth() / 2);
        flare_sp.SetY(cy - flare_img.GetHeight() / 2 - 20);
        hero_sp.SetX(cx - hero_img.GetWidth() / 2);
        hero_sp.SetY(cy - hero_img.GetHeight() / 2 - 12);
        bar_y = cy + 238;
        if (bar_y > cur_h - 68) bar_y = cur_h - 68;
        bar_bg_sp.SetX(cx - bar_bg_img.GetWidth() / 2);
        bar_bg_sp.SetY(bar_y);
        bar_fg_sp.SetY(bar_y);
        sub_sp.SetX(cx - sub_img.GetWidth() / 2);
        sub_sp.SetY(bar_y + 14);
    }
}
relayout();

t = 0; angle_outer = 0; angle_inner = 0; intro = 0.0;

fun refresh_callback() {
    relayout();
    t += 0.06;
    if (mode == "shutdown") {
        angle_outer -= 0.012; angle_inner += 0.020;
        if (intro < 1.0) intro += 0.028;
        hero_alpha = 1.0 - (0.38 * intro);
        flare_alpha = 0.80 - (0.55 * intro);
    } else if (mode == "reboot") {
        angle_outer += 0.032; angle_inner -= 0.048;
        if (intro < 1.0) intro += 0.06;
        hero_alpha = intro;
        flare_alpha = 0.55 + 0.40 * Math.Sin(t * 2.8);
    } else {
        angle_outer += 0.016; angle_inner -= 0.026;
        if (intro < 1.0) intro += 0.04;
        hero_alpha = intro;
        flare_alpha = intro * (0.60 + 0.30 * Math.Sin(t * 1.4));
    }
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
            if (e[i].dy > 220) e[i].dy = -210;
        } else {
            e[i].dy -= e[i].speed;
            if (e[i].dy < -220) e[i].dy = 210;
        }
        e[i].sp.SetX(cx + e[i].dx + 14 * Math.Sin(t + e[i].phase));
        e[i].sp.SetY(cy + e[i].dy);
        e[i].sp.SetOpacity(hero_alpha * (0.35 + 0.55 * Math.Abs(Math.Sin(t + e[i].phase))));
    }
    span = bar_bg_img.GetWidth() - bar_fg_img.GetWidth();
    glide = 0.5 + 0.5 * Math.Sin(t * (mode == "reboot" ? 2.4 : 1.5));
    bar_fg_sp.SetX(cx - bar_bg_img.GetWidth() / 2 + glide * span);
    bar_bg_sp.SetOpacity(hero_alpha * 0.85);
    bar_fg_sp.SetOpacity(hero_alpha);
    sub_sp.SetOpacity(hero_alpha * 0.95);
}
Plymouth.SetRefreshFunction(refresh_callback);

msg_sp = Sprite(); msg_sp.SetZ(25);
fun message_callback(text) {
    mi = Image.Text(text, 0.85, 0.75, 0.52);
    msg_sp.SetImage(mi);
    msg_sp.SetX(cx - mi.GetWidth() / 2);
    msg_sp.SetY(cy + 292);
}
Plymouth.SetMessageFunction(message_callback);
EOF_PLYMOUTH_SCRIPT

# ------------------------------------------------------------------
# Pure Qt6 SDDM Login Screen (zz-vyom.conf sorts after kde_settings.conf!)
# ------------------------------------------------------------------
rm -f /etc/sddm.conf.d/99-vyom.conf 2>/dev/null || true
cat <<'EOF_SDDM_CONF' > /etc/sddm.conf.d/zz-vyom.conf
[Theme]
Current=vyom-obsidian
CursorTheme=breeze_cursors
EOF_SDDM_CONF

cat <<'EOF_SDDM_META' > /usr/share/sddm/themes/vyom-obsidian/metadata.desktop
[SddmGreeterTheme]
Name=Vyom Obsidian Glass
Description=Vyom OS v3.0.0 Eternity Edition Pure Qt6 Login
Author=Vyom OS
Version=3.0.0
MainScript=Main.qml
ConfigFile=theme.conf
QtVersion=6
EOF_SDDM_META

cat <<'EOF_SDDM_TCONF' > /usr/share/sddm/themes/vyom-obsidian/theme.conf
[General]
background=/usr/share/vyom/atmosphere/midnight.png
EOF_SDDM_TCONF

cat <<'EOF_SDDM_QML' > /usr/share/sddm/themes/vyom-obsidian/Main.qml
import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0B0E14"

    property string currentUser: (userModel && userModel.lastUser && userModel.lastUser.length > 0) ? userModel.lastUser : "shiv"
    property int sessionIndex: (sessionModel && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0

    Image {
        anchors.fill: parent
        source: "/usr/share/vyom/atmosphere/midnight.png"
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#780B0E14" }
            GradientStop { position: 0.52; color: "#280B0E14" }
            GradientStop { position: 1.0; color: "#B20B0E14" }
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
        width: 360; height: 330; radius: 24
        color: "#DC0E1420"; border.color: "#F59E0B"; border.width: 1.5
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 80

        Column {
            anchors.fill: parent; anchors.margins: 24; spacing: 13
            Image {
                width: 68; height: 68
                anchors.horizontalCenter: parent.horizontalCenter
                source: "/usr/share/sddm/themes/vyom-obsidian/vyom-logo.png"
                fillMode: Image.PreserveAspectFit
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "VYOM OS • ETERNITY"
                color: "#FBBF24"; font.pixelSize: 12; font.bold: true; font.letterSpacing: 3
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.currentUser
                color: "#F8FAFC"; font.pixelSize: 22; font.bold: true
            }
            Rectangle {
                width: parent.width; height: 44; radius: 22
                color: "#F0161F30"
                border.color: passField.activeFocus ? "#FBBF24" : "#475569"; border.width: 1.5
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
"""Vyom OS v3.0.0 Eternity Edition — Asset, 12-Icon Suite, Living Atmosphere & 3D VFX Generator."""
import math
import os
from collections import deque
import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

ASSETS_DIR = "/usr/share/vyom/assets"
ICONS_DIR = "/usr/share/vyom/icons"
ATMO_DIR = "/usr/share/vyom/atmosphere"
PLYMOUTH_DIR = "/usr/share/plymouth/themes/vyom"
BASE_WP = "/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"

for d in (ASSETS_DIR, ICONS_DIR, ATMO_DIR, PLYMOUTH_DIR):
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


def save_emblem_targets(full_rgba, start_rgba):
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
    im = Image.new("RGBA", (720, 44), (0, 0, 0, 0))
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
    d.text((360 - tw // 2, 22 - th // 2), text, font=fnt, fill=(*color_rgb, 255))
    im.save(out_path, "PNG", optimize=True)


def build_plymouth_vfx_layers(full_rgba, hero_src):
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
        if full_rgba is not None:
            hero_rgba.alpha_composite(full_rgba.resize((330, 330), Image.Resampling.LANCZOS), (460 - 165, 52))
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
    if full_rgba is not None:
        full_rgba.resize((340, 340), Image.Resampling.LANCZOS).save(os.path.join(PLYMOUTH_DIR, "logo.png"), "PNG", optimize=True)

    _make_ring(440, 196, 174, (245, 158, 11, 130), (254, 240, 138, 230), (15, 135, 255), step=5).save(os.path.join(PLYMOUTH_DIR, "ring_inner.png"), "PNG", optimize=True)
    _make_ring(540, 250, 232, (245, 158, 11, 85), (251, 191, 36, 185), (0, 90, 180, 270), step=10).save(os.path.join(PLYMOUTH_DIR, "ring_outer.png"), "PNG", optimize=True)
    _make_radial_flare(500, (255, 186, 62), 145.0, 2.5).save(os.path.join(PLYMOUTH_DIR, "flare.png"), "PNG", optimize=True)
    _make_radial_flare(18, (255, 215, 115), 240.0, 1.8).save(os.path.join(PLYMOUTH_DIR, "ember.png"), "PNG", optimize=True)

    _make_ring(440, 196, 174, (56, 189, 248, 150), (125, 211, 252, 235), (0, 120, 240), step=6).save(os.path.join(PLYMOUTH_DIR, "ring_reboot.png"), "PNG", optimize=True)
    _make_radial_flare(500, (56, 189, 248), 135.0, 2.4).save(os.path.join(PLYMOUTH_DIR, "flare_reboot.png"), "PNG", optimize=True)
    _make_radial_flare(18, (125, 211, 252), 240.0, 1.8).save(os.path.join(PLYMOUTH_DIR, "ember_reboot.png"), "PNG", optimize=True)

    _make_ring(440, 196, 174, (234, 88, 12, 130), (249, 115, 22, 210), (45, 165, 285), step=8).save(os.path.join(PLYMOUTH_DIR, "ring_shutdown.png"), "PNG", optimize=True)
    _make_radial_flare(500, (220, 68, 38), 145.0, 2.6).save(os.path.join(PLYMOUTH_DIR, "flare_shutdown.png"), "PNG", optimize=True)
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
    _render_status_banner("REINITIALIZING VYOM CORE  •  RESTARTING", (125, 211, 252), os.path.join(PLYMOUTH_DIR, "txt_reboot.png"))
    _render_status_banner("ENTERING SLUMBER  •  SHUTTING DOWN", (251, 146, 60), os.path.join(PLYMOUTH_DIR, "txt_shutdown.png"))
    _render_status_banner("APPLYING ATOMIC VYOM SYSTEM UPDATE", (251, 191, 36), os.path.join(PLYMOUTH_DIR, "txt_updates.png"))


def _icon_base():
    """Machined Brushed-Titanium & Deep Obsidian Squircle (matches 32629.png Material System)."""
    S = 256
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Outer metallic titanium rim
    d.rounded_rectangle((12, 12, S - 12, S - 12), radius=54, fill=(65, 76, 94, 255), outline=(148, 163, 184, 240), width=4)
    # Recessed bevel ring
    d.rounded_rectangle((20, 20, S - 20, S - 20), radius=46, fill=(13, 18, 28, 255), outline=(38, 49, 68, 255), width=3)
    # Subtle inner radial dawn glow
    glow = _make_radial_flare(190, (245, 158, 11), 46.0, 2.2)
    im.alpha_composite(glow, (33, 33))
    return im, ImageDraw.Draw(im)


def generate_12_eternity_icons(full_rgba=None):
    """Generates ALL 12 sculpted machined-titanium & amber icons from the Eternity Spec Sheet."""
    AMBER = (245, 158, 11, 255)
    GOLD = (253, 224, 130, 255)
    SLATE = (203, 213, 225, 255)
    DARK = (13, 18, 28, 255)
    EMERALD = (16, 185, 129, 255)

    def save_icon(name, im, extra_asset_name=None):
        im.save(os.path.join(ICONS_DIR, f"{name}.png"), "PNG", optimize=True)
        if extra_asset_name:
            im.save(os.path.join(ASSETS_DIR, extra_asset_name), "PNG", optimize=True)

    # 01. VYOM CORE (V + Trishul inside titanium squircle)
    im, d = _icon_base()
    if full_rgba is not None:
        im.alpha_composite(full_rgba.resize((172, 172), Image.Resampling.LANCZOS), (42, 42))
    else:
        d.polygon([(70, 74), (128, 186), (186, 74), (166, 74), (128, 148), (90, 74)], fill=SLATE, outline=GOLD)
        d.line([(128, 60), (128, 170)], fill=AMBER, width=10)
        d.arc((92, 62, 164, 128), 0, 180, fill=GOLD, width=8)
    save_icon("01-vyom-core", im, "vyom-system-core.png")

    # 02. KAVACH SHIELD (Double-layered hexagonal amber immune shield)
    im, d = _icon_base()
    outer_sh = [(128, 48), (192, 74), (184, 156), (128, 208), (72, 156), (64, 74)]
    inner_sh = [(128, 72), (170, 90), (164, 146), (128, 182), (92, 146), (86, 90)]
    d.polygon(outer_sh, fill=(38, 28, 16, 255), outline=GOLD, width=7)
    d.polygon(inner_sh, fill=AMBER, outline=GOLD, width=4)
    d.ellipse((114, 108, 142, 136), fill=DARK)
    save_icon("02-kavach-shield", im, "vyom-kavach.png")

    # 03. POCKET SANDBOX (Isometric containment cube + glowing amber core)
    im, d = _icon_base()
    cx, cy, R = 128, 128, 66
    pts = [(cx + R * math.cos(math.radians(a)), cy + R * math.sin(math.radians(a))) for a in (-90, -30, 30, 90, 150, 210)]
    d.polygon(pts, fill=(24, 34, 48, 220), outline=SLATE, width=6)
    for idx in (1, 3, 5):
        d.line([(cx, cy), pts[idx]], fill=SLATE, width=5)
    core = [(cx + 28 * math.cos(math.radians(a)), cy + 28 * math.sin(math.radians(a))) for a in (-90, -30, 30, 90, 150, 210)]
    d.polygon(core, fill=AMBER, outline=GOLD, width=4)
    save_icon("03-pocket-sandbox", im, "vyom-sandbox.png")

    # 04. DATA FABRIC (Connected semantic node graph)
    im, d = _icon_base()
    ring_pts = [(128 + 56 * math.cos(math.radians(a)), 128 + 56 * math.sin(math.radians(a))) for a in range(0, 360, 60)]
    for i in range(6):
        d.line([ring_pts[i], ring_pts[(i + 1) % 6]], fill=AMBER, width=5)
        d.line([(128, 128), ring_pts[i]], fill=GOLD, width=4)
    for px, py in ring_pts:
        d.ellipse((px - 10, py - 10, px + 10, py + 10), fill=GOLD, outline=DARK, width=2)
    d.ellipse((114, 114, 142, 142), fill=AMBER, outline=GOLD, width=4)
    save_icon("04-data-fabric", im, "vyom-data-nexus.png")

    # 05. TERMINAL (Crisp amber chevron + underscore)
    im, d = _icon_base()
    d.line([(72, 92), (118, 128), (72, 164)], fill=GOLD, width=16, joint="curve")
    d.line([(128, 164), (186, 164)], fill=AMBER, width=14)
    save_icon("05-terminal", im, "vyom-terminal.png")

    # 06. CHAMELEON STUDIO (Morphing faceted glass prism)
    im, d = _icon_base()
    d.polygon([(128, 56), (194, 178), (62, 178)], fill=(30, 41, 59, 255), outline=SLATE, width=6)
    d.polygon([(128, 56), (194, 178), (128, 142)], fill=AMBER, outline=GOLD, width=4)
    d.polygon([(128, 142), (194, 178), (62, 178)], fill=(217, 119, 6, 220), outline=GOLD, width=3)
    save_icon("06-chameleon-studio", im, "vyom-chameleon.png")

    # 07. LIFE MODES (Concentric orbital rings + luminous nodes)
    im, d = _icon_base()
    for r, col, w in ((66, SLATE, 4), (44, AMBER, 5), (20, GOLD, 4)):
        d.ellipse((128 - r, 128 - r, 128 + r, 128 + r), outline=col, width=w)
    d.ellipse((118, 118, 138, 138), fill=GOLD)
    for ang, r in ((30, 66), (155, 44), (285, 66)):
        nx, ny = 128 + r * math.cos(math.radians(ang)), 128 + r * math.sin(math.radians(ang))
        d.ellipse((nx - 8, ny - 8, nx + 8, ny + 8), fill=AMBER, outline=GOLD, width=2)
    save_icon("07-life-modes", im, "vyom-app-canopy.png")

    # 08. BROWSER (Celestial compass rose)
    im, d = _icon_base()
    d.ellipse((62, 62, 194, 194), outline=SLATE, width=6)
    d.polygon([(128, 54), (144, 128), (128, 202), (112, 128)], fill=SLATE)
    d.polygon([(54, 128), (128, 112), (202, 128), (128, 144)], fill=SLATE)
    d.polygon([(176, 80), (140, 140), (80, 176), (116, 116)], fill=AMBER, outline=GOLD, width=3)
    d.ellipse((118, 118, 138, 138), fill=DARK, outline=GOLD, width=3)
    save_icon("08-browser", im, "vyom-browser.png")

    # 09. MEDIA FORGE (Acoustic waveform bars)
    im, d = _icon_base()
    heights = (26, 56, 88, 126, 72, 142, 92, 54, 30)
    for i, hh in enumerate(heights):
        x = 64 + i * 16
        d.rounded_rectangle((x - 4, 128 - hh // 2, x + 4, 128 + hh // 2), radius=4, fill=GOLD if hh > 85 else AMBER)
    save_icon("09-media-forge", im, "vyom-media-forge.png")

    # 10. TELEMETRY (Pulse horizon ECG trace)
    im, d = _icon_base()
    for gx in range(56, 201, 36):
        d.line([(gx, 60), (gx, 196)], fill=(38, 49, 68, 150), width=2)
    for gy in range(60, 201, 34):
        d.line([(56, gy), (200, gy)], fill=(38, 49, 68, 150), width=2)
    pts = [(54, 138), (88, 138), (104, 114), (118, 162), (134, 72), (150, 156), (166, 126), (202, 126)]
    d.line(pts, fill=GOLD, width=9, joint="curve")
    save_icon("10-telemetry", im, "vyom-telemetry.png")

    # 11. ATOMIC UPDATE (Double-ring refresh emblem)
    im, d = _icon_base()
    d.arc((64, 64, 192, 192), 20, 165, fill=GOLD, width=14)
    d.arc((64, 64, 192, 192), 200, 345, fill=AMBER, width=14)
    d.polygon([(190, 96), (164, 72), (202, 64)], fill=GOLD)
    d.polygon([(66, 160), (92, 184), (54, 192)], fill=AMBER)
    save_icon("11-atomic-update", im, "vyom-updater.png")

    # 12. QUANTUM VAULT (Encrypted crystal padlock)
    im, d = _icon_base()
    d.arc((88, 56, 168, 136), 180, 360, fill=SLATE, width=14)
    d.line([(88, 96), (88, 122)], fill=SLATE, width=14)
    d.line([(168, 96), (168, 122)], fill=SLATE, width=14)
    d.rounded_rectangle((70, 114, 186, 198), radius=22, fill=(36, 26, 14, 255), outline=GOLD, width=7)
    d.ellipse((116, 136, 140, 160), fill=AMBER)
    d.polygon([(122, 154), (134, 154), (138, 180), (118, 180)], fill=GOLD)
    save_icon("12-quantum-vault", im, "vyom-vault.png")

    # Bonus Trash icon matching machined titanium style
    im, d = _icon_base()
    d.rounded_rectangle((78, 84, 178, 100), radius=6, fill=SLATE)
    d.rounded_rectangle((108, 66, 148, 84), radius=6, fill=AMBER)
    d.polygon([(86, 106), (170, 106), (160, 192), (96, 192)], fill=(51, 65, 85, 255), outline=SLATE, width=4)
    for lx in (110, 128, 146):
        d.line([(lx, 120), (lx, 178)], fill=DARK, width=6)
    save_icon("13-trash", im, "vyom-trash.png")


def build_living_atmosphere_wallpapers():
    """Generates 5 time-of-day & weather atmospheric wallpapers (Dawn, Midday, Dusk, Midnight, Rain)."""
    W, H = 1920, 1080
    if os.path.isfile(BASE_WP):
        base = Image.open(BASE_WP).convert("RGB").resize((W, H), Image.Resampling.LANCZOS)
    else:
        # Procedural Himalayan twilight ridge fallback
        yy, xx = np.mgrid[0:H, 0:W]
        sky = np.zeros((H, W, 3), dtype=np.float32)
        t = yy / float(H)
        sky[:, :, 0] = 12 + 34 * t
        sky[:, :, 1] = 18 + 38 * t
        sky[:, :, 2] = 32 + 44 * t
        ridge = (H * 0.56) + 95 * np.sin(xx / 230.0) + 48 * np.cos(xx / 95.0)
        mask = yy > ridge
        sky[mask] = [14, 19, 28]
        base = Image.fromarray(np.clip(sky, 0, 255).astype(np.uint8), "RGB")

    def tint(im, r_mul, g_mul, b_mul, bright=1.0, sat=1.0):
        arr = np.array(im, dtype=np.float32)
        arr[:, :, 0] *= r_mul
        arr[:, :, 1] *= g_mul
        arr[:, :, 2] *= b_mul
        out = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB")
        if bright != 1.0:
            out = ImageEnhance.Brightness(out).enhance(bright)
        if sat != 1.0:
            out = ImageEnhance.Color(out).enhance(sat)
        return out

    # 1. Dawn (Warm golden-copper horizon)
    dawn = tint(base, 1.12, 1.02, 0.88, bright=1.05, sat=1.10).convert("RGBA")
    glow = _make_radial_flare(900, (255, 170, 90), 80.0, 2.2)
    dawn.alpha_composite(glow, (W - 760, 120))
    dawn.convert("RGB").save(os.path.join(ATMO_DIR, "dawn.png"), "PNG", optimize=True)

    # 2. Midday (Crisp clear alpine daylight)
    midday = tint(base, 0.96, 1.02, 1.10, bright=1.12, sat=1.05)
    midday.save(os.path.join(ATMO_DIR, "midday.png"), "PNG", optimize=True)

    # 3. Dusk (Deep violet-amber twilight)
    dusk = tint(base, 1.08, 0.86, 1.04, bright=0.86, sat=1.15)
    dusk.save(os.path.join(ATMO_DIR, "dusk.png"), "PNG", optimize=True)

    # 4. Midnight (Deep obsidian starry sky + delicate golden-white meteor streak)
    mid = tint(base, 0.72, 0.76, 0.92, bright=0.64, sat=0.85).convert("RGBA")
    md = ImageDraw.Draw(mid)
    rng = np.random.default_rng(1008)
    for _ in range(110):
        sx, sy = int(rng.integers(20, W - 20)), int(rng.integers(15, int(H * 0.42)))
        al = int(rng.integers(90, 230))
        md.ellipse((sx, sy, sx + 2, sy + 2), fill=(245, 248, 255, al))
    # Subtle rare meteor streak
    for step in range(90):
        frac = step / 90.0
        mx = int(760 + frac * 310)
        my = int(110 + frac * 120)
        al = int(220 * (frac ** 1.8))
        r = 1 if frac < 0.85 else 2
        md.ellipse((mx - r, my - r, mx + r, my + r), fill=(255, 232, 175, al))
    mid.convert("RGB").save(os.path.join(ATMO_DIR, "midnight.png"), "PNG", optimize=True)

    # 5. Rain Mist (Moody slate blue + subtle diagonal rain streaks & soft mist)
    rain = tint(base, 0.78, 0.88, 1.04, bright=0.76, sat=0.72).convert("RGBA")
    rd = ImageDraw.Draw(rain)
    for _ in range(210):
        rx, ry = int(rng.integers(0, W)), int(rng.integers(0, H))
        ln = int(rng.integers(28, 72))
        al = int(rng.integers(22, 58))
        rd.line([(rx, ry), (rx - ln // 3, ry + ln)], fill=(210, 228, 245, al), width=1)
    rain.convert("RGB").save(os.path.join(ATMO_DIR, "rain.png"), "PNG", optimize=True)


emb_src = next((p for p in EMBLEM_CANDIDATES if os.path.isfile(p)), None)
hero_src = next((p for p in HERO_CANDIDATES if os.path.isfile(p)), None)

full_img = None
if emb_src:
    full_img, start_img = process_square_emblem(emb_src)
    save_emblem_targets(full_img, start_img)
    print(f"[Vyom Assets] Processed square emblem: {emb_src}")

build_plymouth_vfx_layers(full_img, hero_src)
generate_12_eternity_icons(full_img)
build_living_atmosphere_wallpapers()
print("[Vyom v3.0.0] Generated 12 Eternity icons, 5 Living Atmosphere wallpapers, and 3-Mode Plymouth VFX.")

EOF_MOD_PROCESS_ASSETS_PY

cat <<'EOF_MOD_VYOM_COMMON_PY' > /usr/lib/vyom/vyom_common.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 Eternity Edition — Shared Core Library, Material QSS, Telemetry & Helpers."""
import configparser
import getpass
import json
import os
import shlex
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

VYOM_VERSION = "3.0.0"
VYOM_CODENAME = "Eternity Edition"
LOGO_PATH = "/usr/share/vyom/assets/vyom-logo.png"
START_LOGO_PATH = "/usr/share/vyom/assets/vyom-logo-start.png"
ICONS_DIR = "/usr/share/vyom/icons"
ATMO_DIR = "/usr/share/vyom/atmosphere"
WALLPAPER_PATH = "/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"
SOCK_PATH = f"/tmp/vyom-shell-{os.getuid()}.sock"

STATE_DIR = Path.home() / ".config" / "vyom"
STATE_DIR.mkdir(parents=True, exist_ok=True)
SETTINGS_FILE = STATE_DIR / "ui_settings.json"
ATMO_STATE_FILE = STATE_DIR / "atmosphere.json"
TAGS_FILE = STATE_DIR / "data_nexus_tags.json"
TRUST_FILE = STATE_DIR / "kavach_trusted.json"
MARG_FILE = Path.home() / ".config" / "vyom-marg-mode"
QUARANTINE_DIR = Path.home() / ".local" / "share" / "vyom" / "quarantine"
VAULT_DIR = Path.home() / ".local" / "share" / "vyom" / "vault"
SNAPSHOT_DIR = Path.home() / ".local" / "share" / "vyom" / "layout_snapshots"
for _d in (QUARANTINE_DIR, VAULT_DIR, SNAPSHOT_DIR):
    _d.mkdir(parents=True, exist_ok=True)

DEFAULT_UI_SETTINGS = {
    "layout": "horizon",         # horizon | windows | macos | zen
    "life_mode": "focus",        # focus | engineering | gaming | study | zen
    "atmosphere_mode": "auto",   # auto | dawn | midday | dusk | midnight | rain
    "weather_sync": True,
    "kavach_watch": True,
    "marg_mode": "tapas",
    "icon_theme": "Papirus-Dark",
    "accent": "#F59E0B",
    "glass_opacity": 82,
    "corner_radius": 14,
    "anim_speed": 0.25,
    "night_warmth": 4500,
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
    "pulse": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/></svg>',
    "music": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/></svg>',
    "display": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg>',
    "sparkles": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M12 3l2 6 6 2-6 2-2 6-2-6-6-2 6-2 2-6z"/></svg>',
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


OBSIDIAN_QSS = """
QWidget {
    color: #F8FAFC;
    font-family: "Inter", "Noto Sans", "Segoe UI", sans-serif;
    font-size: 12.5px;
}
QScrollArea { background: transparent; border: none; }
QScrollBar:vertical { background: #0D121B; width: 7px; border-radius: 3px; }
QScrollBar::handle:vertical { background: rgba(245, 158, 11, 0.48); min-height: 28px; border-radius: 3px; }
QScrollBar::handle:vertical:hover { background: #F59E0B; }
QScrollBar::add-line:vertical, QScrollBar::sub-line:vertical,
QScrollBar::add-line:horizontal, QScrollBar::sub-line:horizontal { height: 0px; width: 0px; }
QLineEdit {
    background: #101622;
    border: 1.5px solid rgba(245, 158, 11, 0.42);
    border-radius: 16px;
    padding: 7px 14px;
    color: #F8FAFC;
    selection-background-color: #F59E0B;
    selection-color: #0B0E14;
}
QLineEdit:focus { border: 1.5px solid #FBBF24; background: #141C2B; }
QPushButton {
    background: #141B29;
    border: 1px solid #263145;
    border-radius: 10px;
    padding: 7px 12px;
    color: #E2E8F0;
}
QPushButton:hover { background: #251F14; border: 1px solid #F59E0B; color: #FFFFFF; }
QPushButton:pressed { background: #3B2B12; }
QPushButton[accent="true"] {
    background: qlineargradient(x1:0, y1:0, x2:1, y2:0, stop:0 #F59E0B, stop:1 #D97706);
    border: 1px solid #FCD34D;
    color: #0B0E14;
    font-weight: 700;
}
QPushButton[accent="true"]:hover { background: #FBBF24; }
QPushButton[danger="true"] {
    background: #2A1418;
    border: 1px solid #EF4444;
    color: #FCA5A5;
    font-weight: 600;
}
QPushButton[danger="true"]:hover { background: #DC2626; color: #FFFFFF; }
QPushButton[pill="true"] {
    border-radius: 14px;
    padding: 5px 13px;
    font-weight: 600;
    background: #141B29;
    border: 1px solid #273247;
    color: #CBD5E1;
}
QPushButton[pill="true"][active="true"] {
    background: rgba(245, 158, 11, 0.22);
    border: 1.5px solid #F59E0B;
    color: #FCD34D;
}
QSlider::groove:horizontal { height: 5px; background: #253045; border-radius: 3px; }
QSlider::sub-page:horizontal { background: #F59E0B; border-radius: 3px; }
QSlider::handle:horizontal { background: #FBBF24; border: 2px solid #0B0E14; width: 15px; height: 15px; margin: -5px 0; border-radius: 8px; }
QComboBox { background: #131A26; border: 1px solid #29354B; border-radius: 10px; padding: 5px 10px; color: #F8FAFC; }
QComboBox QAbstractItemView { background: #121824; border: 1px solid #F59E0B; selection-background-color: #F59E0B; selection-color: #0B0E14; }
QPlainTextEdit { background: #090C12; border: 1px solid #242F44; border-radius: 10px; color: #CBD5E1; font-family: monospace; font-size: 11px; padding: 8px; }
QTreeWidget { background: transparent; border: none; outline: none; color: #E2E8F0; }
QTreeWidget::item { padding: 7px 6px; border-radius: 8px; }
QTreeWidget::item:hover { background: #1C2333; }
QTreeWidget::item:selected { background: #2D2212; color: #FCD34D; }
QHeaderView::section { background: #121824; color: #94A3B8; border: none; border-bottom: 1px solid #263145; padding: 6px 8px; font-weight: 700; font-size: 11px; }
QCheckBox { spacing: 8px; color: #E2E8F0; }
"""


class ObsidianTitleBar(QFrame):
    def __init__(self, parent_win: QWidget, title: str, subtitle: str = "", icon_path: str = None, extra_widget: QWidget = None):
        super().__init__(parent_win)
        self.parent_win = parent_win
        self._drag_pos = None
        self.setFixedHeight(52)
        self.setStyleSheet("QFrame { background: transparent; border: none; border-bottom: 1px solid #232D40; }")

        lay = QHBoxLayout(self)
        lay.setContentsMargins(15, 5, 10, 5)
        lay.setSpacing(10)

        logo = QLabel()
        logo.setStyleSheet("border: none; background: transparent;")
        ip = icon_path if (icon_path and os.path.isfile(icon_path)) else LOGO_PATH
        if os.path.isfile(ip):
            logo.setPixmap(QPixmap(ip).scaled(32, 32, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        lay.addWidget(logo)

        t_lbl = QLabel(title)
        t_lbl.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 15px; letter-spacing: 0.8px; border: none;")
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
    return {
        "cpu": cpu, "ram": ram, "temp": temp,
        "disk_used_gb": disk_used_gb, "disk_total_gb": disk_total_gb, "disk_pct": disk_pct,
        "cpu_model": cpu_model, "ram_total_gb": ram_total_gb,
        "marg_mode": load_ui_settings().get("marg_mode", "tapas").upper(),
        "life_mode": load_ui_settings().get("life_mode", "focus").upper(),
    }


def _map_vyom_category(cats: str, name: str) -> str:
    cl = (cats + " " + name).lower()
    if any(k in cl for k in ("audio", "video", "music", "photo", "player", "media")):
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
"""Vyom OS v3.0.0 — Pillar 1: Living Atmosphere Engine.
Dynamically shifts desktop atmosphere across Dawn / Midday / Dusk / Midnight / Rain Mist
using local astronomical time + optional lightweight live weather (with offline fallback)."""
import datetime
import json
import os
import subprocess
import sys
import time
import urllib.request

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import ATMO_DIR, ATMO_STATE_FILE, WALLPAPER_PATH, load_ui_settings, save_ui_settings


def fetch_weather_summary() -> tuple:
    """Returns (condition_text, temp_text, is_rainy) with fast 3s timeout & offline fallback."""
    try:
        req = urllib.request.Request("https://wttr.in/?format=%C|%t", headers={"User-Agent": "VyomOS/3.0"})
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
    hour = datetime.datetime.now().hour
    cond, temp, is_rain = fetch_weather_summary() if weather_sync else ("Local Solar Cycle", "—", False)

    if mode != "auto" and mode in ("dawn", "midday", "dusk", "midnight", "rain"):
        chosen = mode
    else:
        if is_rain:
            chosen = "rain"
        elif 5 <= hour < 10:
            chosen = "dawn"
        elif 10 <= hour < 17:
            chosen = "midday"
        elif 17 <= hour < 21:
            chosen = "dusk"
        else:
            chosen = "midnight"

    wp = os.path.join(ATMO_DIR, f"{chosen}.png")
    if not os.path.isfile(wp):
        wp = WALLPAPER_PATH

    return {
        "active": chosen,
        "mode": mode,
        "wallpaper": wp,
        "weather_condition": cond,
        "temperature": temp,
        "updated_at": datetime.datetime.now().strftime("%H:%M"),
    }


def apply_atmosphere(mode_override: str = None) -> dict:
    s = load_ui_settings()
    if mode_override:
        s["atmosphere_mode"] = mode_override
        save_ui_settings(s)
    state = pick_atmosphere(s.get("atmosphere_mode", "auto"), bool(s.get("weather_sync", True)))
    try:
        ATMO_STATE_FILE.write_text(json.dumps(state, indent=2))
    except Exception:
        pass
    wp = state["wallpaper"]
    subprocess.Popen(["plasma-apply-wallpaperimage", wp], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    # Keep lock screen synchronized with the living sky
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
        time.sleep(900)  # Re-evaluate every 15 minutes (0% idle CPU!)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--daemon":
        run_daemon()
    elif len(sys.argv) > 1 and sys.argv[1] in ("auto", "dawn", "midday", "dusk", "midnight", "rain"):
        st = apply_atmosphere(sys.argv[1])
        print(json.dumps(st, indent=2))
    else:
        st = apply_atmosphere()
        print(json.dumps(st, indent=2))

EOF_MOD_VYOM_ATMOSPHERE_PY

cat <<'EOF_MOD_VYOM_LAYOUTS_PY' > /usr/lib/vyom/vyom_layouts.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 — Pillar 2 & 3 Core Engine:
- One-Click Live Layout Morphing (Spatial Horizon | Windows Classic | macOS Studio | Zen Minimal)
- Safe Pre-Change Snapshots & 1-Click Rollback (never breaks your desktop)
- 5 Real Life-Mode Workspaces (Focus | Engineering | Gaming | Study | Zen)
- Natural-Language Mood & Layout Parser"""
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, "/usr/lib/vyom")
from vyom_common import SNAPSHOT_DIR, load_ui_settings, save_ui_settings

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

// Spatial Horizon: Ultra-slim centered obsidian-amber ribbon + minimal right whisper pill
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

// Windows Classic Pro: Full-width bottom taskbar, left start, right tray & clock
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

// macOS Studio Bar: Slim top global menu/status bar + floating bottom dock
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

// Zen Minimal: Auto-hide ultra-clean floating pill — pure distraction-free canvas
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

var clk = pill.addWidget("org.kde.plasma.digitalclock");
clk.currentConfigGroup = ["Appearance"];
clk.writeConfig("showDate", false);
""",
}


def save_safe_snapshot():
    """Back up Plasma, KWin, Klassy, and Vyom settings before any morph for guaranteed 1-Click Rollback."""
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
    """1-Click Safe Rollback to previous working layout & visual state."""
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
        subprocess.Popen(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.Popen(["systemctl", "--user", "restart", "plasma-plasmashell.service"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return restored


def apply_layout(layout_name: str, take_snapshot: bool = True):
    layout = layout_name if layout_name in LAYOUT_SCRIPTS else "horizon"
    if take_snapshot:
        save_safe_snapshot()

    s = load_ui_settings()
    s["layout"] = layout
    save_ui_settings(s)

    # Sync window button side & Klassy style to match chosen paradigm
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


def apply_life_mode(mode_name: str):
    """Pillar 3: Switch Life Mode — coordinates power profile, DND, animations, blur, and atmosphere."""
    m = mode_name.lower()
    if m not in ("focus", "engineering", "gaming", "study", "zen"):
        m = "focus"

    s = load_ui_settings()
    s["life_mode"] = m

    profiles = {
        "focus":       {"power": "balanced",    "dnd": True,  "blur": False, "anim": "0.25", "marg": "dhyan",   "atmo": None},
        "engineering": {"power": "performance", "dnd": False, "blur": False, "anim": "0.20", "marg": "tapas",   "atmo": None},
        "gaming":      {"power": "performance", "dnd": True,  "blur": False, "anim": "0.0",  "marg": "tapas",   "atmo": "midnight"},
        "study":       {"power": "power-saver", "dnd": True,  "blur": False, "anim": "0.35", "marg": "dhyan",   "atmo": "dawn"},
        "zen":         {"power": "power-saver", "dnd": True,  "blur": True,  "anim": "0.65", "marg": "kailash", "atmo": "rain"},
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
    subprocess.Popen(["notify-send", "-a", "Vyom OS", f"Life Mode: {m.capitalize()}", f"Power: {p['power']} • DND: {'On' if p['dnd'] else 'Off'}"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def parse_natural_mood(prompt: str) -> dict:
    """Offline natural-language Chameleon mood parser — instant, zero cloud dependency!"""
    q = prompt.lower()
    out = {}
    if any(k in q for k in ("macos", "mac", "apple", "top bar", "kyoto")):
        out["layout"] = "macos"
    elif any(k in q for k in ("windows", "classic", "taskbar", "pro", "work")):
        out["layout"] = "windows"
    elif any(k in q for k in ("zen", "minimal", "hide", "clean", "distraction")):
        out["layout"] = "zen"
    elif any(k in q for k in ("horizon", "vyom", "pill", "floating")):
        out["layout"] = "horizon"

    if any(k in q for k in ("rain", "rainy", "storm", "kyoto", "mist")):
        out["atmosphere_mode"] = "rain"
    elif any(k in q for k in ("dawn", "morning", "sunrise", "warm", "gold")):
        out["atmosphere_mode"] = "dawn"
    elif any(k in q for k in ("midday", "day", "bright", "clear", "noon")):
        out["atmosphere_mode"] = "midday"
    elif any(k in q for k in ("dusk", "sunset", "evening", "twilight")):
        out["atmosphere_mode"] = "dusk"
    elif any(k in q for k in ("midnight", "night", "stars", "meteor", "oled", "dark")):
        out["atmosphere_mode"] = "midnight"
    elif "auto" in q:
        out["atmosphere_mode"] = "auto"

    if any(k in q for k in ("gaming", "fast", "speed", "fps")):
        out["life_mode"] = "gaming"
        out["glass_opacity"] = 92
    elif any(k in q for k in ("focus", "calm", "quiet", "study")):
        out["life_mode"] = "focus"
        out["glass_opacity"] = 84
    elif any(k in q for k in ("code", "dev", "engineer")):
        out["life_mode"] = "engineering"

    if any(k in q for k in ("sharp", "square")):
        out["corner_radius"] = 4
    elif any(k in q for k in ("round", "pill", "soft", "liquid")):
        out["corner_radius"] = 20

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

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("kShell")
        shell.setStyleSheet("#kShell { background: #0B0F17; border: 1.5px solid #F59E0B; border-radius: 18px; }")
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
        shell.setStyleSheet("#khub { background: #0B0F17; border: 1.5px solid #D97706; border-radius: 18px; }")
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
from vyom_common import ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VYOM_VERSION, svg_icon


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
        shell.setStyleSheet("#sbShell { background: #0B0F17; border: 1.5px solid #D97706; border-radius: 18px; }")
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
from vyom_common import ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VAULT_DIR, VYOM_VERSION, svg_icon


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
        shell.setStyleSheet("#vShell { background: #0B0F17; border: 1.5px solid #D97706; border-radius: 18px; }")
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
    app.setStyleSheet(OBSIDIAN_QSS)
    win = QuantumVaultWindow(sys.argv[1] if len(sys.argv) > 1 else None)
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_VAULT_PY

cat <<'EOF_MOD_VYOM_MEDIA_FORGE_PY' > /usr/lib/vyom/vyom_media_forge.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 — 09 • Media Forge.
- Real-time procedural bio-acoustic soundscape synthesizer using NumPy + PipeWire (pw-play / aplay):
    * Himalayan Wind   * Soft Rain on Glass   * 432 Hz Focus Drone   * Deep Brown Noise
- Live system media controller (playerctl Play/Pause/Prev/Next) + Master Volume (wpctl)."""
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
from vyom_common import ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VYOM_VERSION


class BioAcousticEngine:
    """Streams lightweight real-time procedural ambient audio directly to PipeWire."""

    def __init__(self):
        self.running = False
        self.proc = None
        self.thread = None
        self.gains = {"wind": 0.45, "rain": 0.35, "drone": 0.25, "brown": 0.0}

    def start(self):
        if self.running:
            return
        player = shutil.which("pw-play") or shutil.which("aplay")
        if not player:
            return
        cmd = [player, "--raw", "--rate=22050", "--channels=1", "--format=s16", "-"] if "pw-play" in player else [player, "-f", "S16_LE", "-r", "22050", "-c", "1", "-"]
        self.proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.running = True
        self.thread = threading.Thread(target=self._stream, daemon=True)
        self.thread.start()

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
        sr = 22050
        n = 4096
        phase = 0.0
        brown_state = 0.0
        rng = np.random.default_rng()
        while self.running and self.proc and self.proc.poll() is None:
            t = (np.arange(n) + phase) / sr
            phase += n
            white = rng.uniform(-1.0, 1.0, n).astype(np.float32)

            # Brown noise (cumulative smoothed walk)
            br = np.cumsum(white * 0.04) + brown_state
            br = np.clip(br - np.mean(br), -0.8, 0.8)
            brown_state = float(br[-1]) * 0.9

            # Himalayan wind (slowly modulated filtered noise)
            lfo = 0.55 + 0.45 * np.sin(2.0 * math.pi * 0.14 * t)
            wind = br * lfo * 0.85

            # Soft rain on glass (high-frequency sparkle + gentle hiss)
            drops = (rng.random(n) > 0.996).astype(np.float32) * rng.uniform(-0.7, 0.7, n)
            rain = (white * 0.22 + drops * 0.55)

            # 432 Hz subtle harmonic focus drone
            drone = 0.22 * np.sin(2.0 * math.pi * 216.0 * t) + 0.14 * np.sin(2.0 * math.pi * 432.0 * t)

            mix = (
                self.gains["wind"] * wind
                + self.gains["rain"] * rain
                + self.gains["drone"] * drone
                + self.gains["brown"] * br
            )
            pcm = np.clip(mix * 16000.0, -32767, 32767).astype(np.int16).tobytes()
            try:
                self.proc.stdin.write(pcm)
                self.proc.stdin.flush()
            except Exception:
                break


class MediaForgeWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.engine = BioAcousticEngine()
        self.setWindowTitle("Vyom Media Forge")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(740, 520)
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
        shell.setStyleSheet("#mfShell { background: #0B0F17; border: 1.5px solid #D97706; border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(10)

        root.addWidget(ObsidianTitleBar(self, "VYOM MEDIA FORGE", f"Bio-Acoustic Soundscapes & Playback • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/09-media-forge.png"))

        body = QVBoxLayout()
        body.setContentsMargins(18, 4, 18, 0)
        body.setSpacing(12)

        # Bio-Acoustic Soundscape Mixer Card
        scard = QFrame()
        scard.setStyleSheet("QFrame { background: #121824; border: 1px solid rgba(245,158,11,0.40); border-radius: 14px; }")
        sl = QVBoxLayout(scard)
        sl.setContentsMargins(16, 12, 16, 12)
        sl.setSpacing(8)

        hr = QHBoxLayout()
        ht = QLabel("LIVE BIO-ACOUSTIC AMBIENT SYNTHESIZER")
        ht.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 11.5px; border: none;")
        hr.addWidget(ht)
        hr.addStretch()
        self.btn_play = QPushButton("▶  Start Soundscape")
        self.btn_play.setProperty("accent", True)
        self.btn_play.clicked.connect(self._toggle_synth)
        hr.addWidget(self.btn_play)
        sl.addLayout(hr)

        for key, label, default_val in (
            ("wind", "Himalayan Valley Wind", 45),
            ("rain", "Soft Rain on Glass", 35),
            ("drone", "432 Hz Deep Focus Resonance", 25),
            ("brown", "Warm Brown Noise Blanket", 0),
        ):
            row = QHBoxLayout()
            lb = QLabel(label)
            lb.setFixedWidth(210)
            lb.setStyleSheet("color: #E2E8F0; border: none;")
            s = QSlider(Qt.Horizontal)
            s.setRange(0, 100)
            s.setValue(default_val)
            vl = QLabel(f"{default_val}%")
            vl.setFixedWidth(36)
            vl.setStyleSheet("color: #FCD34D; font-weight: 700; border: none;")
            s.valueChanged.connect(lambda val, k=key, l=vl: (self.engine.gains.__setitem__(k, val / 100.0), l.setText(f"{val}%")))
            row.addWidget(lb)
            row.addWidget(s, 1)
            row.addWidget(vl)
            sl.addLayout(row)
        body.addWidget(scard)

        # System Media Playback Card (playerctl + wpctl)
        mcard = QFrame()
        mcard.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 14px; }")
        ml = QVBoxLayout(mcard)
        ml.setContentsMargins(16, 12, 16, 12)
        ml.setSpacing(8)
        mt = QLabel("NOW PLAYING & MASTER AUDIO")
        mt.setStyleSheet("color: #94A3B8; font-weight: 800; font-size: 11px; border: none;")
        ml.addWidget(mt)

        self.now_lbl = QLabel("No active external media player")
        self.now_lbl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 13px; border: none;")
        ml.addWidget(self.now_lbl)

        prow = QHBoxLayout()
        for sym, act in (("⏮  Previous", "previous"), ("⏯  Play / Pause", "play-pause"), ("⏭  Next", "next")):
            b = QPushButton(sym)
            b.clicked.connect(lambda _=False, a=act: subprocess.Popen(["playerctl", a], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL))
            prow.addWidget(b)
        ml.addLayout(prow)

        vrow = QHBoxLayout()
        vl = QLabel("Master System Volume:")
        vl.setStyleSheet("color: #CBD5E1; border: none;")
        vs = QSlider(Qt.Horizontal)
        vs.setRange(0, 100)
        vs.setValue(70)
        vs.valueChanged.connect(lambda v: subprocess.Popen(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{v}%"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL))
        vrow.addWidget(vl)
        vrow.addWidget(vs, 1)
        ml.addLayout(vrow)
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
            self.now_lbl.setText(txt if txt and txt != "—" else "No active media player (Spotify, Firefox, VLC auto-sync here)")
        except Exception:
            pass


def main():
    app = QApplication(sys.argv)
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
from vyom_common import ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VYOM_VERSION, get_telemetry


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
        shell.setStyleSheet("#telShell { background: #0B0F17; border: 1.5px solid #D97706; border-radius: 18px; }")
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
    app.setStyleSheet(OBSIDIAN_QSS)
    win = TelemetryWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_TELEMETRY_PY

cat <<'EOF_MOD_VYOM_CHAMELEON_PY' > /usr/lib/vyom/vyom_chameleon.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 — 06 • Chameleon Customization Studio.
- Natural-Language Mood & Layout Bar (offline parser — instant zero-lag morphing).
- 4 One-Click Live Layout Morphs (Spatial Horizon | Windows Classic | macOS Studio | Zen Minimal).
- Living Atmosphere Controls (Auto Solar + Live Weather, or Dawn / Midday / Dusk / Midnight / Rain).
- Tactile Sliders + .vyomtheme Profile Export / Import + 1-Click Safe Rollback."""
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
    VYOM_VERSION,
    load_ui_settings,
    save_ui_settings,
    svg_icon,
)
from vyom_layouts import apply_layout, apply_life_mode, parse_natural_mood, restore_safe_snapshot
from vyom_atmosphere import apply_atmosphere


class ChameleonStudioWindow(QWidget):
    LAYOUTS = [
        ("horizon", "Spatial Horizon", "Original Vyom floating ribbon\n& minimalist right whisper"),
        ("windows", "Windows Classic", "Full bottom taskbar, left start\n& Windows 11 (— ▢ ✕) buttons"),
        ("macos", "macOS Studio", "Slim top menu/status bar\n& dodging bottom dock"),
        ("zen", "Zen Minimal", "Auto-hide compact pill\nfor zero-distraction canvas"),
    ]

    ATMOS = [
        ("auto", "Auto (Solar + Weather)"),
        ("dawn", "Dawn"),
        ("midday", "Midday"),
        ("dusk", "Dusk"),
        ("midnight", "Midnight Meteor"),
        ("rain", "Rain Mist"),
    ]

    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Chameleon Studio")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(1020, 680)
        self.settings = load_ui_settings()
        self.layout_btns = {}
        self.atmo_btns = {}
        self._build_ui()
        self._refresh_highlights()

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("chShell")
        shell.setStyleSheet("#chShell { background: #0B0F17; border: 1.5px solid #D97706; border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 14)
        root.setSpacing(12)

        root.addWidget(ObsidianTitleBar(self, "VYOM CHAMELEON STUDIO", f"Infinite Morph Engine & Living Atmosphere • v{VYOM_VERSION}", icon_path=f"{ICONS_DIR}/06-chameleon-studio.png"))

        body = QVBoxLayout()
        body.setContentsMargins(18, 2, 18, 0)
        body.setSpacing(12)

        # 1. Natural Language Mood Prompt Bar
        nl_card = QFrame()
        nl_card.setStyleSheet("QFrame { background: #121824; border: 1px solid rgba(245,158,11,0.45); border-radius: 14px; }")
        nll = QVBoxLayout(nl_card)
        nll.setContentsMargins(14, 10, 14, 10)
        nll.setSpacing(6)
        nlh = QLabel("NATURAL-LANGUAGE MOOD & LAYOUT MORPH")
        nlh.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 10.5px; border: none;")
        nll.addWidget(nlh)

        nrow = QHBoxLayout()
        self.prompt_in = QLineEdit()
        self.prompt_in.setPlaceholderText("Try: 'Make it a calm rainy Kyoto studio with macOS top bar' or 'Windows classic bright midday'...")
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
        lh = QLabel("ONE-CLICK DESKTOP LAYOUT MORPHS (AUTO-SNAPSHOTS BEFORE CHANGING)")
        lh.setStyleSheet("color: #94A3B8; font-weight: 800; font-size: 10.5px;")
        body.addWidget(lh)

        lrow = QHBoxLayout()
        lrow.setSpacing(10)
        for key, title, desc in self.LAYOUTS:
            b = QPushButton(f"{title}\n\n{desc}")
            b.setFixedHeight(96)
            b.clicked.connect(lambda _=False, k=key: self._pick_layout(k))
            self.layout_btns[key] = b
            lrow.addWidget(b)
        body.addLayout(lrow)

        # 3. Living Atmosphere Control Card
        acard = QFrame()
        acard.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 14px; }")
        al = QVBoxLayout(acard)
        al.setContentsMargins(14, 11, 14, 11)
        al.setSpacing(8)
        ahr = QHBoxLayout()
        ah = QLabel("LIVING ATMOSPHERE ENGINE (SOLAR TIME + LIVE WEATHER)")
        ah.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 10.5px; border: none;")
        ahr.addWidget(ah)
        ahr.addStretch()
        self.chk_weather = QCheckBox("Sync Live Local Weather")
        self.chk_weather.setChecked(bool(self.settings.get("weather_sync", True)))
        self.chk_weather.toggled.connect(self._toggle_weather)
        ahr.addWidget(self.chk_weather)
        al.addLayout(ahr)

        arow = QHBoxLayout()
        arow.setSpacing(8)
        for akey, albl in self.ATMOS:
            ab = QPushButton(albl)
            ab.setProperty("pill", True)
            ab.clicked.connect(lambda _=False, k=akey: self._pick_atmo(k))
            self.atmo_btns[akey] = ab
            arow.addWidget(ab)
        al.addLayout(arow)

        self.atmo_status = QLabel(self._read_atmo_text())
        self.atmo_status.setStyleSheet("color: #94A3B8; font-size: 11px; border: none;")
        al.addWidget(self.atmo_status)
        body.addWidget(acard)

        # 4. Tactile Tuning Sliders
        tcard = QFrame()
        tcard.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 14px; }")
        tl = QHBoxLayout(tcard)
        tl.setContentsMargins(14, 11, 14, 11)
        tl.setSpacing(18)

        def make_slider(title, mn, mx, val, unit, cb):
            col = QVBoxLayout()
            lb = QLabel(f"{title}: {val}{unit}")
            lb.setStyleSheet("color: #E2E8F0; font-size: 11.5px; border: none;")
            sl = QSlider(Qt.Horizontal)
            sl.setRange(mn, mx)
            sl.setValue(int(val))
            sl.valueChanged.connect(lambda v: (lb.setText(f"{title}: {v}{unit}"), cb(v)))
            col.addWidget(lb)
            col.addWidget(sl)
            return col

        tl.addLayout(make_slider("Glass Opacity", 45, 96, self.settings.get("glass_opacity", 82), "%", lambda v: self.settings.__setitem__("glass_opacity", v)))
        tl.addLayout(make_slider("Corner Radius", 0, 24, self.settings.get("corner_radius", 14), "px", lambda v: self.settings.__setitem__("corner_radius", v)))
        tl.addLayout(make_slider("Animation Speed", 0, 100, int(float(self.settings.get("anim_speed", 0.25)) * 100), "%", lambda v: self.settings.__setitem__("anim_speed", round(v / 100.0, 2))))
        body.addWidget(tcard)

        # 5. Profile Portability & 1-Click Safe Rollback Footer
        frow = QHBoxLayout()
        frow.setSpacing(10)

        b_apply = QPushButton("Apply Tactile Tuning")
        b_apply.setProperty("accent", True)
        b_apply.clicked.connect(self._apply_tuning)
        frow.addWidget(b_apply)

        b_exp = QPushButton("Export .vyomtheme")
        b_exp.clicked.connect(self._export_profile)
        frow.addWidget(b_exp)

        b_imp = QPushButton("Import .vyomtheme")
        b_imp.clicked.connect(self._import_profile)
        frow.addWidget(b_imp)

        frow.addStretch()

        b_rb = QPushButton("  1-Click Safe Rollback")
        b_rb.setIcon(svg_icon("restart", "#FCA5A5", 15))
        b_rb.setProperty("danger", True)
        b_rb.clicked.connect(self._rollback)
        frow.addWidget(b_rb)
        body.addLayout(frow)

        self.status_lbl = QLabel("Every morph takes an automatic safety snapshot first — experiment without fear.")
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
        return "Living Atmosphere ready — automatically shifts across Dawn, Midday, Dusk, Midnight, and Rain Mist."

    def _refresh_highlights(self):
        cur_l = self.settings.get("layout", "horizon")
        for k, b in self.layout_btns.items():
            if k == cur_l:
                b.setStyleSheet("QPushButton { background: #2D2212; border: 2px solid #F59E0B; border-radius: 14px; color: #FCD34D; font-weight: 700; font-size: 12px; }")
            else:
                b.setStyleSheet("QPushButton { background: #121824; border: 1px solid #263145; border-radius: 14px; color: #CBD5E1; font-size: 11.5px; } QPushButton:hover { border: 1.5px solid #F59E0B; }")
        cur_a = self.settings.get("atmosphere_mode", "auto")
        for k, b in self.atmo_btns.items():
            b.setProperty("active", k == cur_a)
            b.style().unpolish(b)
            b.style().polish(b)

    def _pick_layout(self, key: str):
        apply_layout(key, take_snapshot=True)
        self.settings["layout"] = key
        self._refresh_highlights()
        self.status_lbl.setText(f"Morphed live into '{key.upper()}' layout (previous state saved for 1-Click Rollback).")

    def _pick_atmo(self, key: str):
        st = apply_atmosphere(key)
        self.settings["atmosphere_mode"] = key
        self._refresh_highlights()
        self.atmo_status.setText(f"Active Sky: {st['active'].upper()}  •  Weather: {st['weather_condition']} ({st['temperature']})")
        self.status_lbl.setText(f"Living Atmosphere switched to '{key.upper()}'.")

    def _toggle_weather(self, on: bool):
        self.settings["weather_sync"] = on
        save_ui_settings(self.settings)

    def _apply_prompt(self):
        txt = self.prompt_in.text().strip()
        if not txt:
            return
        parsed = parse_natural_mood(txt)
        if not parsed:
            self.status_lbl.setText("Try keywords like: macOS, Windows, Zen, Horizon, rainy, dawn, midnight, gaming, focus.")
            return
        if "layout" in parsed:
            apply_layout(parsed["layout"], take_snapshot=True)
            self.settings["layout"] = parsed["layout"]
        if "atmosphere_mode" in parsed:
            st = apply_atmosphere(parsed["atmosphere_mode"])
            self.settings["atmosphere_mode"] = parsed["atmosphere_mode"]
            self.atmo_status.setText(f"Active Sky: {st['active'].upper()}  •  Weather: {st['weather_condition']}")
        if "life_mode" in parsed:
            apply_life_mode(parsed["life_mode"])
            self.settings["life_mode"] = parsed["life_mode"]
        for k in ("glass_opacity", "corner_radius"):
            if k in parsed:
                self.settings[k] = parsed[k]
        save_ui_settings(self.settings)
        self._refresh_highlights()
        self.status_lbl.setText(f"Morphed from prompt → {', '.join(f'{k}={v}' for k, v in parsed.items())}")

    def _apply_tuning(self):
        save_ui_settings(self.settings)
        blur = max(2, min(15, int((100 - self.settings["glass_opacity"]) / 4 + 5)))
        subprocess.Popen(["kwriteconfig6", "--file", "kwinrc", "--group", "Effect-blur", "--key", "BlurStrength", str(blur)])
        subprocess.Popen(["kwriteconfig6", "--file", "kdeglobals", "--group", "KDE", "--key", "AnimationDurationFactor", str(self.settings.get("anim_speed", 0.25))])
        subprocess.Popen(["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.status_lbl.setText("Tactile glass & motion settings applied.")

    def _export_profile(self):
        fp, _ = QFileDialog.getSaveFileName(self, "Export .vyomtheme Profile", str(Path.home() / "my_studio.vyomtheme"), "Vyom Theme (*.vyomtheme)")
        if fp:
            Path(fp).write_text(json.dumps(self.settings, indent=2))
            self.status_lbl.setText(f"Exported shareable profile to {fp}")

    def _import_profile(self):
        fp, _ = QFileDialog.getOpenFileName(self, "Import .vyomtheme Profile", str(Path.home()), "Vyom Theme (*.vyomtheme)")
        if fp:
            try:
                loaded = json.loads(Path(fp).read_text())
                self.settings.update(loaded)
                save_ui_settings(self.settings)
                apply_layout(self.settings.get("layout", "horizon"), take_snapshot=True)
                apply_atmosphere(self.settings.get("atmosphere_mode", "auto"))
                self._refresh_highlights()
                self.status_lbl.setText(f"Imported & applied profile: {Path(fp).name}")
            except Exception as e:
                QMessageBox.warning(self, "Import Error", str(e))

    def _rollback(self):
        if restore_safe_snapshot():
            self.settings = load_ui_settings()
            self._refresh_highlights()
            self.status_lbl.setText("Rolled back cleanly to your previous working layout & settings.")
        else:
            self.status_lbl.setText("No previous snapshot yet — morph a layout first to create one.")


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    win = ChameleonStudioWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_CHAMELEON_PY

cat <<'EOF_MOD_VYOM_SHELL_DAEMON_PY' > /usr/lib/vyom/vyom_shell_daemon.py
#!/usr/bin/env python3
"""Vyom Shell Daemon v3.0.0 — Instant (<30ms) toggle for:
  1. Universal Pulse & Life-Mode Command Hub (5-Mode Arc + Live Calculator + Smart OS Commands + All 12 Eternity Apps + Clutter-Filtered All Apps)
  2. Custom Vyom Desktop Right-Click Context Menu"""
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
    SOCK_PATH,
    VYOM_VERSION,
    discover_desktop_apps,
    get_recent_files,
    get_username,
    launch_exec,
    load_ui_settings,
    svg_icon,
)
from vyom_layouts import apply_layout, apply_life_mode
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
    """Pillar 3: Life-Mode Workspaces Arc + Universal Pulse Command Bar + All 12 Functional Eternity Suite Icons."""

    ETERNITY_SUITE = [
        ("Vyom Core", "Native OS Control", "vyom-system-core", f"{ICONS_DIR}/01-vyom-core.png"),
        ("Kavach Shield", "Defense & Scanner", "vyom-kavach", f"{ICONS_DIR}/02-kavach-shield.png"),
        ("Pocket Sandbox", "Safe Containment", "vyom-sandbox", f"{ICONS_DIR}/03-pocket-sandbox.png"),
        ("Data Fabric", "Spatial Files", "vyom-data-nexus", f"{ICONS_DIR}/04-data-fabric.png"),
        ("Terminal", "Konsole CLI", "konsole", f"{ICONS_DIR}/05-terminal.png"),
        ("Chameleon Studio", "Morph & Atmosphere", "vyom-chameleon", f"{ICONS_DIR}/06-chameleon-studio.png"),
        ("Media Forge", "Bio-Acoustic Audio", "vyom-media-forge", f"{ICONS_DIR}/09-media-forge.png"),
        ("Telemetry", "Live CPU/RAM/Net", "vyom-telemetry", f"{ICONS_DIR}/10-telemetry.png"),
        ("Atomic Update", "bootc Upgrade", "vyom-updater", f"{ICONS_DIR}/11-atomic-update.png"),
        ("Quantum Vault", "AES-256 Encryption", "vyom-vault", f"{ICONS_DIR}/12-quantum-vault.png"),
        ("Browser", "Firefox Web", "flatpak run org.mozilla.firefox", f"{ICONS_DIR}/08-browser.png"),
        ("Setup Wizard", "First-Boot Studio", "vyom-welcome", f"{ICONS_DIR}/07-life-modes.png"),
    ]

    LIFE_MODES = [
        ("focus", "Focus"),
        ("engineering", "Engineering"),
        ("gaming", "Gaming"),
        ("study", "Study"),
        ("zen", "Zen"),
    ]

    def __init__(self):
        super().__init__()
        self.setObjectName("VyomPrismMenu")
        self.setWindowTitle("Vyom Prism")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(880, 580)

        self.apps = discover_desktop_apps()
        self.active_tab = "Eternity Suite"
        self.tab_btns = {}
        self.mode_btns = {}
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
        y = screen.y() + screen.height() - self.height() - 74
        self.move(max(screen.x() + 12, x), max(screen.y() + 12, y))
        self.show()
        self.raise_()
        self.activateWindow()
        self.search.clear()
        self.search.setFocus()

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
        shell.setStyleSheet("#pulseShell { background: #0C111B; border: 1.5px solid #D97706; border-radius: 22px; }")
        root.addWidget(shell)

        main = QVBoxLayout(shell)
        main.setContentsMargins(18, 14, 18, 14)
        main.setSpacing(10)

        # Top Life-Mode Selector Arc
        mrow = QHBoxLayout()
        mrow.setSpacing(7)
        logo = QLabel()
        if os.path.isfile(LOGO_PATH):
            logo.setPixmap(QPixmap(LOGO_PATH).scaled(30, 30, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        mrow.addWidget(logo)

        mlbl = QLabel("LIFE MODES:")
        mlbl.setStyleSheet("color: #64748B; font-size: 10px; font-weight: 800; letter-spacing: 1px;")
        mrow.addWidget(mlbl)
        for mk, ml in self.LIFE_MODES:
            mb = QPushButton(ml)
            mb.setProperty("pill", True)
            mb.clicked.connect(lambda _=False, m=mk: self._pick_life_mode(m))
            self.mode_btns[mk] = mb
            mrow.addWidget(mb)
        mrow.addStretch()

        for ik, tip, cmd in (("lock", "Lock", "loginctl lock-session"), ("restart", "Restart", "systemctl reboot"), ("power", "Shut Down", "systemctl poweroff")):
            pb = QPushButton("")
            pb.setIcon(svg_icon(ik, "#F59E0B", 16))
            pb.setToolTip(tip)
            pb.setFixedSize(34, 30)
            pb.clicked.connect(lambda _=False, c=cmd: self._run(c))
            mrow.addWidget(pb)
        main.addLayout(mrow)

        # Universal Pulse Command Input
        self.search = QLineEdit()
        self.search.setPlaceholderText("Universal Pulse — Search apps, type math (=256*14), or run commands (>gaming, >macos, >rain, >sandbox, >update)...")
        self.search.setFixedHeight(40)
        self.search.textChanged.connect(self._render)
        self.search.returnPressed.connect(self._launch_first)
        main.addWidget(self.search)

        # Tabs Row
        trow = QHBoxLayout()
        for tb in ("Eternity Suite", "All Apps", "Recent"):
            b = QPushButton(tb)
            b.setProperty("pill", True)
            b.setProperty("active", tb == self.active_tab)
            b.clicked.connect(lambda _=False, name=tb: self._switch_tab(name))
            self.tab_btns[tb] = b
            trow.addWidget(b)
        trow.addStretch()
        self.hint_lbl = QLabel(f"Vyom OS v{VYOM_VERSION} • {get_username()}")
        self.hint_lbl.setStyleSheet("color: #64748B; font-size: 11px;")
        trow.addWidget(self.hint_lbl)
        main.addLayout(trow)

        # Scroll Grid
        self.scroll = QScrollArea()
        self.scroll.setWidgetResizable(True)
        self.host = QWidget()
        self.host.setStyleSheet("background: transparent;")
        self.grid = QGridLayout(self.host)
        self.grid.setContentsMargins(2, 4, 4, 6)
        self.grid.setSpacing(10)
        self.scroll.setWidget(self.host)
        main.addWidget(self.scroll, 1)

        self._sync_mode_highlight()
        self._render()

    def _sync_mode_highlight(self):
        cur = load_ui_settings().get("life_mode", "focus")
        for mk, b in self.mode_btns.items():
            b.setProperty("active", mk == cur)
            b.style().unpolish(b)
            b.style().polish(b)

    def _pick_life_mode(self, mode: str):
        apply_life_mode(mode)
        self._sync_mode_highlight()
        self.hint_lbl.setText(f"Switched to {mode.upper()} Life Mode")

    def _switch_tab(self, name: str):
        self.active_tab = name
        for k, b in self.tab_btns.items():
            b.setProperty("active", k == name)
            b.style().unpolish(b)
            b.style().polish(b)
        self._render()

    def _render(self):
        while self.grid.count():
            item = self.grid.takeAt(0)
            if item.widget():
                item.widget().deleteLater()

        q = self.search.text().strip()
        ql = q.lower()
        tiles = []

        # 1. Instant Calculator (=expr)
        if q.startswith("=") and len(q) > 1:
            try:
                ans = safe_eval_math(q[1:].strip())
                tiles.append((f"Result: {ans}", "Click to copy answer", f"COPY:{ans}", f"{ICONS_DIR}/01-vyom-core.png"))
            except Exception:
                tiles.append(("Calculator", "Type valid math e.g. =1920*1080", "NOOP", f"{ICONS_DIR}/01-vyom-core.png"))
        # 2. Smart Direct Pulse Directives (>cmd)
        elif q.startswith(">"):
            directives = [
                ("Morph Layout: Spatial Horizon", "Vyom floating horizon", "LAYOUT:horizon", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Morph Layout: Windows Classic", "Bottom taskbar + Win11", "LAYOUT:windows", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Morph Layout: macOS Studio", "Top bar + floating dock", "LAYOUT:macos", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Morph Layout: Zen Minimal", "Auto-hide distraction-free", "LAYOUT:zen", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Life Mode: Gaming", "Max performance + DND", "MODE:gaming", f"{ICONS_DIR}/07-life-modes.png"),
                ("Life Mode: Focus", "Balanced + silent DND", "MODE:focus", f"{ICONS_DIR}/07-life-modes.png"),
                ("Life Mode: Engineering", "High speed dev workspace", "MODE:engineering", f"{ICONS_DIR}/07-life-modes.png"),
                ("Atmosphere: Rain Mist", "Switch living sky to rain", "ATMO:rain", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Atmosphere: Midnight Meteor", "Deep obsidian night sky", "ATMO:midnight", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Atmosphere: Auto Solar", "Live time & weather sync", "ATMO:auto", f"{ICONS_DIR}/06-chameleon-studio.png"),
                ("Spawn Pocket Sandbox", "Isolated bubblewrap runner", "vyom-sandbox", f"{ICONS_DIR}/03-pocket-sandbox.png"),
                ("Scan with Kavach Shield", "Open defense hub", "vyom-kavach", f"{ICONS_DIR}/02-kavach-shield.png"),
                ("Open Quantum Vault", "AES-256 encrypted storage", "vyom-vault", f"{ICONS_DIR}/12-quantum-vault.png"),
                ("Atomic System Update", "bootc upgrade & rollback", "vyom-updater", f"{ICONS_DIR}/11-atomic-update.png"),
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
        elif self.active_tab == "Eternity Suite":
            tiles = list(self.ETERNITY_SUITE)
        elif self.active_tab == "All Apps":
            for a in self.apps:
                if a["is_noise"]:
                    continue
                tiles.append((a["name"][:18], a["comment"][:20], a["exec"], a["icon"]))
        else:
            for p in get_recent_files(12, include_desktop_files=False):
                tiles.append((p.name[:18], p.parent.name[:20], f"xdg-open '{p}'", "folder" if p.is_dir() else "file"))

        self._tiles = tiles
        cols = 4
        for idx, (name, sub, cmd, ic) in enumerate(tiles):
            r, c = divmod(idx, cols)
            b = QPushButton(f"{name}\n{sub}")
            b.setFixedHeight(78)
            if ic in ("folder", "file"):
                icon = svg_icon(ic, "#FBBF24", 28)
            elif os.path.isfile(ic):
                icon = QIcon(ic)
            else:
                icon = QIcon.fromTheme(ic, QIcon.fromTheme("application-x-executable"))
            b.setIcon(icon)
            b.setIconSize(QSize(34, 34))
            b.setStyleSheet("QPushButton { text-align: left; padding: 9px 11px; background: #141B29; border: 1px solid #263145; border-radius: 14px; font-size: 11.5px; font-weight: 600; } QPushButton:hover { background: #2C2111; border: 1.5px solid #F59E0B; color: #FFFFFF; }")
            b.clicked.connect(lambda _=False, command=cmd: self._run(command))
            self.grid.addWidget(b, r, c)

    def _launch_first(self):
        if getattr(self, "_tiles", None):
            self._run(self._tiles[0][2])

    def _run(self, cmd: str):
        if cmd == "NOOP":
            return
        if cmd.startswith("COPY:"):
            QApplication.clipboard().setText(cmd[5:])
            self.hint_lbl.setText("Copied result to clipboard!")
            return
        self.hide()
        if cmd.startswith("LAYOUT:"):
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

        root = QVBoxLayout(self)
        root.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setStyleSheet("QFrame { background: #101622; border: 1.5px solid #D97706; border-radius: 16px; }")
        root.addWidget(shell)

        lay = QVBoxLayout(shell)
        lay.setContentsMargins(10, 10, 10, 10)
        lay.setSpacing(5)

        def add_item(label, ik, cb, primary=False):
            b = QPushButton(f"  {label}")
            b.setIcon(svg_icon(ik, "#FBBF24" if primary else "#CBD5E1", 16))
            if primary:
                b.setStyleSheet("QPushButton { text-align: left; padding: 9px 12px; background: rgba(245,158,11,0.22); border: 1px solid #F59E0B; border-radius: 10px; color: #FCD34D; font-weight: 700; }")
            else:
                b.setStyleSheet("QPushButton { text-align: left; padding: 7px 12px; background: transparent; border: 1px solid transparent; border-radius: 10px; color: #E2E8F0; } QPushButton:hover { background: #251F14; border: 1px solid rgba(245,158,11,0.65); }")
            b.clicked.connect(lambda: (self.hide(), cb()))
            lay.addWidget(b)

        add_item("Chameleon Studio (Morph & Sky)", "sparkles", lambda: launch_exec("vyom-chameleon"), primary=True)
        add_item("Open Vyom System Core", "gear", lambda: launch_exec("vyom-system-core"))
        add_item("Kavach Immune Shield", "shield", lambda: launch_exec("vyom-kavach"))
        add_item("Pocket Dimension Sandbox", "cube", lambda: launch_exec("vyom-sandbox"))
        add_item("Open Terminal Here", "terminal", lambda: launch_exec(f"konsole --workdir '{Path.home() / 'Desktop'}'"))
        add_item("Refresh Desktop & Dock", "restart", lambda: launch_exec("vyom-apply-ui --force"))

        sep = QFrame()
        sep.setFixedHeight(1)
        sep.setStyleSheet("background: #253045; border: none;")
        lay.addWidget(sep)

        lrow = QHBoxLayout()
        for lk, ll in (("horizon", "Horizon"), ("windows", "Win11"), ("macos", "macOS"), ("zen", "Zen")):
            lb = QPushButton(ll)
            lb.setStyleSheet("QPushButton { padding: 4px; font-size: 10px; border-radius: 8px; }")
            lb.clicked.connect(lambda _=False, k=lk: (self.hide(), apply_layout(k, take_snapshot=True)))
            lrow.addWidget(lb)
        lay.addLayout(lrow)

        add_item("Advanced Linux / KDE Settings", "display", lambda: launch_exec("systemsettings"))

    def toggle_at_cursor(self):
        if self.isVisible():
            self.hide()
            return
        pos = QCursor.pos()
        self.move(pos.x(), pos.y())
        self.show()
        self.raise_()
        self.activateWindow()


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
            ctx.hide()
            pulse.toggle_open("Eternity Suite")
        elif c in ("toggle:prism", "toggle:canopy"):
            ctx.hide()
            pulse.toggle_open("All Apps")
        elif c == "toggle:menu":
            pulse.hide()
            ctx.toggle_at_cursor()

    bridge.commandReceived.connect(handle_cmd)

    def serve():
        srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        srv.bind(SOCK_PATH)
        srv.listen(8)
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
"""Vyom OS v3.0.0 — 01 • Vyom Core (Native Control Center — Zero External Popups Required)."""
import os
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
    VYOM_VERSION,
    get_telemetry,
    get_username,
    launch_exec,
    load_ui_settings,
    save_ui_settings,
)
from vyom_layouts import apply_layout, apply_life_mode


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
        self.setFixedSize(110, 110)

    def set_cpu_phase(self, cpu: int):
        np = (35.0 + cpu * 2.8) % 360.0
        if abs(np - self.phase) >= 1.5:
            self.phase = np
            self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        cx, cy = self.width() / 2, self.height() / 2
        for r, alpha, w in ((48, 75, 1.5), (39, 145, 2.5), (29, 210, 3.0)):
            p.setPen(QPen(QColor(245, 158, 11, alpha), w))
            p.drawEllipse(QPointF(cx, cy), r, r)
        pen = QPen(QColor("#FDE68A"), 3.5)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        p.drawArc(QRectF(cx - 39, cy - 39, 78, 78), int(self.phase * 16), 115 * 16)
        grad = QLinearGradient(cx - 12, cy - 12, cx + 12, cy + 12)
        grad.setColorAt(0, QColor("#FEF08A"))
        grad.setColorAt(1, QColor(245, 158, 11, 45))
        p.setBrush(grad)
        p.setPen(Qt.NoPen)
        p.drawEllipse(QPointF(cx, cy), 11, 11)


class VyomSystemCore(QWidget):
    REALMS = [
        ("01 • SYSTEM & UPDATES", [("OS Info & Atomic Updates", "system")]),
        ("02 • CHAMELEON & SKY", [("Layouts & Living Atmosphere", "chameleon")]),
        ("03 • DISPLAY & FOCUS", [("Display & Scaling", "display"), ("Notifications & Modes", "notifications")]),
        ("04 • CONNECTIVITY", [("Wi-Fi & Networks", "network"), ("Audio & Media Forge", "audio")]),
        ("05 • PERFORMANCE", [("Power, ZRAM & Telemetry", "performance")]),
        ("06 • KAVACH & SECURITY", [("Kavach Shield & Sandbox", "security"), ("Vault, Account & Login", "identity")]),
    ]

    def __init__(self, initial_key: str = "system"):
        super().__init__()
        self.setWindowTitle("Vyom System Core")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(1120, 690)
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
        shell.setStyleSheet("#coreShell { background: #0B0F17; border: 1.5px solid #2A364B; border-radius: 18px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 12)
        root.setSpacing(8)

        self.search = QLineEdit()
        self.search.setPlaceholderText("Search settings, Kavach, display, Wi-Fi...")
        self.search.setFixedWidth(280)
        self.search.textChanged.connect(self._filter_realms)

        root.addWidget(ObsidianTitleBar(self, "VYOM CORE", f"v{VYOM_VERSION} Eternity Edition • Native System Hub", icon_path=f"{ICONS_DIR}/01-vyom-core.png", extra_widget=self.search))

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
        top_card.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 15px; }")
        tl = QHBoxLayout(top_card)
        tl.setContentsMargins(14, 9, 14, 9)
        tl.setSpacing(14)

        self.orb = TelemetryOrb()
        tl.addWidget(self.orb)

        bars = QVBoxLayout()
        bars.setSpacing(5)
        self.cpu_lbl = QLabel("CPU: 6%")
        self.cpu_lbl.setStyleSheet("border: none; font-weight: 600; font-size: 11.5px;")
        self.cpu_bar = QProgressBar()
        self.cpu_bar.setFixedHeight(7)
        self.cpu_bar.setTextVisible(False)
        self.cpu_bar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 3px; } QProgressBar::chunk { background: #F59E0B; border-radius: 3px; }")
        self.ram_lbl = QLabel("RAM: 30%")
        self.ram_lbl.setStyleSheet("border: none; font-weight: 600; font-size: 11.5px;")
        self.ram_bar = QProgressBar()
        self.ram_bar.setFixedHeight(7)
        self.ram_bar.setTextVisible(False)
        self.ram_bar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 3px; } QProgressBar::chunk { background: #FBBF24; border-radius: 3px; }")
        self.therm_lbl = QLabel("Thermal: 42°C  •  FOCUS MODE")
        self.therm_lbl.setStyleSheet("color: #FCD34D; font-size: 11px; font-weight: 600; border: none;")
        for w in (self.cpu_lbl, self.cpu_bar, self.ram_lbl, self.ram_bar, self.therm_lbl):
            bars.addWidget(w)
        tl.addLayout(bars, 1)

        upd_box = QFrame()
        upd_box.setStyleSheet("QFrame { background: #171F2E; border: 1px solid rgba(245,158,11,0.50); border-radius: 13px; }")
        ul = QVBoxLayout(upd_box)
        ul.setContentsMargins(14, 9, 14, 9)
        u1 = QLabel(f"Vyom OS v{VYOM_VERSION}  •  Eternity")
        u1.setStyleSheet("color: #10B981; font-weight: 700; font-size: 12px; border: none;")
        u2 = QLabel("Atomic Bedrock • Kavach Active")
        u2.setStyleSheet("color: #94A3B8; font-size: 10.5px; border: none;")
        ubtn = QPushButton("Atomic Update & Rollback")
        ubtn.setProperty("accent", True)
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
            lbl.setStyleSheet("background: #121824; border: 1px solid #263145; border-radius: 12px; padding: 8px 11px; font-size: 10.8px; color: #CBD5E1;")
            hw_row.addWidget(lbl)
        center.addLayout(hw_row)
        body.addLayout(center, 1)

        root.addLayout(body, 1)

    def _card(self, title: str, kde_kcm: str = None):
        f = QFrame()
        f.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 15px; }")
        l = QVBoxLayout(f)
        l.setContentsMargins(16, 13, 16, 13)
        l.setSpacing(10)
        hr = QHBoxLayout()
        tl = QLabel(title)
        tl.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 13.5px; border: none;")
        hr.addWidget(tl)
        hr.addStretch()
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
            f"OS Release:   Vyom OS v{VYOM_VERSION} (Eternity Edition)\n"
            "Foundation:   Immutable Signed Atomic Core (bootc + composefs + ZRAM tuned)\n"
            "Security:     Kavach Immune Sentinel + bubblewrap Pocket Sandboxes + AES-256 Vault\n"
            "Atmosphere:   Living Solar/Weather Sky + 3-Mode Auto-Centered Plymouth VFX"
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
        f, l = self._card("02 • Chameleon Studio & Living Atmosphere")
        desc = QLabel("Morph instantly between Spatial Horizon, Windows Classic, macOS Studio, and Zen Minimal — or describe your mood in plain words inside Chameleon Studio.")
        desc.setWordWrap(True)
        desc.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(desc)
        lrow = QHBoxLayout()
        for lk, ll in (("horizon", "Spatial Horizon"), ("windows", "Windows Classic"), ("macos", "macOS Studio"), ("zen", "Zen Minimal")):
            b = QPushButton(ll)
            b.clicked.connect(lambda _=False, k=lk: apply_layout(k, take_snapshot=True))
            lrow.addWidget(b)
        l.addLayout(lrow)
        big = QPushButton("Launch Full Chameleon Studio (Natural-Language Morph & Living Sky)")
        big.setProperty("accent", True)
        big.clicked.connect(lambda: launch_exec("vyom-chameleon"))
        l.addWidget(big)
        l.addStretch()
        return f

    def _page_display(self):
        f, l = self._card("03 • Display Resolution & Scaling (Native)", "kcm_kscreen")
        self.disp_info = QLabel("Reading monitor info...")
        self.disp_info.setStyleSheet("background: #0D121B; border: 1px solid #242E42; border-radius: 10px; padding: 10px; font-family: monospace; font-size: 11px; color: #CBD5E1;")
        l.addWidget(self.disp_info)
        rrow = QHBoxLayout()
        for res in ("1920x1080", "1600x900", "1280x720"):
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
        f, l = self._card("03 • Life Modes & Notifications", "kcm_notifications")
        mrow = QHBoxLayout()
        for mk, ml in (("focus", "Focus"), ("engineering", "Engineering"), ("gaming", "Gaming"), ("study", "Study"), ("zen", "Zen")):
            b = QPushButton(ml)
            b.clicked.connect(lambda _=False, m=mk: apply_life_mode(m))
            mrow.addWidget(b)
        l.addLayout(mrow)
        chk = QCheckBox("Do Not Disturb (Silence all desktop popups)")
        chk.toggled.connect(lambda on: subprocess.Popen(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until", "2099-01-01T00:00:00" if on else ""]))
        l.addWidget(chk)
        tb = QPushButton("Send Test Notification")
        tb.clicked.connect(lambda: subprocess.Popen(["notify-send", "-a", "Vyom OS", "Vyom Core", "Notification pipeline is active."]))
        l.addWidget(tb)
        l.addStretch()
        return f

    def _page_network(self):
        f, l = self._card("04 • Wi-Fi & Networks (Native)", "kcm_networkmanagement")
        self.net_status = QLabel("Checking interfaces...")
        self.net_status.setStyleSheet("background: #0D121B; border: 1px solid #242E42; border-radius: 10px; padding: 10px; font-family: monospace; font-size: 11px; color: #CBD5E1;")
        l.addWidget(self.net_status)
        row = QHBoxLayout()
        for lbl, cmd in (("Wi-Fi On", ["nmcli", "radio", "wifi", "on"]), ("Wi-Fi Off", ["nmcli", "radio", "wifi", "off"]), ("Refresh", None)):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: (subprocess.Popen(c) if c else None, QTimer.singleShot(500, self._refresh_network)))
            row.addWidget(b)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_audio(self):
        f, l = self._card("04 • Audio & Media Forge (Native)", "kcm_pulseaudio")
        self.vol_lbl = QLabel("Master Volume: 70%")
        self.vol_lbl.setStyleSheet("color: #F8FAFC; font-weight: 700; border: none;")
        l.addWidget(self.vol_lbl)
        self.vol_slider = QSlider(Qt.Horizontal)
        self.vol_slider.setRange(0, 100)
        self.vol_slider.setValue(70)
        self.vol_slider.valueChanged.connect(lambda v: (self.vol_lbl.setText(f"Master Volume: {v}%"), subprocess.Popen(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{v}%"])))
        l.addWidget(self.vol_slider)
        row = QHBoxLayout()
        b1 = QPushButton("Toggle Mute")
        b1.clicked.connect(lambda: subprocess.Popen(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]))
        b2 = QPushButton("Open Media Forge (Bio-Acoustic Synth)")
        b2.setProperty("accent", True)
        b2.clicked.connect(lambda: launch_exec("vyom-media-forge"))
        row.addWidget(b1); row.addWidget(b2)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_performance(self):
        f, l = self._card("05 • Power Profiles, ZRAM & Live Telemetry", "kcm_powerdevilprofilesconfig")
        self.pwr_lbl = QLabel("Power Profile: Checking...")
        self.pwr_lbl.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(self.pwr_lbl)
        row = QHBoxLayout()
        for pr, lbl in (("power-saver", "Power Saver"), ("balanced", "Balanced"), ("performance", "Performance")):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, p=pr: (subprocess.Popen(["powerprofilesctl", "set", p]), QTimer.singleShot(400, self._refresh_power)))
            row.addWidget(b)
        l.addLayout(row)
        bmon = QPushButton("Open Live Telemetry & Process Manager")
        bmon.setProperty("accent", True)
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
        b1 = QPushButton("Open Kavach Defense Hub")
        b1.setProperty("accent", True)
        b1.clicked.connect(lambda: launch_exec("vyom-kavach"))
        b2 = QPushButton("Open Pocket Dimension Sandbox")
        b2.clicked.connect(lambda: launch_exec("vyom-sandbox"))
        row.addWidget(b1); row.addWidget(b2)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_identity(self):
        f, l = self._card("06 • Quantum Vault, Account & Login", "kcm_users")
        info = QLabel(f"User: {get_username()} (Administrator)\nLogin Screen: Pure Qt6 Vyom Obsidian Glass\nEncrypted Enclave: OpenSSL AES-256 Quantum Vault")
        info.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(info)
        row = QHBoxLayout()
        b1 = QPushButton("Open Quantum Vault")
        b1.setProperty("accent", True)
        b1.clicked.connect(lambda: launch_exec("vyom-vault"))
        b2 = QPushButton("Lock Screen Now")
        b2.clicked.connect(lambda: launch_exec("loginctl lock-session"))
        row.addWidget(b1); row.addWidget(b2)
        l.addLayout(row)
        l.addStretch()
        return f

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
            rf.setStyleSheet("QFrame { background: #1F1B14; border: 1.5px solid #F59E0B; border-radius: 12px; }" if i == active_r else "QFrame { background: #121824; border: 1px solid #242E42; border-radius: 12px; }")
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
        lines = [ln for ln in clean.splitlines() if any(k in ln for k in ("Output:", "Geometry:", "Scale:", "Modes:"))][:6]
        self.disp_info.setText("\n".join(lines) if lines else "Display active")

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
        QTimer.singleShot(800, self._refresh_display)

    def _refresh_network(self):
        self.net_status.setText(run_quick(["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "dev"]) or "NetworkManager active")

    def _refresh_power(self):
        self.pwr_lbl.setText(f"Active Power Profile: {(run_quick(['powerprofilesctl', 'get']) or 'balanced').upper()}  •  ZRAM Tuning: Active")

    def _refresh_telemetry(self):
        t = get_telemetry()
        self.cpu_lbl.setText(f"CPU: {t['cpu']}%")
        self.cpu_bar.setValue(t["cpu"])
        self.ram_lbl.setText(f"RAM: {t['ram']}%")
        self.ram_bar.setValue(t["ram"])
        self.therm_lbl.setText(f"Thermal: {t['temp']}°C  •  {t['life_mode']} MODE")
        self.orb.set_cpu_phase(t["cpu"])
        self.hw_cpu.setText(f"Processor\n{t['cpu_model'][:28]}")
        self.hw_ram.setText(f"Memory\n{t['ram_total_gb']} GB ({t['ram']}% Used)")
        self.hw_disk.setText(f"Storage\n{t['disk_used_gb']} / {t['disk_total_gb']} GB ({t['disk_pct']}%)")


def main():
    app = QApplication(sys.argv)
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
        shell.setStyleSheet("#dataShell { background: #0B0F17; border: 1.5px solid #2A364B; border-radius: 18px; }")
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
from vyom_common import ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VYOM_VERSION, svg_icon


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
        shell.setStyleSheet("#updShell { background: #0B0F17; border: 1.5px solid #D97706; border-radius: 18px; }")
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
        self.reboot_btn.clicked.connect(lambda: subprocess.Popen(["systemctl", "reboot"]))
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
            self.reboot_btn.setVisible(True)
        else:
            self.status_sub.setText(f"{action.capitalize()} finished (exit {rc}).")

    def _run_rollback(self):
        if QMessageBox.question(self, "Atomic Rollback", "Stage the previous Vyom OS build for next reboot?", QMessageBox.Yes | QMessageBox.No) == QMessageBox.Yes:
            self._run_cmd(["pkexec", "bootc", "rollback"], "rollback")


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomUpdaterWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_UPDATER_PY

cat <<'EOF_MOD_VYOM_WELCOME_PY' > /usr/lib/vyom/vyom_welcome.py
#!/usr/bin/env python3
"""Vyom OS v3.0.0 Eternity Edition — First-Boot Studio Setup Wizard."""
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
from vyom_common import ICONS_DIR, OBSIDIAN_QSS, ObsidianTitleBar, VYOM_VERSION, load_ui_settings, save_ui_settings
from vyom_layouts import apply_layout
from vyom_atmosphere import apply_atmosphere


class VyomWelcomeWizard(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Welcome to Vyom OS Eternity Edition")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(820, 520)
        self.settings = load_ui_settings()
        self.chosen_layout = self.settings.get("layout", "horizon")
        self.lbtns = {}
        self._build_ui()

    def _build_ui(self):
        outer = QVBoxLayout(self)
        outer.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setObjectName("wShell")
        shell.setStyleSheet("#wShell { background: #0B0F17; border: 1.5px solid #F59E0B; border-radius: 20px; }")
        outer.addWidget(shell)

        root = QVBoxLayout(shell)
        root.setContentsMargins(0, 0, 0, 16)
        root.setSpacing(12)
        root.addWidget(ObsidianTitleBar(self, "WELCOME TO VYOM OS ETERNITY", f"v{VYOM_VERSION} • Shape Your Living Studio", icon_path=f"{ICONS_DIR}/07-life-modes.png"))

        body = QVBoxLayout()
        body.setContentsMargins(22, 6, 22, 0)
        body.setSpacing(14)

        h1 = QLabel("Choose how your desktop feels today — you can morph it anytime in Chameleon Studio.")
        h1.setStyleSheet("color: #E2E8F0; font-size: 13.5px; font-weight: 600;")
        body.addWidget(h1)

        lrow = QHBoxLayout()
        lrow.setSpacing(10)
        for lk, lt, ld in (
            ("horizon", "Spatial Horizon", "Vyom Original\nSlim Floating Ribbon"),
            ("windows", "Windows Classic", "Familiar Bottom Bar\nWin11 Buttons"),
            ("macos", "macOS Studio", "Top Menu Bar\nFloating Dock"),
            ("zen", "Zen Minimal", "Auto-Hide Pill\nPure Focus Canvas"),
        ):
            b = QPushButton(f"{lt}\n\n{ld}")
            b.setFixedHeight(104)
            b.clicked.connect(lambda _=False, k=lk: self._pick(k))
            self.lbtns[lk] = b
            lrow.addWidget(b)
        body.addLayout(lrow)
        self._highlight()

        ocard = QFrame()
        ocard.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 14px; }")
        ol = QVBoxLayout(ocard)
        ol.setContentsMargins(16, 12, 16, 12)
        ol.setSpacing(8)
        self.chk_atmo = QCheckBox("Enable Living Atmosphere (Solar Dawn / Midday / Dusk / Midnight Meteor + Live Weather Rain)")
        self.chk_atmo.setChecked(True)
        self.chk_kavach = QCheckBox("Enable Kavach Immune Sentinel (Auto-inspects untrusted downloads & offers Pocket Sandbox)")
        self.chk_kavach.setChecked(True)
        ol.addWidget(self.chk_atmo); ol.addWidget(self.chk_kavach)
        body.addWidget(ocard)

        body.addStretch()

        frow = QHBoxLayout()
        frow.addStretch()
        b_go = QPushButton("Enter Vyom OS Eternity →")
        b_go.setProperty("accent", True)
        b_go.setFixedHeight(42)
        b_go.clicked.connect(self._finish)
        frow.addWidget(b_go)
        body.addLayout(frow)

        root.addLayout(body, 1)

    def _pick(self, key: str):
        self.chosen_layout = key
        self._highlight()

    def _highlight(self):
        for k, b in self.lbtns.items():
            if k == self.chosen_layout:
                b.setStyleSheet("QPushButton { background: #2D2212; border: 2px solid #F59E0B; border-radius: 14px; color: #FCD34D; font-weight: 700; }")
            else:
                b.setStyleSheet("QPushButton { background: #121824; border: 1px solid #263145; border-radius: 14px; color: #CBD5E1; }")

    def _finish(self):
        self.settings["layout"] = self.chosen_layout
        self.settings["atmosphere_mode"] = "auto" if self.chk_atmo.isChecked() else "midnight"
        self.settings["weather_sync"] = self.chk_atmo.isChecked()
        self.settings["kavach_watch"] = self.chk_kavach.isChecked()
        self.settings["welcome_done"] = True
        save_ui_settings(self.settings)
        apply_layout(self.chosen_layout, take_snapshot=True)
        apply_atmosphere(self.settings["atmosphere_mode"])
        self.close()


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomWelcomeWizard()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_MOD_VYOM_WELCOME_PY

chmod +x /usr/lib/vyom/*.py

# Run asset, 12-icon, 5-atmosphere & 3-mode Plymouth VFX generator now!
python3 /usr/lib/vyom/process_assets.py || true

# ------------------------------------------------------------------
# Executable Launchers for ALL 12 Functional Systems + Unified `vyom` CLI
# ------------------------------------------------------------------
cat <<'EOF_B1' > /usr/bin/vyom-system-core
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_system_core.py "$@"
EOF_B1

cat <<'EOF_B2' > /usr/bin/vyom-kavach
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_kavach.py "$@"
EOF_B2

cat <<'EOF_B3' > /usr/bin/vyom-sandbox
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_sandbox.py "$@"
EOF_B3

cat <<'EOF_B4' > /usr/bin/vyom-data-nexus
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_data_nexus.py "$@"
EOF_B4

cat <<'EOF_B5' > /usr/bin/vyom-chameleon
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_chameleon.py "$@"
EOF_B5

cat <<'EOF_B6' > /usr/bin/vyom-media-forge
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_media_forge.py "$@"
EOF_B6

cat <<'EOF_B7' > /usr/bin/vyom-telemetry
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_telemetry.py "$@"
EOF_B7

cat <<'EOF_B8' > /usr/bin/vyom-updater
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_updater.py "$@"
EOF_B8

cat <<'EOF_B9' > /usr/bin/vyom-vault
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_vault.py "$@"
EOF_B9

cat <<'EOF_B10' > /usr/bin/vyom-welcome
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_welcome.py "$@"
EOF_B10

cat <<'EOF_B11' > /usr/bin/vyom-atmosphere
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_atmosphere.py "$@"
EOF_B11

cat <<'EOF_B12' > /usr/bin/vyom-shell-daemon
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_shell_daemon.py "$@"
EOF_B12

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

# Unified Power-User CLI: `vyom status | layout | mode | atmosphere | sandbox | scan | vault | rollback`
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
  layout)
    python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_layouts import apply_layout; apply_layout('${1:-horizon}', True)"
    ;;
  mode)
    python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_layouts import apply_life_mode; apply_life_mode('${1:-focus}')"
    ;;
  atmosphere)
    exec /usr/bin/vyom-atmosphere "${1:-auto}"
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
  rollback)
    python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_layouts import restore_safe_snapshot; print('Rolled back:', restore_safe_snapshot())"
    ;;
  *)
    echo "Vyom OS v3.0.0 Eternity CLI"
    echo "Usage: vyom <status|layout [horizon|windows|macos|zen]|mode [focus|engineering|gaming|study|zen]|atmosphere [auto|dawn|midday|dusk|midnight|rain]|sandbox <file>|scan <file>|vault|rollback>"
    ;;
esac
EOF_CLI

chmod +x /usr/bin/vyom /usr/bin/vyom-*

# ------------------------------------------------------------------
# Background Autostart Daemons (Pulse Shell, Kavach Sentinel, Living Sky)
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

# ------------------------------------------------------------------
# All 12 Sculpted Desktop Entries (Zero Gimmicks — Every Icon Opens Real Software)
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
GenericName=Layout Morph & Living Atmosphere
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
Name=Media Forge
GenericName=Bio-Acoustic Soundscapes & Media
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

cat <<'EOF_DWEL' > /usr/share/applications/vyom-welcome.desktop
[Desktop Entry]
Type=Application
Name=Vyom Setup Wizard
GenericName=First-Boot Studio Configuration
Exec=/usr/bin/vyom-welcome
Icon=/usr/share/vyom/icons/07-life-modes.png
Categories=System;
EOF_DWEL

# Top-Level KIO Context Menus (Desktop + Any File Right-Click!)
cat <<'EOF_KIO1' > /usr/share/kio/servicemenus/vyom-desktop-actions.desktop
[Desktop Entry]
Type=Service
MimeType=inode/directory;
Actions=VyomChameleon;VyomCore;VyomKavach;VyomQuick;VyomTerm;VyomKDE;
X-KDE-Priority=TopLevel

[Desktop Action VyomChameleon]
Name=Chameleon Studio (Morph & Living Sky)
Icon=/usr/share/vyom/icons/06-chameleon-studio.png
Exec=/usr/bin/vyom-chameleon

[Desktop Action VyomCore]
Name=Open Vyom Core Settings
Icon=/usr/share/vyom/icons/01-vyom-core.png
Exec=/usr/bin/vyom-system-core

[Desktop Action VyomKavach]
Name=Kavach Immune Shield
Icon=/usr/share/vyom/icons/02-kavach-shield.png
Exec=/usr/bin/vyom-kavach

[Desktop Action VyomQuick]
Name=Vyom Quick Context Menu
Icon=/usr/share/vyom/icons/07-life-modes.png
Exec=/usr/bin/vyom-context-menu

[Desktop Action VyomTerm]
Name=Open Terminal Here
Icon=/usr/share/vyom/icons/05-terminal.png
Exec=konsole --workdir %f

[Desktop Action VyomKDE]
Name=Advanced Linux / KDE Settings
Icon=preferences-system
Exec=systemsettings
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
# vyom-apply-ui v3.0.0 — Applies Living Atmosphere, Spatial Horizon,
# Left-Edge Icons, Daemons & First-Boot Setup Wizard
# ------------------------------------------------------------------
cat <<'EOF_APPLY_UI' > /usr/bin/vyom-apply-ui
#!/usr/bin/env bash
set -euo pipefail

TARGET_REV="3.0.0"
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

# Eliminate stock "Plasma Made by KDE" post-login loading splash
kwriteconfig6 --file ksplashrc --group KSplash --key Engine "none"
kwriteconfig6 --file ksplashrc --group KSplash --key Theme "None"
mkdir -p "$HOME/.config/kdedefaults"
printf '[KSplash]\nEngine=none\nTheme=None\n' > "$HOME/.config/kdedefaults/ksplashrc"

# Hide Vyom Pulse launcher from taskbar thumbnails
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

[General]
count=1
rules=1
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

# Zero-Lag VM Detection & Klassy Win11 Buttons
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

# Strip KDE stock desktop right-click actions so Vyom actions lead
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "add panel" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "add widgets" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "configure" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "configure shortcuts" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "manage containments" false

# Force Vertical Left-Edge Desktop Icon Arrangement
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

# Apply Spatial Horizon Layout + Living Atmosphere
python3 -c "import sys; sys.path.insert(0,'/usr/lib/vyom'); from vyom_layouts import apply_layout; apply_layout('horizon', False)" >/dev/null 2>&1 || true
/usr/bin/vyom-atmosphere >/dev/null 2>&1 || true

# Launch all 3 resident background daemons cleanly
pkill -f vyom_shell_daemon.py >/dev/null 2>&1 || true
pkill -f vyom_kavach.py >/dev/null 2>&1 || true
pkill -f vyom_atmosphere.py >/dev/null 2>&1 || true
nohup /usr/bin/vyom-shell-daemon >/dev/null 2>&1 &
nohup /usr/bin/vyom-kavach --daemon >/dev/null 2>&1 &
nohup /usr/bin/vyom-atmosphere --daemon >/dev/null 2>&1 &

mkdir -p "$(dirname "$STATE_FILE")"
echo "$TARGET_REV" > "$STATE_FILE"

sleep 1
systemctl --user restart plasma-plasmashell.service >/dev/null 2>&1 || true

# Launch First-Boot Studio Setup Wizard once so the user chooses their preferred layout
if ! grep -q '"welcome_done": true' "$HOME/.config/vyom/ui_settings.json" 2>/dev/null; then
    (sleep 4 && nohup /usr/bin/vyom-welcome >/dev/null 2>&1 &)
fi
EOF_APPLY_UI

chmod +x /usr/bin/vyom /usr/bin/vyom-*

if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme vyom || true
fi

gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
gtk-update-icon-cache -f /usr/share/icons/Papirus-Dark >/dev/null 2>&1 || true
update-desktop-database /usr/share/applications >/dev/null 2>&1 || true

echo "==================================================================="
echo "  Vyom OS v3.0.0 ETERNITY EDITION installed cleanly!"
echo "==================================================================="
