#!/usr/bin/env bash
set -euo pipefail

echo "================================================================="
echo "  Vyom OS v2.3.0 Installer — Native Updater, Dynamic 3D VFX,"
echo "  Pure Qt6 SDDM Login, Native System Core & Overhauled Data Nexus"
echo "================================================================="

mkdir -p /usr/lib/vyom /usr/share/vyom/assets /usr/share/applications
mkdir -p /usr/share/plymouth/themes/vyom /usr/share/sddm/themes/vyom-obsidian
mkdir -p /usr/share/kio/servicemenus /etc/plymouth /etc/sddm.conf.d /etc/xdg/klassy /etc/xdg/autostart

# ------------------------------------------------------------------
# 1. Release Branding, Klassy Win11 Preset & Skip KDE Login Splash
# ------------------------------------------------------------------
cat <<'EOF_RELEASE' > /etc/vyom-release
VYOM_NAME="Vyom OS"
VYOM_VERSION="2.3.0"
VYOM_CODENAME="Obsidian Glass"
VYOM_UI_REVISION="2026.12.29-v230"
EOF_RELEASE

cat <<'EOF_ABOUT' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/vyom/assets/vyom-logo.png
Website=https://github.com/shiv1008/vyom-os
Variant=Obsidian Glass (v2.3.0)
EOF_ABOUT

# Disable the stock "Plasma Made by KDE" post-login loading splash system-wide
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
# 2. Dynamic Auto-Centered 3D VFX Plymouth Script (Boot / Restart / Shutdown)
#    Recalculates Window.GetWidth()/GetHeight() on every resolution change!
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
Description=Vyom OS v2.3.0 Dynamic Auto-Centered 3D VFX Boot, Restart & Shutdown Splash
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/vyom
ScriptFile=/usr/share/plymouth/themes/vyom/vyom.script
EOF_PLYMOUTH

cat <<'EOF_PLYMOUTH_SCRIPT' > /usr/share/plymouth/themes/vyom/vyom.script
# Vyom OS v2.3.0 — Dynamically Auto-Centered & Mode-Distinct 3D VFX Splash
Window.SetBackgroundTopColor(0.0, 0.0, 0.0);
Window.SetBackgroundBottomColor(0.0, 0.0, 0.0);

mode = Plymouth.GetMode();

# Pick distinct mode palette & animations (Boot=Golden, Reboot=Cyan-Gold, Shutdown=Deep Ember)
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

flare_sp = Sprite(flare_img);
flare_sp.SetZ(2);

ring_outer_sp = Sprite(ring_outer_base);
ring_outer_sp.SetZ(4);

ring_inner_sp = Sprite(ring_inner_base);
ring_inner_sp.SetZ(6);

hero_sp = Sprite(hero_img);
hero_sp.SetZ(12);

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

t = 0;
angle_outer = 0;
angle_inner = 0;
intro = 0.0;

fun refresh_callback() {
    # Always re-center immediately if vmwgfx / KMS switches display resolution mid-boot!
    relayout();
    t += 0.06;

    if (mode == "shutdown") {
        angle_outer -= 0.012;
        angle_inner += 0.020;
        if (intro < 1.0) intro += 0.028;
        hero_alpha = 1.0 - (0.38 * intro);
        flare_alpha = 0.80 - (0.55 * intro);
    } else if (mode == "reboot") {
        angle_outer += 0.032;
        angle_inner -= 0.048;
        if (intro < 1.0) intro += 0.06;
        hero_alpha = intro;
        flare_alpha = 0.55 + 0.40 * Math.Sin(t * 2.8);
    } else {
        angle_outer += 0.016;
        angle_inner -= 0.026;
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
        ex = cx + e[i].dx + 14 * Math.Sin(t + e[i].phase);
        ey = cy + e[i].dy;
        e[i].sp.SetX(ex);
        e[i].sp.SetY(ey);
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
# 3. Pure Qt6 SDDM Login Theme + Proper Precedence (zz-vyom.conf!)
#    Fixes Fedora's kde_settings.conf override AND removes legacy SddmComponents 2.0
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
Description=Vyom OS v2.3.0 Pure Qt6 Himalayan Twilight Obsidian Glass Login
Author=Vyom OS
Version=2.3.0
MainScript=Main.qml
ConfigFile=theme.conf
QtVersion=6
EOF_SDDM_META

cat <<'EOF_SDDM_TCONF' > /usr/share/sddm/themes/vyom-obsidian/theme.conf
[General]
background=/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png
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
        source: "/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"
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

    // Large Top Clock & Date
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.11
        spacing: 4

        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(new Date(), "hh:mm")
            color: "#F8FAFC"
            font.pixelSize: 84
            font.weight: Font.DemiBold
        }
        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
            color: "#E2E8F0"
            font.pixelSize: 21
        }
        Timer {
            interval: 1000; running: true; repeat: true
            onTriggered: {
                clockText.text = Qt.formatTime(new Date(), "hh:mm");
                dateText.text = Qt.formatDate(new Date(), "dddd, MMMM d");
            }
        }
    }

    // Centered Obsidian Glass Auth Capsule
    Rectangle {
        id: capsule
        width: 360
        height: 330
        radius: 24
        color: "#DC0E1420"
        border.color: "#F59E0B"
        border.width: 1.5
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 80

        Column {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 13

            Image {
                width: 68; height: 68
                anchors.horizontalCenter: parent.horizontalCenter
                source: "/usr/share/sddm/themes/vyom-obsidian/vyom-logo.png"
                fillMode: Image.PreserveAspectFit
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "VYOM OS"
                color: "#FBBF24"
                font.pixelSize: 12
                font.bold: true
                font.letterSpacing: 3.5
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.currentUser
                color: "#F8FAFC"
                font.pixelSize: 22
                font.bold: true
            }

            Rectangle {
                width: parent.width
                height: 44
                radius: 22
                color: "#F0161F30"
                border.color: passField.activeFocus ? "#FBBF24" : "#475569"
                border.width: 1.5

                TextInput {
                    id: passField
                    anchors.left: parent.left
                    anchors.right: goBtn.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 16
                    anchors.rightMargin: 8
                    color: "#F8FAFC"
                    echoMode: TextInput.Password
                    font.pixelSize: 15
                    focus: true
                    Keys.onReturnPressed: sddm.login(root.currentUser, passField.text, root.sessionIndex)
                    Keys.onEnterPressed: sddm.login(root.currentUser, passField.text, root.sessionIndex)
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Enter password"
                    color: "#64748B"
                    font.pixelSize: 14
                    visible: passField.text.length === 0
                }

                Rectangle {
                    id: goBtn
                    width: 34; height: 34; radius: 17
                    anchors.right: parent.right
                    anchors.rightMargin: 5
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#F59E0B"
                    Text {
                        anchors.centerIn: parent
                        text: "→"
                        color: "#0B0E14"
                        font.pixelSize: 18
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: sddm.login(root.currentUser, passField.text, root.sessionIndex)
                    }
                }
            }

            Text {
                id: errMsg
                anchors.horizontalCenter: parent.horizontalCenter
                text: ""
                color: "#F87171"
                font.pixelSize: 12
            }
        }
    }

    // Bottom-Right Power Bar
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 28
        spacing: 12

        Repeater {
            model: [
                { label: "Sleep", action: "suspend" },
                { label: "Restart", action: "reboot" },
                { label: "Power Off", action: "poweroff" }
            ]
            Rectangle {
                width: 90; height: 34; radius: 17
                color: "#D0141B29"
                border.color: "#475569"
                border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: modelData.label
                    color: "#E2E8F0"
                    font.pixelSize: 12
                    font.bold: true
                }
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
        function onLoginFailed() {
            errMsg.text = "Incorrect password — try again";
            passField.text = "";
            passField.focus = true;
        }
    }

    Component.onCompleted: passField.forceActiveFocus()
}
EOF_SDDM_QML

chmod -R a+rX /usr/share/sddm/themes/vyom-obsidian

# ------------------------------------------------------------------
# 4. Process Emblem, Mode-Distinct Plymouth VFX & 6 Custom Icons
# ------------------------------------------------------------------
cat <<'EOF_ASSETS_PY' > /usr/lib/vyom/process_assets.py
#!/usr/bin/env python3
"""Vyom OS v2.3.0 Asset & Distinct 3D VFX Plymouth Generator.
- Processes 32533.png into watermark-free transparent emblem for Dock, Login, Apps & About.
- Processes 32577.png into clean hero centerpiece for Plymouth.
- Generates DISTINCT 3D VFX layers for Startup (Golden Sunrise), Restart (Cyan-Gold Core Pulse),
  and Shutdown (Deep Ember Collapse).
- Generates crisp Obsidian Glass & Amber PNG icons for all Dock & Desktop shortcuts."""
import math
import os
from collections import deque
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ASSETS_DIR = "/usr/share/vyom/assets"
PLYMOUTH_DIR = "/usr/share/plymouth/themes/vyom"
os.makedirs(ASSETS_DIR, exist_ok=True)
os.makedirs(PLYMOUTH_DIR, exist_ok=True)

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
    start = full.crop((m, m, W - m, H - m))
    return full, start


def save_emblem_targets(full_rgba, start_rgba):
    targets = [
        ("/usr/share/vyom/assets/vyom-logo.png", full_rgba, 512),
        ("/usr/share/vyom/assets/vyom-emblem.png", full_rgba, 512),
        ("/usr/share/vyom/assets/vyom-logo-start.png", start_rgba, 256),
        ("/usr/share/vyom/assets/vyom-logo-boot.png", full_rgba, 360),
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
    im = Image.new("RGBA", (680, 44), (0, 0, 0, 0))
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
    d.text((340 - tw // 2, 22 - th // 2), text, font=fnt, fill=(*color_rgb, 255))
    im.save(out_path, "PNG", optimize=True)


def build_plymouth_vfx_layers(full_rgba, hero_src):
    # 1. Hero centerpiece (920x518 — fits cleanly on 1280x720, 1920x1080, and 4K alike)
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
            emb = full_rgba.resize((330, 330), Image.Resampling.LANCZOS)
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
    if full_rgba is not None:
        full_rgba.resize((340, 340), Image.Resampling.LANCZOS).save(os.path.join(PLYMOUTH_DIR, "logo.png"), "PNG", optimize=True)

    # 2. Boot VFX Layers (Warm Golden Sunrise)
    _make_ring(440, 196, 174, (245, 158, 11, 130), (254, 240, 138, 230), (15, 135, 255), step=5).save(
        os.path.join(PLYMOUTH_DIR, "ring_inner.png"), "PNG", optimize=True
    )
    _make_ring(540, 250, 232, (245, 158, 11, 85), (251, 191, 36, 185), (0, 90, 180, 270), step=10).save(
        os.path.join(PLYMOUTH_DIR, "ring_outer.png"), "PNG", optimize=True
    )
    _make_radial_flare(500, (255, 186, 62), 145.0, 2.5).save(os.path.join(PLYMOUTH_DIR, "flare.png"), "PNG", optimize=True)
    _make_radial_flare(18, (255, 215, 115), 240.0, 1.8).save(os.path.join(PLYMOUTH_DIR, "ember.png"), "PNG", optimize=True)

    # 3. Restart VFX Layers (High-Energy Cyan-Gold Core Pulse)
    _make_ring(440, 196, 174, (56, 189, 248, 150), (125, 211, 252, 235), (0, 120, 240), step=6).save(
        os.path.join(PLYMOUTH_DIR, "ring_reboot.png"), "PNG", optimize=True
    )
    _make_radial_flare(500, (56, 189, 248), 135.0, 2.4).save(os.path.join(PLYMOUTH_DIR, "flare_reboot.png"), "PNG", optimize=True)
    _make_radial_flare(18, (125, 211, 252), 240.0, 1.8).save(os.path.join(PLYMOUTH_DIR, "ember_reboot.png"), "PNG", optimize=True)

    # 4. Shutdown VFX Layers (Deep Crimson-Amber Slumber Collapse)
    _make_ring(440, 196, 174, (234, 88, 12, 130), (249, 115, 22, 210), (45, 165, 285), step=8).save(
        os.path.join(PLYMOUTH_DIR, "ring_shutdown.png"), "PNG", optimize=True
    )
    _make_radial_flare(500, (220, 68, 38), 145.0, 2.6).save(os.path.join(PLYMOUTH_DIR, "flare_shutdown.png"), "PNG", optimize=True)
    _make_radial_flare(18, (251, 146, 60), 235.0, 1.8).save(os.path.join(PLYMOUTH_DIR, "ember_shutdown.png"), "PNG", optimize=True)

    # 5. Progress Bars & Pre-Rendered Crisp Status Banners (large, ultra-sharp text!)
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

    _render_status_banner("AWAKENING VYOM OS  •  OPENING WORKSPACE", (251, 191, 36), os.path.join(PLYMOUTH_DIR, "txt_boot.png"))
    _render_status_banner("REINITIALIZING VYOM CORE  •  RESTARTING", (125, 211, 252), os.path.join(PLYMOUTH_DIR, "txt_reboot.png"))
    _render_status_banner("ENTERING SLUMBER  •  SHUTTING DOWN", (251, 146, 60), os.path.join(PLYMOUTH_DIR, "txt_shutdown.png"))
    _render_status_banner("APPLYING VYOM SYSTEM UPDATE", (251, 191, 36), os.path.join(PLYMOUTH_DIR, "txt_updates.png"))


def generate_custom_icons():
    # 1. 9-Dot Amber Grid -> Vyom Prism
    im = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((16, 16, 240, 240), radius=54, fill=(20, 26, 38, 252), outline=(245, 158, 11, 245), width=8)
    for gx in (-52, 0, 52):
        for gy in (-52, 0, 52):
            cx, cy = 128 + gx, 128 + gy
            d.ellipse((cx - 16, cy - 16, cx + 16, cy + 16), fill=(251, 191, 36, 255))
    im.save(os.path.join(ASSETS_DIR, "vyom-app-canopy.png"), "PNG", optimize=True)

    # 2. System Core Gear
    im2 = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d2 = ImageDraw.Draw(im2)
    d2.rounded_rectangle((16, 16, 240, 240), radius=54, fill=(20, 26, 38, 252), outline=(148, 163, 184, 195), width=6)
    for ang in range(0, 360, 45):
        rad = math.radians(ang)
        tx, ty = 128 + int(64 * math.cos(rad)), 128 + int(64 * math.sin(rad))
        d2.ellipse((tx - 16, ty - 16, tx + 16, ty + 16), fill=(203, 213, 225, 255))
    d2.ellipse((70, 70, 186, 186), fill=(203, 213, 225, 255))
    d2.ellipse((96, 96, 160, 160), fill=(20, 26, 38, 255), outline=(245, 158, 11, 255), width=8)
    im2.save(os.path.join(ASSETS_DIR, "vyom-system-core.png"), "PNG", optimize=True)

    # 3. Data Nexus Golden Folder
    im3 = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d3 = ImageDraw.Draw(im3)
    d3.rounded_rectangle((16, 16, 240, 240), radius=54, fill=(20, 26, 38, 252), outline=(148, 163, 184, 195), width=6)
    d3.rounded_rectangle((52, 70, 128, 112), radius=14, fill=(217, 119, 6, 255))
    d3.rounded_rectangle((52, 92, 204, 192), radius=18, fill=(245, 158, 11, 255), outline=(254, 240, 138, 230), width=4)
    d3.line((76, 142, 180, 142), fill=(20, 26, 38, 210), width=6)
    im3.save(os.path.join(ASSETS_DIR, "vyom-data-nexus.png"), "PNG", optimize=True)

    # 4. Terminal (>_)
    im4 = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d4 = ImageDraw.Draw(im4)
    d4.rounded_rectangle((16, 16, 240, 240), radius=54, fill=(17, 23, 36, 252), outline=(148, 163, 184, 195), width=6)
    d4.rounded_rectangle((46, 56, 210, 200), radius=20, fill=(10, 14, 22, 255), outline=(71, 85, 105, 220), width=4)
    d4.line([(74, 96), (112, 128), (74, 160)], fill=(251, 191, 36, 255), width=14, joint="curve")
    d4.line([(126, 160), (180, 160)], fill=(248, 250, 252, 255), width=14)
    im4.save(os.path.join(ASSETS_DIR, "vyom-terminal.png"), "PNG", optimize=True)

    # 5. Update Shield
    im5 = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d5 = ImageDraw.Draw(im5)
    d5.rounded_rectangle((16, 16, 240, 240), radius=54, fill=(20, 26, 38, 252), outline=(245, 158, 11, 215), width=6)
    shield = [(128, 46), (194, 72), (186, 152), (128, 208), (70, 152), (62, 72)]
    d5.polygon(shield, fill=(245, 158, 11, 255), outline=(254, 240, 138, 240))
    d5.arc((92, 86, 164, 158), 35, 315, fill=(15, 23, 42, 255), width=12)
    d5.polygon([(156, 78), (176, 104), (146, 106)], fill=(15, 23, 42, 255))
    im5.save(os.path.join(ASSETS_DIR, "vyom-updater.png"), "PNG", optimize=True)

    # 6. Trash Orbit
    im6 = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d6 = ImageDraw.Draw(im6)
    d6.rounded_rectangle((16, 16, 240, 240), radius=54, fill=(20, 26, 38, 252), outline=(148, 163, 184, 185), width=6)
    d6.rounded_rectangle((74, 78, 182, 96), radius=6, fill=(203, 213, 225, 255))
    d6.rounded_rectangle((106, 60, 150, 78), radius=6, fill=(245, 158, 11, 255))
    d6.polygon([(82, 102), (174, 102), (162, 198), (94, 198)], fill=(100, 116, 139, 255), outline=(203, 213, 225, 235))
    for lx in (108, 128, 148):
        d6.line([(lx, 118), (lx, 182)], fill=(20, 26, 38, 210), width=7)
    im6.save(os.path.join(ASSETS_DIR, "vyom-trash.png"), "PNG", optimize=True)


emb_src = next((p for p in EMBLEM_CANDIDATES if os.path.isfile(p)), None)
hero_src = next((p for p in HERO_CANDIDATES if os.path.isfile(p)), None)

full_img = None
if emb_src:
    full_img, start_img = process_square_emblem(emb_src)
    save_emblem_targets(full_img, start_img)
    print(f"[Vyom Assets] Processed emblem: {emb_src}")
else:
    print("[Vyom Assets] Emblem source not found; keeping existing if present.")

build_plymouth_vfx_layers(full_img, hero_src)
print(f"[Vyom VFX] Built distinct Boot/Restart/Shutdown Plymouth VFX layers (hero={hero_src or 'procedural'}).")

generate_custom_icons()
print("[Vyom Icons] Generated all 6 Obsidian Glass dock & desktop icons.")

EOF_ASSETS_PY
python3 /usr/lib/vyom/process_assets.py || true

# ------------------------------------------------------------------
# 5. Install Vyom Core Python Library, Native Updater, Daemon & Apps
# ------------------------------------------------------------------
cat <<'EOF_COMMON_PY' > /usr/lib/vyom/vyom_common.py
#!/usr/bin/env python3
"""Shared Obsidian Glass & Amber styling, inline SVG icons, primed telemetry, and IPC helpers (v2.3.0)."""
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
    psutil.cpu_percent(interval=None)  # Prime CPU delta immediately so it never stays stuck at 0%
except Exception:
    psutil = None

VYOM_VERSION = "2.3.0"
LOGO_PATH = "/usr/share/vyom/assets/vyom-logo.png"
START_LOGO_PATH = "/usr/share/vyom/assets/vyom-logo-start.png"
WALLPAPER_PATH = "/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"
SOCK_PATH = f"/tmp/vyom-shell-{os.getuid()}.sock"

STATE_DIR = Path.home() / ".config" / "vyom"
STATE_DIR.mkdir(parents=True, exist_ok=True)
SETTINGS_FILE = STATE_DIR / "ui_settings.json"
TAGS_FILE = STATE_DIR / "data_nexus_tags.json"
MARG_FILE = Path.home() / ".config" / "vyom-marg-mode"

DEFAULT_UI_SETTINGS = {
    "marg_mode": "tapas",
    "icon_theme": "Papirus-Dark",
    "icon_style": "celestial",
    "accent": "#F59E0B",
    "glass_opacity": 82,
    "corner_radius": 14,
    "font_size": 10,
    "start_style": "prism",  # "prism" (clean split-rail hub) or "portal" (orbital)
}

# System/dev utilities hidden from default All-Apps view unless explicitly searched
NOISE_APP_KEYWORDS = (
    "accessibility", "inspector", "emoji", "kwallet", "avahi", "ibus",
    "qt5", "qt6", "assistant", "designer", "linguist", "qdbus", "wayland",
    "xwayland", "cmake", "kdebug", "drkonqi", "kmenuedit", "knetattach",
    "ktelnet", "org.kde.kfontview", "org.kde.kinfocenter", "bssh", "bvnc",
    "qv4l2", "qvidcap", "lstopo", "malcontent", "selinux", "troubleshoot",
)

SVG_ICONS = {
    "kailash": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 19L10 6l4 7 3-4 4 10H3z"/><path d="M9.5 11l1.5 1.5L13 10"/></svg>',
    "tapas": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg>',
    "dhyan": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="5" r="2.2"/><path d="M7 19c1.5-2 3.2-3 5-3s3.5 1 5 3"/><path d="M5 16c2-1 4-2 7-2s5 1 7 2"/><path d="M12 8v5"/></svg>',
    "lock": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>',
    "restart": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M21 12a9 9 0 1 1-2.6-6.4"/><polyline points="21 3 21 9 15 9"/></svg>',
    "power": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M12 2v10"/><path d="M6.4 6.4a8 8 0 1 0 11.2 0"/></svg>',
    "cpu": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="6" y="6" width="12" height="12" rx="2"/><rect x="9" y="9" width="6" height="6"/><path d="M9 2v4M15 2v4M9 18v4M15 18v4M2 9h4M2 15h4M18 9h4M18 15h4"/></svg>',
    "ram": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="3" y="7" width="18" height="10" rx="2"/><path d="M7 17v3M12 17v3M17 17v3M7 11h2M11 11h2M15 11h2"/></svg>',
    "disk": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><ellipse cx="12" cy="6" rx="8" ry="3"/><path d="M4 6v12c0 1.7 3.6 3 8 3s8-1.3 8-3V6"/><path d="M4 12c0 1.7 3.6 3 8 3s8-1.3 8-3"/></svg>',
    "folder": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/></svg>',
    "file": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>',
    "star": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linejoin="round"><polygon points="12 2 15 9 22 9.5 16.5 14 18.2 21 12 17.3 5.8 21 7.5 14 2 9.5 9 9 12 2"/></svg>',
    "tag": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L2 12V2h10l8.6 8.6a2 2 0 0 1 0 2.8z"/><circle cx="7" cy="7" r="1.5" fill="{c}"/></svg>',
    "gear": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.6 1.6 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.6 1.6 0 0 0-1.8-.3 1.6 1.6 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.6 1.6 0 0 0-1-1.5 1.6 1.6 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.6 1.6 0 0 0 .3-1.8 1.6 1.6 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.6 1.6 0 0 0 1.5-1 1.6 1.6 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.6 1.6 0 0 0 1.8.3h.1a1.6 1.6 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.6 1.6 0 0 0 1 1.5 1.6 1.6 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.6 1.6 0 0 0-.3 1.8v.1a1.6 1.6 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.6 1.6 0 0 0-1.5 1z"/></svg>',
    "terminal": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="3" y="4" width="18" height="16" rx="3"/><polyline points="7 10 10 12.5 7 15"/><line x1="12" y1="15" x2="17" y2="15"/></svg>',
    "shield": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M12 2l8 4v6c0 5-3.4 9.4-8 10-4.6-.6-8-5-8-10V6l8-4z"/><polyline points="9 12 11.2 14.2 15.5 9.8"/></svg>',
    "clock": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><polyline points="12 7 12 12 15 14"/></svg>',
    "trash": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><polyline points="3 6 5 6 21 6"/><path d="M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2"/><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/></svg>',
    "open": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>',
    "wifi": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M5 12.55a11 11 0 0 1 14.08 0"/><path d="M1.42 9a16 16 0 0 1 21.16 0"/><path d="M8.53 16.11a6 6 0 0 1 6.95 0"/><circle cx="12" cy="20" r="1" fill="{c}"/></svg>',
    "volume": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M15.54 8.46a5 5 0 0 1 0 7.07"/><path d="M19.07 4.93a10 10 0 0 1 0 14.14"/></svg>',
    "bell": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>',
    "display": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg>',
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
QScrollArea {
    background: transparent;
    border: none;
}
QScrollBar:vertical {
    background: #0D121B;
    width: 7px;
    border-radius: 3px;
}
QScrollBar::handle:vertical {
    background: rgba(245, 158, 11, 0.48);
    min-height: 28px;
    border-radius: 3px;
}
QScrollBar::handle:vertical:hover {
    background: #F59E0B;
}
QScrollBar::add-line:vertical, QScrollBar::sub-line:vertical,
QScrollBar::add-line:horizontal, QScrollBar::sub-line:horizontal {
    height: 0px;
    width: 0px;
}
QLineEdit {
    background: #101622;
    border: 1.5px solid rgba(245, 158, 11, 0.42);
    border-radius: 17px;
    padding: 7px 14px;
    color: #F8FAFC;
    selection-background-color: #F59E0B;
    selection-color: #0B0E14;
}
QLineEdit:focus {
    border: 1.5px solid #FBBF24;
    background: #141C2B;
}
QPushButton {
    background: #141B29;
    border: 1px solid #263145;
    border-radius: 10px;
    padding: 7px 12px;
    color: #E2E8F0;
}
QPushButton:hover {
    background: #251F14;
    border: 1px solid #F59E0B;
    color: #FFFFFF;
}
QPushButton:pressed {
    background: #3B2B12;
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
QPushButton[danger="true"] {
    background: #2A1418;
    border: 1px solid #EF4444;
    color: #FCA5A5;
    font-weight: 600;
}
QPushButton[danger="true"]:hover {
    background: #DC2626;
    color: #FFFFFF;
}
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
QSlider::groove:horizontal {
    height: 5px;
    background: #253045;
    border-radius: 3px;
}
QSlider::sub-page:horizontal {
    background: #F59E0B;
    border-radius: 3px;
}
QSlider::handle:horizontal {
    background: #FBBF24;
    border: 2px solid #0B0E14;
    width: 15px;
    height: 15px;
    margin: -5px 0;
    border-radius: 8px;
}
QComboBox {
    background: #131A26;
    border: 1px solid #29354B;
    border-radius: 10px;
    padding: 5px 10px;
    color: #F8FAFC;
}
QComboBox QAbstractItemView {
    background: #121824;
    border: 1px solid #F59E0B;
    selection-background-color: #F59E0B;
    selection-color: #0B0E14;
}
QPlainTextEdit {
    background: #090C12;
    border: 1px solid #242F44;
    border-radius: 10px;
    color: #CBD5E1;
    font-family: monospace;
    font-size: 11px;
    padding: 8px;
}
QTreeWidget {
    background: transparent;
    border: none;
    outline: none;
    color: #E2E8F0;
}
QTreeWidget::item {
    padding: 7px 6px;
    border-radius: 8px;
}
QTreeWidget::item:hover {
    background: #1C2333;
}
QTreeWidget::item:selected {
    background: #2D2212;
    color: #FCD34D;
}
QHeaderView::section {
    background: #121824;
    color: #94A3B8;
    border: none;
    border-bottom: 1px solid #263145;
    padding: 6px 8px;
    font-weight: 700;
    font-size: 11px;
}
"""


class ObsidianTitleBar(QFrame):
    """Frameless draggable titlebar with Windows 11 (— ▢ ✕) buttons."""

    def __init__(self, parent_win: QWidget, title: str, subtitle: str = "", extra_widget: QWidget = None):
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
        if os.path.isfile(LOGO_PATH):
            logo.setPixmap(QPixmap(LOGO_PATH).scaled(32, 32, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        lay.addWidget(logo)

        t_lbl = QLabel(title)
        t_lbl.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 15.5px; letter-spacing: 0.8px; border: none;")
        lay.addWidget(t_lbl)

        if subtitle:
            s_lbl = QLabel(f"•  {subtitle}")
            s_lbl.setStyleSheet("color: #94A3B8; font-size: 11px; border: none;")
            lay.addWidget(s_lbl)

        lay.addStretch()

        if extra_widget is not None:
            lay.addWidget(extra_widget)

        btn_base = """
            QPushButton {
                background: transparent; border: none; border-radius: 8px;
                color: #CBD5E1; font-size: 13px; font-weight: 600; padding: 0px;
            }
            QPushButton:hover { background: rgba(148, 163, 184, 0.22); color: #FFFFFF; }
        """
        close_qss = """
            QPushButton {
                background: transparent; border: none; border-radius: 8px;
                color: #E2E8F0; font-size: 13px; font-weight: 700; padding: 0px;
            }
            QPushButton:hover { background: #DC2626; color: #FFFFFF; }
        """
        for sym, cb, qss in (
            ("—", parent_win.showMinimized, btn_base),
            ("▢", self._toggle_max, btn_base),
            ("✕", parent_win.close, close_qss),
        ):
            b = QPushButton(sym)
            b.setFixedSize(36, 30)
            b.setStyleSheet(qss)
            b.clicked.connect(cb)
            lay.addWidget(b)

    def _toggle_max(self):
        if self.parent_win.isMaximized():
            self.parent_win.showNormal()
        else:
            self.parent_win.showMaximized()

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
    cpu, ram, temp = 8, 30, 42
    disk_used_gb, disk_total_gb, disk_pct = 0.0, 1.0, 0
    cpu_model, ram_total_gb = "Vyom Workstation CPU", 8.0

    if psutil:
        try:
            cval = psutil.cpu_percent(interval=None)
            if cval <= 0.1:
                # Fallback to 1-min load ratio if instant delta returned 0
                try:
                    l1 = os.getloadavg()[0]
                    cores = max(1, os.cpu_count() or 1)
                    cval = min(100.0, max(1.0, (l1 / cores) * 100.0))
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
        "cpu": cpu,
        "ram": ram,
        "temp": temp,
        "disk_used_gb": disk_used_gb,
        "disk_total_gb": disk_total_gb,
        "disk_pct": disk_pct,
        "cpu_model": cpu_model,
        "ram_total_gb": ram_total_gb,
        "marg_mode": load_ui_settings().get("marg_mode", "tapas").upper(),
    }


def _map_vyom_category(cats: str, name: str) -> str:
    cl = (cats + " " + name).lower()
    if any(k in cl for k in ("audio", "video", "music", "photo", "player", "media")):
        return "Media"
    if any(k in cl for k in ("development", "graphics", "office", "ide", "code", "blender", "gimp", "krita", "writer")):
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
                is_noise = any(kw in low_check for kw in NOISE_APP_KEYWORDS)
                seen.add(df.name)
                apps.append({
                    "id": df.name,
                    "name": name,
                    "comment": comment[:36],
                    "exec": exec_cmd,
                    "icon": icon,
                    "category": _map_vyom_category(cats, name),
                    "is_noise": is_noise,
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

EOF_COMMON_PY

cat <<'EOF_UPDATER_PY' > /usr/lib/vyom/vyom_updater.py
#!/usr/bin/env python3
"""Vyom OS Updater v2.3.0 — Native Frameless Obsidian Glass bootc Upgrade & Rollback Manager."""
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
from vyom_common import (
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    VYOM_VERSION,
    svg_icon,
)


class RunnerSignals(QObject):
    line = Signal(str)
    done = Signal(int, str)


class VyomUpdaterWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom OS Update")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(740, 520)
        self.busy = False
        self.signals = RunnerSignals()
        self.signals.line.connect(self._append_log)
        self.signals.done.connect(self._on_done)
        self._build_ui()
        self._load_status()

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

        root.addWidget(ObsidianTitleBar(self, "VYOM OS UPDATE", f"Atomic bootc Manager • v{VYOM_VERSION}"))

        body = QVBoxLayout()
        body.setContentsMargins(18, 4, 18, 0)
        body.setSpacing(12)

        # Status Card
        card = QFrame()
        card.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 14px; }")
        cl = QHBoxLayout(card)
        cl.setContentsMargins(16, 14, 16, 14)

        left = QVBoxLayout()
        self.status_title = QLabel(f"Vyom OS v{VYOM_VERSION} (Obsidian Glass)")
        self.status_title.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 16px; border: none;")
        self.status_sub = QLabel("Checking atomic deployment status...")
        self.status_sub.setStyleSheet("color: #94A3B8; font-size: 11.5px; border: none;")
        left.addWidget(self.status_title)
        left.addWidget(self.status_sub)
        cl.addLayout(left, 1)

        self.reboot_btn = QPushButton("  Restart to Apply")
        self.reboot_btn.setIcon(svg_icon("restart", "#0B0E14", 16))
        self.reboot_btn.setProperty("accent", True)
        self.reboot_btn.setVisible(False)
        self.reboot_btn.clicked.connect(lambda: subprocess.Popen(["systemctl", "reboot"]))
        cl.addWidget(self.reboot_btn)
        body.addWidget(card)

        # Action Row
        arow = QHBoxLayout()
        arow.setSpacing(10)

        self.btn_check = QPushButton("  Check for Updates")
        self.btn_check.setIcon(svg_icon("shield", "#FBBF24", 16))
        self.btn_check.clicked.connect(self._check_updates)
        arow.addWidget(self.btn_check)

        self.btn_upgrade = QPushButton("  Download & Install Update")
        self.btn_upgrade.setIcon(svg_icon("open", "#0B0E14", 16))
        self.btn_upgrade.setProperty("accent", True)
        self.btn_upgrade.clicked.connect(self._run_upgrade)
        arow.addWidget(self.btn_upgrade)

        self.btn_rollback = QPushButton("  Rollback Previous Build")
        self.btn_rollback.setIcon(svg_icon("restart", "#FCA5A5", 16))
        self.btn_rollback.setProperty("danger", True)
        self.btn_rollback.clicked.connect(self._run_rollback)
        arow.addWidget(self.btn_rollback)
        body.addLayout(arow)

        # Progress bar
        self.prog = QProgressBar()
        self.prog.setFixedHeight(7)
        self.prog.setTextVisible(False)
        self.prog.setRange(0, 100)
        self.prog.setValue(0)
        self.prog.setStyleSheet("QProgressBar { background: #1A2233; border-radius: 3px; } QProgressBar::chunk { background: #F59E0B; border-radius: 3px; }")
        body.addWidget(self.prog)

        # Live Console Output
        lbl = QLabel("LIVE SYSTEM STREAM")
        lbl.setStyleSheet("color: #64748B; font-size: 10px; font-weight: 800; letter-spacing: 0.8px;")
        body.addWidget(lbl)

        self.log = QPlainTextEdit()
        self.log.setReadOnly(True)
        body.addWidget(self.log, 1)

        root.addLayout(body, 1)

    def _set_busy(self, flag: bool):
        self.busy = flag
        for b in (self.btn_check, self.btn_upgrade, self.btn_rollback):
            b.setEnabled(not flag)
        if flag:
            self.prog.setRange(0, 0)
        else:
            self.prog.setRange(0, 100)
            self.prog.setValue(100)

    def _append_log(self, text: str):
        self.log.appendPlainText(text.rstrip())

    def _run_cmd(self, cmd: list, action_name: str):
        if self.busy:
            return
        self._set_busy(True)
        self.log.clear()
        self._append_log(f"$ {' '.join(cmd)}")

        def worker():
            try:
                proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, bufsize=1)
                for line in proc.stdout:
                    self.signals.line.emit(line)
                rc = proc.wait()
                self.signals.done.emit(rc, action_name)
            except Exception as e:
                self.signals.line.emit(f"Error: {e}")
                self.signals.done.emit(1, action_name)

        threading.Thread(target=worker, daemon=True).start()

    def _on_done(self, rc: int, action: str):
        self._set_busy(False)
        if action == "status":
            self.prog.setValue(0)
            txt = self.log.toPlainText()
            if "ghcr.io/shiv1008/vyom-os" in txt:
                self.status_sub.setText("Connected to ghcr.io/shiv1008/vyom-os:latest  •  Signed Atomic Image")
            else:
                self.status_sub.setText("Atomic Fedora Kinoite / bootc deployment active")
            return

        if rc == 0:
            if action == "check":
                self.status_sub.setText("Check completed — review output below.")
            elif action == "upgrade":
                self.status_sub.setText("Update downloaded and staged! Click 'Restart to Apply' to boot into the new version.")
                self.reboot_btn.setVisible(True)
            elif action == "rollback":
                self.status_sub.setText("Previous build staged for rollback! Restart to switch back.")
                self.reboot_btn.setVisible(True)
        else:
            self.status_sub.setText(f"{action.capitalize()} exited with code {rc} (check log below).")

    def _load_status(self):
        self._run_cmd(["bootc", "status"], "status")

    def _check_updates(self):
        self._run_cmd(["pkexec", "bootc", "upgrade", "--check"], "check")

    def _run_upgrade(self):
        self._run_cmd(["pkexec", "bootc", "upgrade"], "upgrade")

    def _run_rollback(self):
        reply = QMessageBox.question(
            self,
            "Rollback Vyom OS",
            "Stage the previous Vyom OS deployment for rollback on next reboot?",
            QMessageBox.Yes | QMessageBox.No,
        )
        if reply == QMessageBox.Yes:
            self._run_cmd(["pkexec", "bootc", "rollback"], "rollback")


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomUpdaterWindow()
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_UPDATER_PY

cat <<'EOF_DAEMON_PY' > /usr/lib/vyom/vyom_shell_daemon.py
#!/usr/bin/env python3
"""Vyom Shell Daemon v2.3.0 — Instant (<30ms) toggle for:
  1. Vyom Prism Split-Rail Start Menu (clean, modern, hides system/dev noise unless searched)
  2. Vyom Nexus Portal (compact floating orbital launcher — switchable in System Core)
  3. Custom Vyom Desktop Right-Click Context Menu
  Never leaks into taskbar thumbnails (Qt.Tool + KWin skipTaskbar rules)."""
import os
import socket
import subprocess
import sys
import threading
import time
from pathlib import Path

from PySide6.QtCore import Qt, QTimer, QPointF, QRectF, QSize, QObject, Signal
from PySide6.QtGui import QColor, QCursor, QFont, QIcon, QLinearGradient, QPainter, QPen, QPixmap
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
    LOGO_PATH,
    OBSIDIAN_QSS,
    SOCK_PATH,
    VYOM_VERSION,
    discover_desktop_apps,
    get_recent_files,
    get_telemetry,
    get_username,
    launch_exec,
    load_ui_settings,
    save_ui_settings,
    svg_icon,
)


class RingGauge(QWidget):
    def __init__(self, title: str, value: int = 12, size: int = 62, parent=None):
        super().__init__(parent)
        self.title = title
        self.value = value
        self.setFixedSize(size, size + 18)

    def set_value(self, val: int):
        v = max(0, min(100, int(val)))
        if v != self.value:
            self.value = v
            self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        d = self.width() - 10
        rect = QRectF(5, 3, d, d)
        p.setPen(QPen(QColor("#263145"), 5))
        p.drawArc(rect, 0, 360 * 16)
        pen = QPen(QColor("#F59E0B"), 5)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        p.drawArc(rect, 90 * 16, int(-360 * 16 * (self.value / 100.0)))
        p.setPen(QColor("#F8FAFC"))
        p.setFont(QFont("Inter", 9, QFont.Bold))
        p.drawText(rect, Qt.AlignCenter, f"{self.value}%")
        p.setPen(QColor("#94A3B8"))
        p.setFont(QFont("Inter", 8))
        p.drawText(QRectF(0, d + 4, self.width(), 16), Qt.AlignCenter, self.title)


class VyomPrismSplitStartMenu(QWidget):
    """Sleek Compact Split-Rail Obsidian Start Menu (820x520 — NOT fullscreen, zero clutter)."""

    PINNED = [
        ("Firefox", "Web Browser", "flatpak run org.mozilla.firefox", "firefox"),
        ("Data Nexus", "Spatial Files", "vyom-data-nexus", "/usr/share/vyom/assets/vyom-data-nexus.png"),
        ("Terminal", "Konsole CLI", "konsole", "/usr/share/vyom/assets/vyom-terminal.png"),
        ("System Core", "OS Settings", "vyom-system-core", "/usr/share/vyom/assets/vyom-system-core.png"),
        ("Vyom Update", "Atomic Upgrade", "vyom-updater", "/usr/share/vyom/assets/vyom-updater.png"),
        ("System Monitor", "Live Metrics", "plasma-systemmonitor", "utilities-system-monitor"),
        ("Discover Store", "Apps & Flatpaks", "plasma-discover", "plasmadiscover"),
        ("Dolphin Files", "Classic Files", "dolphin", "system-file-manager"),
    ]

    def __init__(self):
        super().__init__()
        self.setObjectName("VyomPrismMenu")
        self.setWindowTitle("Vyom Prism")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(830, 520)

        self.apps = discover_desktop_apps()
        self.active_tab = "Pinned"
        self.tab_btns = {}
        self.marg_btns = {}
        self._build_ui()

    def toggle_open(self, default_tab: str = None):
        if self.isVisible() and (default_tab is None or default_tab == self.active_tab):
            self.hide()
            return
        if default_tab:
            self._switch_tab(default_tab)
        self._sync_marg_highlight()
        screen = QApplication.primaryScreen().availableGeometry()
        x = screen.x() + (screen.width() - self.width()) // 2
        y = screen.y() + screen.height() - self.height() - 78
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
        root = QHBoxLayout(self)
        root.setContentsMargins(8, 8, 8, 8)
        shell = QFrame()
        shell.setObjectName("prismFrame")
        shell.setStyleSheet("#prismFrame { background: #0E131D; border: 1.5px solid #D97706; border-radius: 20px; }")
        root.addWidget(shell)

        outer = QHBoxLayout(shell)
        outer.setContentsMargins(0, 0, 0, 0)
        outer.setSpacing(0)

        # Left Slim Obsidian Rail
        rail = QFrame()
        rail.setFixedWidth(104)
        rail.setStyleSheet("QFrame { background: #090D14; border-right: 1px solid #222C3E; border-top-left-radius: 19px; border-bottom-left-radius: 19px; }")
        rl = QVBoxLayout(rail)
        rl.setContentsMargins(10, 16, 10, 14)
        rl.setSpacing(8)

        logo = QLabel()
        logo.setStyleSheet("border: none; background: transparent;")
        if os.path.isfile(LOGO_PATH):
            logo.setPixmap(QPixmap(LOGO_PATH).scaled(46, 46, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        rl.addWidget(logo, alignment=Qt.AlignCenter)

        ulbl = QLabel(get_username())
        ulbl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 12px; border: none;")
        rl.addWidget(ulbl, alignment=Qt.AlignCenter)

        sep1 = QFrame()
        sep1.setFixedHeight(1)
        sep1.setStyleSheet("background: #1F293B; border: none;")
        rl.addWidget(sep1)

        for mk, ml in (("kailash", "Kailash"), ("tapas", "Tapas"), ("dhyan", "Dhyan")):
            mb = QPushButton(ml)
            mb.setIcon(svg_icon(mk, "#FBBF24", 15))
            mb.setStyleSheet("QPushButton { padding: 7px 6px; font-size: 10.5px; border-radius: 9px; background: #121824; border: 1px solid #222C3E; } QPushButton:hover { border: 1px solid #F59E0B; }")
            mb.clicked.connect(lambda _=False, m=mk: self._set_marg(m))
            self.marg_btns[mk] = mb
            rl.addWidget(mb)

        rl.addStretch()

        # Power / Session icons cleanly stacked at rail bottom
        prow = QVBoxLayout()
        prow.setSpacing(6)
        for ik, lbl, cmd in (
            ("lock", "Lock", "loginctl lock-session"),
            ("restart", "Restart", "systemctl reboot"),
            ("power", "Power", "systemctl poweroff"),
        ):
            pb = QPushButton(f" {lbl}")
            pb.setIcon(svg_icon(ik, "#F59E0B", 14))
            pb.setStyleSheet("QPushButton { text-align: left; padding: 6px 8px; font-size: 10.5px; border-radius: 9px; background: #121824; border: 1px solid #222C3E; } QPushButton:hover { background: #2D2212; border: 1px solid #F59E0B; }")
            pb.clicked.connect(lambda _=False, c=cmd: self._run(c))
            prow.addWidget(pb)
        rl.addLayout(prow)
        outer.addWidget(rail)

        # Right Main Content Pane
        pane = QVBoxLayout()
        pane.setContentsMargins(18, 16, 18, 14)
        pane.setSpacing(12)

        hdr = QHBoxLayout()
        t = QLabel("Vyom Prism")
        t.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 18px;")
        hdr.addWidget(t)
        v = QLabel(f"v{VYOM_VERSION}")
        v.setStyleSheet("color: #64748B; font-size: 11px; margin-top: 4px;")
        hdr.addWidget(v)
        hdr.addStretch()

        self.search = QLineEdit()
        self.search.setPlaceholderText("Search apps, files, or commands...")
        self.search.setFixedWidth(340)
        self.search.textChanged.connect(self._render)
        self.search.returnPressed.connect(self._launch_first)
        hdr.addWidget(self.search)
        pane.addLayout(hdr)

        # Segmented Tab Strip
        trow = QHBoxLayout()
        trow.setSpacing(8)
        for tb in ("Pinned", "All Apps", "Recent"):
            b = QPushButton(tb)
            b.setProperty("pill", True)
            b.setProperty("active", tb == self.active_tab)
            b.clicked.connect(lambda _=False, name=tb: self._switch_tab(name))
            self.tab_btns[tb] = b
            trow.addWidget(b)
        trow.addStretch()
        self.count_lbl = QLabel("")
        self.count_lbl.setStyleSheet("color: #64748B; font-size: 11px;")
        trow.addWidget(self.count_lbl)
        pane.addLayout(trow)

        # Scrollable Content Grid
        self.scroll = QScrollArea()
        self.scroll.setWidgetResizable(True)
        self.host = QWidget()
        self.host.setStyleSheet("background: transparent;")
        self.grid = QGridLayout(self.host)
        self.grid.setContentsMargins(2, 4, 6, 6)
        self.grid.setSpacing(10)
        self.scroll.setWidget(self.host)
        pane.addWidget(self.scroll, 1)

        # Compact Bottom Recent Strip
        self.recent_bar = QHBoxLayout()
        self.recent_bar.setSpacing(8)
        pane.addLayout(self.recent_bar)

        outer.addLayout(pane, 1)
        self._render()

    def _sync_marg_highlight(self):
        cur = load_ui_settings().get("marg_mode", "tapas")
        for mk, b in self.marg_btns.items():
            if mk == cur:
                b.setStyleSheet("QPushButton { padding: 7px 6px; font-size: 10.5px; border-radius: 9px; background: #2D2212; border: 1.5px solid #F59E0B; color: #FCD34D; font-weight: 700; }")
            else:
                b.setStyleSheet("QPushButton { padding: 7px 6px; font-size: 10.5px; border-radius: 9px; background: #121824; border: 1px solid #222C3E; color: #CBD5E1; } QPushButton:hover { border: 1px solid #F59E0B; }")

    def _set_marg(self, mode: str):
        s = load_ui_settings()
        s["marg_mode"] = mode
        save_ui_settings(s)
        subprocess.Popen(["vyom-marg", "mode", mode], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self._sync_marg_highlight()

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
        while self.recent_bar.count():
            item = self.recent_bar.takeAt(0)
            if item.widget():
                item.widget().deleteLater()

        q = self.search.text().strip().lower()
        tiles = []

        if q:
            for a in self.apps:
                if q in a["name"].lower() or q in a["comment"].lower():
                    tiles.append((a["name"][:18], a["comment"][:20], a["exec"], a["icon"]))
            self.count_lbl.setText(f"{len(tiles)} matches")
        elif self.active_tab == "Pinned":
            tiles = list(self.PINNED)
            self.count_lbl.setText("8 pinned apps")
        elif self.active_tab == "All Apps":
            for a in self.apps:
                if a["is_noise"]:
                    continue
                tiles.append((a["name"][:18], a["comment"][:20], a["exec"], a["icon"]))
            self.count_lbl.setText(f"{len(tiles)} apps (system clutter filtered)")
        else:
            rec = get_recent_files(12, include_desktop_files=False)
            for p in rec:
                tiles.append((p.name[:18], p.parent.name[:20], f"xdg-open '{p}'", "folder" if p.is_dir() else "file"))
            self.count_lbl.setText(f"{len(tiles)} recent items")

        self._current_tiles = tiles
        cols = 4
        for idx, (name, sub, cmd, ic) in enumerate(tiles):
            r, c = divmod(idx, cols)
            b = QPushButton(f"{name}\n{sub}")
            b.setFixedHeight(78)
            if ic in ("folder", "file"):
                icon = svg_icon(ic, "#FBBF24", 26)
            elif os.path.isfile(ic):
                icon = QIcon(ic)
            else:
                icon = QIcon.fromTheme(ic, QIcon.fromTheme("application-x-executable"))
            b.setIcon(icon)
            b.setIconSize(QSize(30, 30))
            b.setStyleSheet("""
                QPushButton {
                    text-align: left; padding: 10px 12px;
                    background: #141B29; border: 1px solid #263145;
                    border-radius: 14px; font-size: 11.5px; font-weight: 600;
                }
                QPushButton:hover {
                    background: #2C2111; border: 1.5px solid #F59E0B; color: #FFFFFF;
                }
            """)
            b.clicked.connect(lambda _=False, command=cmd: self._run(command))
            self.grid.addWidget(b, r, c)

        # Bottom quick recent strip
        rlbl = QLabel("Recent:")
        rlbl.setStyleSheet("color: #64748B; font-size: 11px; font-weight: 700;")
        self.recent_bar.addWidget(rlbl)
        for p in get_recent_files(3, include_desktop_files=False):
            rb = QPushButton(p.name[:20])
            rb.setStyleSheet("QPushButton { padding: 4px 10px; font-size: 10.5px; border-radius: 8px; background: #131A26; border: 1px solid #222C3E; } QPushButton:hover { border: 1px solid #F59E0B; }")
            rb.clicked.connect(lambda _=False, fp=str(p): self._run(f"xdg-open '{fp}'"))
            self.recent_bar.addWidget(rb)
        self.recent_bar.addStretch()

    def _launch_first(self):
        if getattr(self, "_current_tiles", None):
            self._run(self._current_tiles[0][2])

    def _run(self, cmd: str):
        self.hide()
        launch_exec(cmd)


class VyomDesktopContextMenu(QWidget):
    """Custom Obsidian Glass Vyom-Only Desktop Context Menu."""

    def __init__(self):
        super().__init__()
        self.setObjectName("VyomContextMenu")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Popup)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.setFixedWidth(286)

        root = QVBoxLayout(self)
        root.setContentsMargins(6, 6, 6, 6)
        shell = QFrame()
        shell.setStyleSheet("QFrame { background: #101622; border: 1.5px solid #D97706; border-radius: 16px; }")
        root.addWidget(shell)

        lay = QVBoxLayout(shell)
        lay.setContentsMargins(10, 10, 10, 10)
        lay.setSpacing(5)

        def add_item(label, icon_key, cb, primary=False):
            b = QPushButton(f"  {label}")
            b.setIcon(svg_icon(icon_key, "#FBBF24" if primary else "#CBD5E1", 16))
            if primary:
                b.setStyleSheet("QPushButton { text-align: left; padding: 9px 12px; background: rgba(245,158,11,0.22); border: 1px solid #F59E0B; border-radius: 10px; color: #FCD34D; font-weight: 700; }")
            else:
                b.setStyleSheet("QPushButton { text-align: left; padding: 8px 12px; background: transparent; border: 1px solid transparent; border-radius: 10px; color: #E2E8F0; } QPushButton:hover { background: #251F14; border: 1px solid rgba(245,158,11,0.65); }")
            b.clicked.connect(lambda: (self.hide(), cb()))
            lay.addWidget(b)

        add_item("Open Vyom System Core", "gear", lambda: launch_exec("vyom-system-core"), primary=True)
        add_item("Wallpaper & Aesthetics Studio", "kailash", lambda: launch_exec("vyom-system-core --page aesthetics"))
        add_item("Display & Resolution Settings", "display", lambda: launch_exec("vyom-system-core --page display"))
        add_item("New Folder on Desktop", "folder", self._new_folder)
        add_item("Open Terminal Here", "terminal", lambda: launch_exec(f"konsole --workdir '{Path.home() / 'Desktop'}'"))
        add_item("Refresh Desktop & Dock", "restart", lambda: launch_exec("vyom-apply-ui --force"))

        sep = QFrame()
        sep.setFixedHeight(1)
        sep.setStyleSheet("background: #253045; border: none;")
        lay.addWidget(sep)

        mr = QHBoxLayout()
        mr.setSpacing(4)
        for mk, ml in (("kailash", "Kailash"), ("tapas", "Tapas"), ("dhyan", "Dhyan")):
            mb = QPushButton(ml)
            mb.setStyleSheet("QPushButton { padding: 5px; font-size: 10.5px; border-radius: 8px; }")
            mb.clicked.connect(lambda _=False, m=mk: (self.hide(), subprocess.Popen(["vyom-marg", "mode", m], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)))
            mr.addWidget(mb)
        lay.addLayout(mr)

        add_item("Advanced Linux / KDE Settings", "shield", lambda: launch_exec("systemsettings"))

    def toggle_at_cursor(self):
        if self.isVisible():
            self.hide()
            return
        pos = QCursor.pos()
        self.move(pos.x(), pos.y())
        self.show()
        self.raise_()
        self.activateWindow()

    def _new_folder(self):
        desk = Path.home() / "Desktop"
        desk.mkdir(exist_ok=True)
        idx = 1
        while (desk / f"New Folder {idx}").exists():
            idx += 1
        (desk / f"New Folder {idx}").mkdir()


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

    prism = VyomPrismSplitStartMenu()
    ctx = VyomDesktopContextMenu()
    bridge = CommandBridge()

    def handle_cmd(cmd: str):
        c = cmd.strip()
        if c == "toggle:portal":
            ctx.hide()
            prism.toggle_open("Pinned")
        elif c in ("toggle:prism", "toggle:canopy"):
            ctx.hide()
            prism.toggle_open("All Apps")
        elif c == "toggle:menu":
            prism.hide()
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

EOF_DAEMON_PY

cat <<'EOF_CORE_PY' > /usr/lib/vyom/vyom_system_core.py
#!/usr/bin/env python3
"""Vyom System Core v2.3.0 — Direct 1-Click Sub-Item Navigation + Real Native Obsidian Controls.
- All 6 Cosmic Realms fit cleanly on screen without vertical overflow.
- Clicking ANY sub-item on the left opens real native settings directly in the center pane
  (Wi-Fi via nmcli, Volume via wpctl, Display via kscreen-doctor, Notifications, Theme Studio,
  Dock/Start Menu, Power Profiles, Updates, Identity).
- Accurate live CPU telemetry (never stuck at 0%)."""
import os
import re
import subprocess
import sys

from PySide6.QtCore import Qt, QPointF, QRectF, QSize, QTimer
from PySide6.QtGui import QColor, QFont, QLinearGradient, QPainter, QPen, QPixmap
from PySide6.QtWidgets import (
    QApplication,
    QCheckBox,
    QComboBox,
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
    OBSIDIAN_QSS,
    ObsidianTitleBar,
    VYOM_VERSION,
    WALLPAPER_PATH,
    get_telemetry,
    get_username,
    launch_exec,
    load_ui_settings,
    save_ui_settings,
    svg_icon,
)


def run_quick(cmd: list) -> str:
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=2.5)
        return (r.stdout or r.stderr or "").strip()
    except Exception:
        return ""


class TelemetryMandalaOrb(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.phase = 35.0
        self.setFixedSize(116, 116)

    def set_cpu_phase(self, cpu: int):
        np = (35.0 + cpu * 2.8) % 360.0
        if abs(np - self.phase) >= 1.5:
            self.phase = np
            self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        cx, cy = self.width() / 2, self.height() / 2
        for r, alpha, w in ((52, 75, 1.5), (43, 145, 2.5), (33, 210, 3.0), (22, 170, 2.0)):
            p.setPen(QPen(QColor(245, 158, 11, alpha), w))
            p.drawEllipse(QPointF(cx, cy), r, r)
        pen = QPen(QColor("#FDE68A"), 3.5)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        p.drawArc(QRectF(cx - 43, cy - 43, 86, 86), int(self.phase * 16), 115 * 16)
        p.drawArc(QRectF(cx - 33, cy - 33, 66, 66), int(-self.phase * 16), 85 * 16)
        grad = QLinearGradient(cx - 15, cy - 15, cx + 15, cy + 15)
        grad.setColorAt(0, QColor("#FEF08A"))
        grad.setColorAt(1, QColor(245, 158, 11, 45))
        p.setBrush(grad)
        p.setPen(Qt.NoPen)
        p.drawEllipse(QPointF(cx, cy), 12, 12)


class LiveDesktopPreview(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.accent = "#F59E0B"
        self.opacity_pct = 82
        self.radius = 14
        self.setFixedSize(224, 144)
        self.wp = None
        if os.path.isfile(WALLPAPER_PATH):
            raw = QPixmap(WALLPAPER_PATH)
            if not raw.isNull():
                self.wp = raw.scaled(220, 140, Qt.KeepAspectRatioByExpanding, Qt.SmoothTransformation)

    def update_preview(self, accent: str, opacity_pct: int, radius: int):
        self.accent, self.opacity_pct, self.radius = accent, opacity_pct, radius
        self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        rect = QRectF(2, 2, self.width() - 4, self.height() - 4)
        if self.wp:
            p.drawPixmap(rect.toRect(), self.wp)
        else:
            grad = QLinearGradient(0, 0, 0, self.height())
            grad.setColorAt(0, QColor("#1E293B"))
            grad.setColorAt(1, QColor("#0B0E14"))
            p.setBrush(grad)
            p.setPen(Qt.NoPen)
            p.drawRoundedRect(rect, 12, 12)

        alpha = int(255 * max(0.40, min(0.95, self.opacity_pct / 100.0)))
        r = max(4, min(18, int(self.radius * 0.7)))
        p.setBrush(QColor(15, 21, 33, alpha))
        p.setPen(QPen(QColor(self.accent), 1.5))
        p.drawRoundedRect(QRectF(70, 22, 136, 82), r, r)
        p.setPen(QColor("#CBD5E1"))
        p.setFont(QFont("Inter", 7))
        p.drawText(QRectF(166, 26, 36, 14), Qt.AlignRight, "— ▢ ✕")

        p.setBrush(QColor(15, 21, 33, 240))
        p.setPen(QPen(QColor(self.accent), 1.2))
        p.drawRoundedRect(QRectF(40, 118, 144, 18), 9, 9)
        for ix in range(54, 174, 20):
            p.setBrush(QColor(self.accent) if ix == 54 else QColor("#64748B"))
            p.setPen(Qt.NoPen)
            p.drawEllipse(QPointF(ix, 127), 4.0, 4.0)

        p.setBrush(Qt.NoBrush)
        p.setPen(QPen(QColor("#334155"), 1.2))
        p.drawRoundedRect(rect, 12, 12)


class VyomSystemCore(QWidget):
    # (realm_title, [(sub_label, page_key), ...])
    REALMS = [
        ("01 • SYSTEM CORE", [("System Info & Updates", "system"), ("Hardware Matrix", "system")]),
        ("02 • PRANA / AESTHETICS", [("Theme & Marg Studio", "aesthetics"), ("Icons & Typography", "aesthetics")]),
        ("03 • VYŪHA / INTERFACE", [("Dock & Start Menu", "dock"), ("Display & Scaling", "display"), ("Notifications", "notifications")]),
        ("04 • AKASH / CONNECTIVITY", [("Wi-Fi & Networks", "network"), ("Audio & Volume", "audio")]),
        ("05 • KARMA / PERFORMANCE", [("Power & Thermal", "performance"), ("Storage & Monitor", "performance")]),
        ("06 • IDENTITY & KEYS", [("Account & Lock Screen", "identity"), ("Security & KDE Tools", "identity")]),
    ]

    ACCENTS = [
        ("#0F172A", "Obsidian"), ("#F59E0B", "Vyom Amber"), ("#3B82F6", "Blue"),
        ("#6366F1", "Indigo"), ("#A855F7", "Violet"), ("#10B981", "Emerald"),
        ("#EF4444", "Crimson"), ("#F8FAFC", "Snow"), ("#94A3B8", "Slate"), ("#475569", "Steel"),
    ]

    def __init__(self, initial_key: str = "aesthetics"):
        super().__init__()
        self.setWindowTitle("Vyom System Core")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(1170, 710)

        self.settings = load_ui_settings()
        self.realm_frames = []
        self.sub_btns = []  # (btn, page_key, realm_idx)
        self.pages = {}
        self.marg_btns = {}
        self.style_btns = {}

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
        self.search.setPlaceholderText("Search settings, Wi-Fi, audio, display...")
        self.search.setFixedWidth(280)
        self.search.textChanged.connect(self._filter_realms)

        root.addWidget(ObsidianTitleBar(self, "VYOM SYSTEM CORE", f"OS v{VYOM_VERSION} • Native Control Hub", extra_widget=self.search))

        body = QHBoxLayout()
        body.setContentsMargins(14, 2, 14, 0)
        body.setSpacing(14)

        # Left Sidebar: All 6 Realms Fit Cleanly Without Scrolling!
        left_wrap = QWidget()
        left_wrap.setFixedWidth(244)
        llay = QVBoxLayout(left_wrap)
        llay.setContentsMargins(0, 0, 0, 0)
        llay.setSpacing(6)

        lhdr = QLabel("Cosmic Realms")
        lhdr.setStyleSheet("color: #E2E8F0; font-weight: 700; font-size: 12.5px;")
        llay.addWidget(lhdr)

        for r_idx, (rtitle, subs) in enumerate(self.REALMS):
            rf = QFrame()
            rfl = QVBoxLayout(rf)
            rfl.setContentsMargins(10, 7, 10, 7)
            rfl.setSpacing(2)

            top_btn = QPushButton(rtitle)
            top_btn.setStyleSheet("QPushButton { text-align: left; background: transparent; border: none; color: #FBBF24; font-weight: 800; font-size: 10px; padding: 1px 0; }")
            top_btn.clicked.connect(lambda _=False, k=subs[0][1]: self._open_page(k))
            rfl.addWidget(top_btn)

            for slbl, pkey in subs:
                sb = QPushButton(f"  ▸  {slbl}")
                sb.setStyleSheet("QPushButton { text-align: left; background: transparent; border: none; color: #CBD5E1; font-size: 11px; padding: 2px 2px; border-radius: 6px; } QPushButton:hover { color: #FCD34D; background: rgba(245,158,11,0.10); }")
                sb.clicked.connect(lambda _=False, k=pkey: self._open_page(k))
                rfl.addWidget(sb)
                self.sub_btns.append((sb, pkey, r_idx))

            self.realm_frames.append(rf)
            llay.addWidget(rf)
        llay.addStretch()
        body.addWidget(left_wrap)

        # Center Main Panel
        center = QVBoxLayout()
        center.setSpacing(10)

        # Top Telemetry & Update Banner
        top_card = QFrame()
        top_card.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 15px; }")
        tl = QHBoxLayout(top_card)
        tl.setContentsMargins(14, 9, 14, 9)
        tl.setSpacing(14)

        self.orb = TelemetryMandalaOrb()
        tl.addWidget(self.orb)

        bars = QVBoxLayout()
        bars.setSpacing(5)
        self.cpu_lbl = QLabel("CPU: 8%")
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

        self.therm_lbl = QLabel("Thermal: 42°C  •  TAPAS MODE Active")
        self.therm_lbl.setStyleSheet("color: #FCD34D; font-size: 11px; font-weight: 600; border: none;")
        for w in (self.cpu_lbl, self.cpu_bar, self.ram_lbl, self.ram_bar, self.therm_lbl):
            bars.addWidget(w)
        tl.addLayout(bars, 1)

        upd_box = QFrame()
        upd_box.setStyleSheet("QFrame { background: #171F2E; border: 1px solid rgba(245, 158, 11, 0.50); border-radius: 13px; }")
        ul = QVBoxLayout(upd_box)
        ul.setContentsMargins(14, 9, 14, 9)
        u1 = QLabel(f"Vyom OS v{VYOM_VERSION}  •  Active")
        u1.setStyleSheet("color: #10B981; font-weight: 700; font-size: 12px; border: none;")
        u2 = QLabel("Obsidian Glass • Signed BlueBuild")
        u2.setStyleSheet("color: #94A3B8; font-size: 10.5px; border: none;")
        ubtn = QPushButton("Check for Updates")
        ubtn.setProperty("accent", True)
        ubtn.clicked.connect(lambda: launch_exec("vyom-updater"))
        ul.addWidget(u1)
        ul.addWidget(u2)
        ul.addWidget(ubtn)
        tl.addWidget(upd_box)
        center.addWidget(top_card)

        # Direct Native Settings Stack (1-Click from every left sub-item!)
        self.stack = QStackedWidget()
        for key, widget in (
            ("system", self._page_system()),
            ("aesthetics", self._page_aesthetics()),
            ("dock", self._page_dock()),
            ("display", self._page_display()),
            ("notifications", self._page_notifications()),
            ("network", self._page_network()),
            ("audio", self._page_audio()),
            ("performance", self._page_performance()),
            ("identity", self._page_identity()),
        ):
            self.pages[key] = self.stack.addWidget(widget)
        center.addWidget(self.stack, 1)

        # Hardware Matrix & Storage Strip
        hw_row = QHBoxLayout()
        hw_row.setSpacing(10)
        self.hw_cpu = QLabel("Processor\nDetecting...")
        self.hw_ram = QLabel("Memory & Graph\nDetecting...")
        self.hw_disk = QLabel("Storage Mandala\nDetecting...")
        for lbl in (self.hw_cpu, self.hw_ram, self.hw_disk):
            lbl.setStyleSheet("background: #121824; border: 1px solid #263145; border-radius: 12px; padding: 8px 11px; font-size: 10.8px; color: #CBD5E1;")
            hw_row.addWidget(lbl)
        center.addLayout(hw_row)
        body.addLayout(center, 1)

        # Right Column: Live Preview & Quick Apply
        right = QVBoxLayout()
        right.setSpacing(9)
        rh = QLabel("Live Customization Preview")
        rh.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 12.5px;")
        right.addWidget(rh)

        self.preview = LiveDesktopPreview()
        self.preview.update_preview(self.settings["accent"], self.settings["glass_opacity"], self.settings["corner_radius"])
        right.addWidget(self.preview)

        self.feedback_lbl = QLabel("Changes apply natively inside Vyom OS — no external popups required.")
        self.feedback_lbl.setWordWrap(True)
        self.feedback_lbl.setStyleSheet("color: #94A3B8; font-size: 11px;")
        right.addWidget(self.feedback_lbl)

        abtn = QPushButton("Apply Visual Changes")
        abtn.setProperty("accent", True)
        abtn.clicked.connect(self._apply_visuals)
        right.addWidget(abtn)

        ubtn2 = QPushButton("Open Vyom Updater")
        ubtn2.clicked.connect(lambda: launch_exec("vyom-updater"))
        right.addWidget(ubtn2)

        kbtn = QPushButton("Advanced KDE Settings")
        kbtn.clicked.connect(lambda: launch_exec("systemsettings"))
        right.addWidget(kbtn)
        right.addStretch()

        uf = QLabel(f"User: {get_username()} • Administrator\nSecurity: Enforced")
        uf.setStyleSheet("color: #64748B; font-size: 10.5px;")
        right.addWidget(uf)

        rw = QWidget()
        rw.setLayout(right)
        rw.setFixedWidth(232)
        body.addWidget(rw)

        root.addLayout(body, 1)

    def _card(self, title: str, kde_kcm: str = None):
        f = QFrame()
        f.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 15px; }")
        l = QVBoxLayout(f)
        l.setContentsMargins(15, 12, 15, 12)
        l.setSpacing(9)
        hr = QHBoxLayout()
        tl = QLabel(title)
        tl.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 13px; border: none;")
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
        f, l = self._card("01 • System Core — OS Info & Atomic Updates", "kcm_about-distro")
        info = QLabel(
            f"Operating System:  Vyom OS v{VYOM_VERSION} (Obsidian Glass & Amber)\n"
            "Architecture:      Fedora Kinoite Atomic (bootc OCI Image)\n"
            "Boot / Restart / Shutdown VFX:  Dynamic Auto-Centered 3D Plymouth\n"
            "Login Theme:       Qt6 Vyom Obsidian Glass (SDDM)"
        )
        info.setStyleSheet("color: #CBD5E1; line-height: 1.5; border: none;")
        l.addWidget(info)
        row = QHBoxLayout()
        for lbl, cmd in (
            ("Open Vyom Updater GUI", "vyom-updater"),
            ("Re-Apply Vyom Dock & Icons", "vyom-apply-ui --force"),
        ):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            row.addWidget(b)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_aesthetics(self):
        f, l = self._card("02 • Prana — Theme & Aesthetics Studio")
        split = QHBoxLayout()
        split.setSpacing(14)

        ml = QVBoxLayout()
        ml.setSpacing(7)
        mh = QLabel("MARG MODE PRESETS")
        mh.setStyleSheet("color: #94A3B8; font-size: 10px; font-weight: 700; border: none;")
        ml.addWidget(mh)
        for key, title, desc in (
            ("kailash", "Kailash Mode", "Full motion, deep blur, dynamic spatial glow"),
            ("tapas", "Tapas Mode", "Maximum speed, disabled blur (fastest in VM)"),
            ("dhyan", "Dhyan Mode", "Zen focus, silent, Do Not Disturb"),
        ):
            b = QPushButton(f"  {title}\n  {desc}")
            b.setIcon(svg_icon(key, "#FBBF24", 22))
            b.setIconSize(QSize(22, 22))
            b.clicked.connect(lambda _=False, k=key: self._set_marg(k))
            self.marg_btns[key] = b
            ml.addWidget(b)
        ml.addStretch()
        split.addLayout(ml, 1)

        vl = QVBoxLayout()
        vl.setSpacing(7)
        vh = QLabel("VISUAL CUSTOMIZATION")
        vh.setStyleSheet("color: #94A3B8; font-size: 10px; font-weight: 700; border: none;")
        vl.addWidget(vh)

        st_row = QHBoxLayout()
        for skey, slbl, theme_name in (("celestial", "Celestial Glass", "Papirus-Dark"), ("amber", "Amber Vector", "breeze-dark")):
            sb = QPushButton(slbl)
            sb.setFixedHeight(38)
            sb.clicked.connect(lambda _=False, sk=skey, tn=theme_name: self._set_icon_style(sk, tn))
            self.style_btns[skey] = sb
            st_row.addWidget(sb)
        vl.addLayout(st_row)

        sw1, sw2 = QHBoxLayout(), QHBoxLayout()
        for idx, (hx, name) in enumerate(self.ACCENTS):
            sb = QPushButton("")
            sb.setToolTip(name)
            sb.setFixedSize(23, 23)
            sb.setStyleSheet(f"QPushButton {{ background: {hx}; border: 1.5px solid #CBD5E1; border-radius: 6px; padding: 0; }}")
            sb.clicked.connect(lambda _=False, col=hx: self._set_accent(col))
            (sw1 if idx < 5 else sw2).addWidget(sb)
        sw1.addStretch()
        sw2.addStretch()
        vl.addLayout(sw1)
        vl.addLayout(sw2)

        self.op_lbl = QLabel(f"Glass Translucency & Opacity: {self.settings['glass_opacity']}%")
        self.op_lbl.setStyleSheet("border: none; color: #CBD5E1; font-size: 11px;")
        self.op_slider = QSlider(Qt.Horizontal)
        self.op_slider.setRange(40, 96)
        self.op_slider.setValue(int(self.settings["glass_opacity"]))
        self.op_slider.valueChanged.connect(self._on_sliders)
        vl.addWidget(self.op_lbl)
        vl.addWidget(self.op_slider)

        self.rad_lbl = QLabel(f"Corner Rounding: {self.settings['corner_radius']}px")
        self.rad_lbl.setStyleSheet("border: none; color: #CBD5E1; font-size: 11px;")
        self.rad_slider = QSlider(Qt.Horizontal)
        self.rad_slider.setRange(4, 24)
        self.rad_slider.setValue(int(self.settings["corner_radius"]))
        self.rad_slider.valueChanged.connect(self._on_sliders)
        vl.addWidget(self.rad_lbl)
        vl.addWidget(self.rad_slider)

        vl.addStretch()
        split.addLayout(vl, 1)
        l.addLayout(split)
        self._highlight_marg()
        self._highlight_style()
        return f

    def _page_dock(self):
        f, l = self._card("03 • Vyūha — Dock, Desktop Icons & Start Menu", "kcm_kwinoptions")
        desc = QLabel("Configure your Vyom OS floating dock, left-edge desktop shortcuts, and window controls natively.")
        desc.setStyleSheet("color: #94A3B8; border: none;")
        l.addWidget(desc)

        btn_row = QHBoxLayout()
        for lbl, cmd in (
            ("Restore Split Floating Dock", "vyom-apply-ui --force"),
            ("Open Vyom Prism Start Menu", "vyom-nexus-portal"),
            ("Open All Apps Drawer", "vyom-app-canopy"),
        ):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            btn_row.addWidget(b)
        l.addLayout(btn_row)

        chk_anim = QCheckBox("Fast VM Animations (0.25x speed for snappy window dragging)")
        chk_anim.setChecked(True)
        chk_anim.toggled.connect(lambda on: subprocess.Popen(["kwriteconfig6", "--file", "kdeglobals", "--group", "KDE", "--key", "AnimationDurationFactor", "0.25" if on else "0.8"]))
        l.addWidget(chk_anim)

        chk_ksplash = QCheckBox("Skip KDE Loading Splash Screen after login (faster direct boot)")
        chk_ksplash.setChecked(True)
        chk_ksplash.toggled.connect(self._toggle_ksplash)
        l.addWidget(chk_ksplash)
        l.addStretch()
        return f

    def _page_display(self):
        f, l = self._card("03 • Vyūha — Display Resolution & Scaling (Native)", "kcm_kscreen")
        self.disp_info = QLabel("Reading active monitor mode...")
        self.disp_info.setStyleSheet("background: #0D121B; border: 1px solid #242E42; border-radius: 10px; padding: 10px; font-family: monospace; font-size: 11px; color: #CBD5E1;")
        l.addWidget(self.disp_info)

        rrow = QHBoxLayout()
        rl = QLabel("Quick Resolution:")
        rl.setStyleSheet("border: none; color: #CBD5E1;")
        rrow.addWidget(rl)
        for res in ("1920x1080", "1600x900", "1280x720"):
            b = QPushButton(res)
            b.clicked.connect(lambda _=False, r=res: self._apply_display_mode(r, None))
            rrow.addWidget(b)
        l.addLayout(rrow)

        srow = QHBoxLayout()
        sl = QLabel("Display Scale:")
        sl.setStyleSheet("border: none; color: #CBD5E1;")
        srow.addWidget(sl)
        for sc in ("1", "1.25", "1.5", "2"):
            b = QPushButton(f"{int(float(sc)*100)}%")
            b.clicked.connect(lambda _=False, s=sc: self._apply_display_mode(None, s))
            srow.addWidget(b)
        l.addLayout(srow)

        ref_b = QPushButton("Refresh Monitor Info")
        ref_b.clicked.connect(self._refresh_display_info)
        l.addWidget(ref_b)
        l.addStretch()
        return f

    def _page_notifications(self):
        f, l = self._card("03 • Vyūha — Notifications & Focus (Native)", "kcm_notifications")
        self.dnd_chk = QCheckBox("Do Not Disturb (Silence all notification popups)")
        self.dnd_chk.toggled.connect(self._toggle_dnd)
        l.addWidget(self.dnd_chk)

        trow = QHBoxLayout()
        tl = QLabel("Notification Popup Duration:")
        tl.setStyleSheet("border: none; color: #CBD5E1;")
        trow.addWidget(tl)
        for sec in (3, 5, 8):
            b = QPushButton(f"{sec}s")
            b.clicked.connect(lambda _=False, s=sec: self._set_notif_timeout(s * 1000))
            trow.addWidget(b)
        trow.addStretch()
        l.addLayout(trow)

        test_b = QPushButton("Send Test Vyom Notification")
        test_b.setProperty("accent", True)
        test_b.clicked.connect(lambda: subprocess.Popen(["notify-send", "-a", "Vyom OS", "Vyom System Core", "Notifications are configured natively."]))
        l.addWidget(test_b)
        l.addStretch()
        return f

    def _page_network(self):
        f, l = self._card("04 • Akash — Wi-Fi & Networks (Native)", "kcm_networkmanagement")
        self.net_status = QLabel("Checking network interfaces...")
        self.net_status.setStyleSheet("background: #0D121B; border: 1px solid #242E42; border-radius: 10px; padding: 10px; font-family: monospace; font-size: 11px; color: #CBD5E1;")
        l.addWidget(self.net_status)

        row = QHBoxLayout()
        for lbl, cmd in (
            ("Enable Wi-Fi", ["nmcli", "radio", "wifi", "on"]),
            ("Disable Wi-Fi", ["nmcli", "radio", "wifi", "off"]),
            ("Refresh Networks", None),
        ):
            b = QPushButton(lbl)
            if cmd:
                b.clicked.connect(lambda _=False, c=cmd: (subprocess.Popen(c), QTimer.singleShot(700, self._refresh_network)))
            else:
                b.clicked.connect(self._refresh_network)
            row.addWidget(b)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_audio(self):
        f, l = self._card("04 • Akash — Audio & Master Volume (Native)", "kcm_pulseaudio")
        self.vol_lbl = QLabel("Master Volume: 70%")
        self.vol_lbl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 13px; border: none;")
        l.addWidget(self.vol_lbl)

        self.vol_slider = QSlider(Qt.Horizontal)
        self.vol_slider.setRange(0, 100)
        self.vol_slider.setValue(70)
        self.vol_slider.valueChanged.connect(self._set_volume)
        l.addWidget(self.vol_slider)

        row = QHBoxLayout()
        m_btn = QPushButton("Toggle Mute")
        m_btn.clicked.connect(lambda: (subprocess.Popen(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]), QTimer.singleShot(300, self._refresh_audio)))
        row.addWidget(m_btn)
        r_btn = QPushButton("Refresh Audio Status")
        r_btn.clicked.connect(self._refresh_audio)
        row.addWidget(r_btn)
        l.addLayout(row)
        l.addStretch()
        return f

    def _page_performance(self):
        f, l = self._card("05 • Karma — Power Profiles, Storage & Monitor", "kcm_powerdevilprofilesconfig")
        self.pwr_lbl = QLabel("Power Profile: Checking...")
        self.pwr_lbl.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(self.pwr_lbl)

        prow = QHBoxLayout()
        for prof, lbl in (("power-saver", "Power Saver"), ("balanced", "Balanced"), ("performance", "Performance")):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, pr=prof: (subprocess.Popen(["powerprofilesctl", "set", pr]), QTimer.singleShot(400, self._refresh_power)))
            prow.addWidget(b)
        l.addLayout(prow)

        bmon = QPushButton("Open Live System Monitor")
        bmon.setProperty("accent", True)
        bmon.clicked.connect(lambda: launch_exec("plasma-systemmonitor"))
        l.addWidget(bmon)
        l.addStretch()
        return f

    def _page_identity(self):
        f, l = self._card("06 • Identity & Keys — User, Login & Security", "kcm_users")
        info = QLabel(f"Active User:  {get_username()} (Administrator)\nLogin Screen: Vyom Obsidian Glass (Qt6 SDDM)\nLock Screen:  Himalayan Twilight Wallpaper")
        info.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(info)
        row = QHBoxLayout()
        for lbl, cmd in (
            ("Lock Screen Now", "loginctl lock-session"),
            ("Firewall Settings", "kcmshell6 kcm_firewall"),
            ("SDDM Login Settings", "kcmshell6 kcm_sddm"),
        ):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            row.addWidget(b)
        l.addLayout(row)
        l.addStretch()
        return f

    def _open_page(self, key: str):
        if key not in self.pages:
            key = "aesthetics"
        self.stack.setCurrentIndex(self.pages[key])

        active_realm = 0
        for sb, pkey, r_idx in self.sub_btns:
            if pkey == key:
                active_realm = r_idx
                sb.setStyleSheet("QPushButton { text-align: left; background: rgba(245,158,11,0.18); border: none; color: #FCD34D; font-weight: 700; font-size: 11px; padding: 2px 4px; border-radius: 6px; }")
            else:
                sb.setStyleSheet("QPushButton { text-align: left; background: transparent; border: none; color: #CBD5E1; font-size: 11px; padding: 2px 4px; border-radius: 6px; } QPushButton:hover { color: #FCD34D; background: rgba(245,158,11,0.10); }")

        for i, rf in enumerate(self.realm_frames):
            if i == active_realm:
                rf.setStyleSheet("QFrame { background: #1F1B14; border: 1.5px solid #F59E0B; border-radius: 12px; }")
            else:
                rf.setStyleSheet("QFrame { background: #121824; border: 1px solid #242E42; border-radius: 12px; }")

        if key == "display":
            self._refresh_display_info()
        elif key == "network":
            self._refresh_network()
        elif key == "audio":
            self._refresh_audio()
        elif key == "performance":
            self._refresh_power()

    def _filter_realms(self, text: str):
        q = text.strip().lower()
        for i, (rt, subs) in enumerate(self.REALMS):
            hit = not q or q in rt.lower() or any(q in s[0].lower() for s in subs)
            self.realm_frames[i].setVisible(hit)

    def _refresh_display_info(self):
        out = run_quick(["kscreen-doctor", "-o"])
        clean = re.sub(r"\x1b\[[0-9;]*m", "", out)
        lines = [ln for ln in clean.splitlines() if any(k in ln for k in ("Output:", "Geometry:", "Scale:", "Modes:"))][:6]
        self.disp_info.setText("\n".join(lines) if lines else "Virtual Display active (1920x1080)")

    def _apply_display_mode(self, res=None, scale=None):
        out = re.sub(r"\x1b\[[0-9;]*m", "", run_quick(["kscreen-doctor", "-o"]))
        m = re.search(r"Output:\s+\d+\s+(\S+)", out)
        out_name = m.group(1) if m else "Virtual-1"
        args = ["kscreen-doctor"]
        if res:
            args.append(f"output.{out_name}.mode.{res}@60")
        if scale:
            args.append(f"output.{out_name}.scale.{scale}")
        subprocess.Popen(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.feedback_lbl.setText(f"Applied display change on {out_name}.")
        QTimer.singleShot(800, self._refresh_display_info)

    def _refresh_network(self):
        out = run_quick(["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "dev"])
        self.net_status.setText(out or "NetworkManager active")

    def _refresh_audio(self):
        out = run_quick(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])
        m = re.search(r"([0-9.]+)", out)
        pct = int(round(float(m.group(1)) * 100)) if m else 70
        muted = "MUTED" in out.upper()
        self.vol_slider.blockSignals(True)
        self.vol_slider.setValue(max(0, min(100, pct)))
        self.vol_slider.blockSignals(False)
        self.vol_lbl.setText(f"Master Volume: {pct}%{' (MUTED)' if muted else ''}")

    def _set_volume(self, val: int):
        self.vol_lbl.setText(f"Master Volume: {val}%")
        subprocess.Popen(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{val}%"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def _refresh_power(self):
        cur = run_quick(["powerprofilesctl", "get"]) or "balanced"
        self.pwr_lbl.setText(f"Active Power Profile: {cur.upper()}")

    def _toggle_dnd(self, on: bool):
        val = "2099-01-01T00:00:00" if on else ""
        subprocess.Popen(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "DoNotDisturb", "--key", "Until", val])
        self.feedback_lbl.setText("Do Not Disturb enabled." if on else "Do Not Disturb disabled.")

    def _set_notif_timeout(self, ms: int):
        subprocess.Popen(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "Notifications", "--key", "PopupTimeout", str(ms)])
        self.feedback_lbl.setText(f"Notification popup timeout set to {ms // 1000}s.")

    def _toggle_ksplash(self, skip: bool):
        subprocess.Popen(["kwriteconfig6", "--file", "ksplashrc", "--group", "KSplash", "--key", "Engine", "none" if skip else "KSplashQML"])
        subprocess.Popen(["kwriteconfig6", "--file", "ksplashrc", "--group", "KSplash", "--key", "Theme", "None" if skip else "org.kde.breeze.desktop"])
        self.feedback_lbl.setText("KDE login splash disabled." if skip else "KDE login splash re-enabled.")

    def _highlight_marg(self):
        cur = self.settings.get("marg_mode", "tapas")
        for k, b in self.marg_btns.items():
            if k == cur:
                b.setStyleSheet("QPushButton { text-align: left; padding: 9px 11px; background: #2D2212; border: 1.5px solid #F59E0B; border-radius: 11px; color: #FCD34D; font-weight: 700; font-size: 11px; }")
            else:
                b.setStyleSheet("QPushButton { text-align: left; padding: 9px 11px; background: #101622; border: 1px solid #263145; border-radius: 11px; color: #CBD5E1; font-size: 11px; } QPushButton:hover { border: 1px solid #F59E0B; }")

    def _highlight_style(self):
        cur = self.settings.get("icon_style", "celestial")
        for k, b in self.style_btns.items():
            if k == cur:
                b.setStyleSheet("QPushButton { background: #2D2212; border: 1.5px solid #F59E0B; border-radius: 10px; color: #FCD34D; font-weight: 700; }")
            else:
                b.setStyleSheet("QPushButton { background: #101622; border: 1px solid #263145; border-radius: 10px; color: #CBD5E1; }")

    def _set_marg(self, mode: str):
        self.settings["marg_mode"] = mode
        save_ui_settings(self.settings)
        self._highlight_marg()
        subprocess.Popen(["vyom-marg", "mode", mode], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.feedback_lbl.setText(f"Switched to {mode.upper()} mode.")
        self._refresh_telemetry()

    def _set_icon_style(self, skey: str, theme: str):
        self.settings["icon_style"] = skey
        self.settings["icon_theme"] = theme
        self._highlight_style()

    def _set_accent(self, col: str):
        self.settings["accent"] = col
        self.preview.update_preview(col, self.op_slider.value(), self.rad_slider.value())

    def _on_sliders(self):
        op, rad = self.op_slider.value(), self.rad_slider.value()
        self.op_lbl.setText(f"Glass Translucency & Opacity: {op}%")
        self.rad_lbl.setText(f"Corner Rounding: {rad}px")
        self.settings["glass_opacity"] = op
        self.settings["corner_radius"] = rad
        self.preview.update_preview(self.settings["accent"], op, rad)

    def _apply_visuals(self):
        save_ui_settings(self.settings)
        blur = max(2, min(15, int((100 - self.settings["glass_opacity"]) / 4 + 6)))
        for cmd in (
            ["kwriteconfig6", "--file", "kdeglobals", "--group", "Icons", "--key", "Theme", self.settings.get("icon_theme", "Papirus-Dark")],
            ["kwriteconfig6", "--file", "kwinrc", "--group", "Effect-blur", "--key", "BlurStrength", str(blur)],
            ["busctl", "--user", "call", "org.kde.KWin", "/KWin", "org.kde.KWin", "reconfigure"],
        ):
            try:
                subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            except Exception:
                pass
        self.feedback_lbl.setText("Visual settings saved and applied across Vyom OS.")

    def _refresh_telemetry(self):
        t = get_telemetry()
        self.cpu_lbl.setText(f"CPU: {t['cpu']}%")
        self.cpu_bar.setValue(t["cpu"])
        self.ram_lbl.setText(f"RAM: {t['ram']}%")
        self.ram_bar.setValue(t["ram"])
        self.therm_lbl.setText(f"Thermal: {t['temp']}°C  •  {t['marg_mode']} MODE Active")
        self.orb.set_cpu_phase(t["cpu"])
        self.hw_cpu.setText(f"Processor\n{t['cpu_model'][:28]}")
        self.hw_ram.setText(f"Memory & Graph\n{t['ram_total_gb']} GB ({t['ram']}% Used)")
        self.hw_disk.setText(f"Storage Mandala\n{t['disk_used_gb']} / {t['disk_total_gb']} GB ({t['disk_pct']}%)")


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    page = "aesthetics"
    if "--page" in sys.argv:
        idx = sys.argv.index("--page")
        if idx + 1 < len(sys.argv):
            page = sys.argv[idx + 1]
    win = VyomSystemCore(initial_key=page)
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_CORE_PY

cat <<'EOF_DATA_PY' > /usr/lib/vyom/vyom_data_nexus.py
#!/usr/bin/env python3
"""Vyom Data Nexus v2.3.0 — Overhauled Spatial File Explorer.
- Clean List / Details view (default!), Compact Grid view, and Visual Gallery view.
- Full Back / Forward / Up navigation history + Sort dropdown.
- Real file actions & right-click menu (New Folder, Rename, Copy, Paste, Trash, Terminal).
- Filters raw .desktop clutter from Recent Stream + collapsible Contextual Inspector."""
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
from PySide6.QtGui import QColor, QPainter, QPen, QPixmap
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


class CompactGridTile(QFrame):
    def __init__(self, path: Path, on_select, on_open, on_menu, gallery=False, selected=False):
        super().__init__()
        self.path, self.on_select, self.on_open, self.on_menu = path, on_select, on_open, on_menu
        self.setFixedHeight(148 if gallery else 92)
        border = "#F59E0B" if selected else "#253045"
        bg = "#251E13" if selected else "#131A26"
        self.setStyleSheet(f"QFrame {{ background: {bg}; border: 1.2px solid {border}; border-radius: 12px; }}")

        lay = QVBoxLayout(self)
        lay.setContentsMargins(10, 8, 10, 8)
        lay.setSpacing(4)

        ext = path.suffix.lower()
        if gallery:
            prev = QLabel()
            prev.setFixedHeight(80)
            prev.setAlignment(Qt.AlignCenter)
            prev.setStyleSheet("background: #0B0F17; border: 1px solid #1E283A; border-radius: 8px; color: #94A3B8; font-size: 11px;")
            if path.is_dir():
                prev.setPixmap(svg_icon("folder", "#FBBF24", 36).pixmap(36, 36))
            elif ext in IMAGE_EXTS:
                px = QPixmap(str(path))
                if not px.isNull():
                    prev.setPixmap(px.scaled(190, 76, Qt.KeepAspectRatioByExpanding, Qt.SmoothTransformation))
                else:
                    prev.setText("IMAGE")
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
            ic.setPixmap(svg_icon("folder" if path.is_dir() else "file", "#FBBF24" if path.is_dir() else "#94A3B8", 28).pixmap(28, 28))
            row.addWidget(ic)
            col = QVBoxLayout()
            col.setSpacing(2)
            nl = QLabel(path.name[:20])
            nl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 11.5px; border: none;")
            try:
                st = path.stat()
                meta = f"{'Folder' if path.is_dir() else fmt_size(st.st_size)} • {time.strftime('%b %d', time.localtime(st.st_mtime))}"
            except Exception:
                meta = "Item"
            ml = QLabel(meta)
            ml.setStyleSheet("color: #94A3B8; font-size: 10px; border: none;")
            col.addWidget(nl)
            col.addWidget(ml)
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
        self.setWindowTitle("Vyom Data Nexus")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(1170, 710)

        self.current_dir = Path(start_dir) if start_dir and os.path.isdir(start_dir) else Path.home()
        self.history = [self.current_dir]
        self.hist_idx = 0
        self.view_mode = "folder"
        self.layout_style = "list"  # Clean Details List by default (no cluttered big cards!)
        self.active_filter = "All"
        self.selected_path = None
        self.clipboard_path = None
        self.store = load_tag_store()
        self.filter_pills = {}
        self.layout_btns = {}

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

        # Titlebar Tools
        bar_tools = QWidget()
        btl = QHBoxLayout(bar_tools)
        btl.setContentsMargins(0, 0, 8, 0)
        btl.setSpacing(6)
        nf_b = QPushButton("+ Folder")
        nf_b.clicked.connect(self._create_folder)
        btl.addWidget(nf_b)
        self.insp_toggle = QPushButton("Inspector")
        self.insp_toggle.clicked.connect(self._toggle_inspector)
        btl.addWidget(self.insp_toggle)
        dol_b = QPushButton("Dolphin ↗")
        dol_b.clicked.connect(lambda: launch_exec(f"dolphin '{self.current_dir}'"))
        btl.addWidget(dol_b)

        root.addWidget(ObsidianTitleBar(self, "VYOM DATA NEXUS", f"Spatial Explorer v{VYOM_VERSION}", extra_widget=bar_tools))

        body = QHBoxLayout()
        body.setContentsMargins(14, 2, 14, 0)
        body.setSpacing(12)

        # Left Sidebar
        lwrap = QWidget()
        lwrap.setFixedWidth(205)
        llay = QVBoxLayout(lwrap)
        llay.setContentsMargins(0, 0, 0, 0)
        llay.setSpacing(8)

        sections = [
            ("SPHERES", [
                ("Home", "folder", Path.home()),
                ("Documents", "folder", Path.home() / "Documents"),
                ("Downloads", "folder", Path.home() / "Downloads"),
                ("Pictures", "folder", Path.home() / "Pictures"),
                ("Desktop", "folder", Path.home() / "Desktop"),
            ]),
            ("VECTORS", [
                ("Recent Stream", "clock", "recent"),
                ("Starred Nodes", "star", "starred"),
                ("Trash Orbit", "trash", Path.home() / ".local/share/Trash/files"),
            ]),
            ("TAGS", [
                ("#Kailash", "tag", "tag:#Kailash"),
                ("#System", "tag", "tag:#System"),
                ("#Media", "tag", "tag:#Media"),
            ]),
        ]
        for stitle, entries in sections:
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

        # Center Workspace
        center = QVBoxLayout()
        center.setSpacing(8)

        # Navigation + Search Bar
        nav = QHBoxLayout()
        nav.setSpacing(6)
        self.btn_back = QPushButton("←")
        self.btn_back.setFixedWidth(34)
        self.btn_back.clicked.connect(self._go_back)
        self.btn_fwd = QPushButton("→")
        self.btn_fwd.setFixedWidth(34)
        self.btn_fwd.clicked.connect(self._go_forward)
        self.btn_up = QPushButton("↑")
        self.btn_up.setFixedWidth(34)
        self.btn_up.clicked.connect(self._go_up)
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

        # Filter + Sort + View Mode Switcher Bar
        vbar = QHBoxLayout()
        vbar.setSpacing(6)
        for fc in ("All", "Documents", "Media", "Code", "Archives"):
            b = QPushButton(fc)
            b.setProperty("pill", True)
            b.setProperty("active", fc == "All")
            b.clicked.connect(lambda _=False, c=fc: self._set_filter(c))
            self.filter_pills[fc] = b
            vbar.addWidget(b)

        vbar.addStretch()

        self.sort_cb = QComboBox()
        self.sort_cb.addItems(["Name A–Z", "Name Z–A", "Newest", "Largest"])
        self.sort_cb.currentIndexChanged.connect(self._load_directory)
        vbar.addWidget(self.sort_cb)

        for lkey, llbl in (("list", "List"), ("grid", "Grid"), ("gallery", "Gallery")):
            lb = QPushButton(llbl)
            lb.setProperty("pill", True)
            lb.setProperty("active", lkey == self.layout_style)
            lb.clicked.connect(lambda _=False, k=lkey: self._set_layout_style(k))
            self.layout_btns[lkey] = lb
            vbar.addWidget(lb)
        center.addLayout(vbar)

        # Stacked View Container: Page 0 = Clean Tree/List View, Page 1 = Grid/Gallery Scroll
        self.view_stack = QStackedWidget()

        self.tree = QTreeWidget()
        self.tree.setHeaderLabels(["Name", "Type", "Size", "Modified"])
        self.tree.setRootIsDecorated(False)
        self.tree.setAlternatingRowColors(False)
        self.tree.setColumnWidth(0, 310)
        self.tree.setColumnWidth(1, 95)
        self.tree.setColumnWidth(2, 95)
        self.tree.itemClicked.connect(self._on_tree_click)
        self.tree.itemDoubleClicked.connect(self._on_tree_dbl)
        self.tree.setContextMenuPolicy(Qt.CustomContextMenu)
        self.tree.customContextMenuRequested.connect(self._on_tree_menu)
        self.view_stack.addWidget(self.tree)

        self.scroll = QScrollArea()
        self.scroll.setWidgetResizable(True)
        self.grid_host = QWidget()
        self.grid_host.setStyleSheet("background: transparent;")
        self.grid = QGridLayout(self.grid_host)
        self.grid.setSpacing(10)
        self.scroll.setWidget(self.grid_host)
        self.view_stack.addWidget(self.scroll)

        center.addWidget(self.view_stack, 1)
        body.addLayout(center, 1)

        # Right Collapsible Contextual Inspector
        self.insp = QFrame()
        self.insp.setFixedWidth(244)
        self.insp.setStyleSheet("QFrame { background: #121824; border: 1px solid rgba(245, 158, 11, 0.35); border-radius: 15px; }")
        il = QVBoxLayout(self.insp)
        il.setContentsMargins(13, 12, 13, 12)
        il.setSpacing(8)

        ih = QLabel("Contextual Inspector")
        ih.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 12.5px; border: none;")
        il.addWidget(ih)

        self.insp_thumb = QLabel("Select an item")
        self.insp_thumb.setFixedHeight(104)
        self.insp_thumb.setAlignment(Qt.AlignCenter)
        self.insp_thumb.setStyleSheet("background: #0B0F17; border: 1.5px solid rgba(245,158,11,0.40); border-radius: 12px; color: #94A3B8;")
        il.addWidget(self.insp_thumb)

        self.insp_name = QLabel("No selection")
        self.insp_name.setWordWrap(True)
        self.insp_name.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 12.5px; border: none;")
        il.addWidget(self.insp_name)

        self.insp_meta = QLabel("Type: —\nSize: —\nOwner: —\nSHA-256: —\nTags: —")
        self.insp_meta.setWordWrap(True)
        self.insp_meta.setStyleSheet("color: #CBD5E1; font-size: 10.8px; border: none;")
        il.addWidget(self.insp_meta)

        for lbl, ik, cb in (
            ("Open Item", "open", self._open_selected),
            ("Rename Item", "file", self._rename_selected),
            ("Toggle Starred", "star", self._toggle_star),
            ("Tag #Kailash", "tag", lambda: self._toggle_tag("#Kailash")),
            ("Move to Trash", "trash", self._trash_selected),
        ):
            b = QPushButton(f"  {lbl}")
            b.setIcon(svg_icon(ik, "#F59E0B", 15))
            b.setStyleSheet("QPushButton { text-align: left; padding: 7px 10px; background: #171F2E; border: 1px solid rgba(245,158,11,0.38); border-radius: 9px; color: #F8FAFC; font-size: 11px; } QPushButton:hover { background: #2D2212; border: 1px solid #FBBF24; }")
            b.clicked.connect(cb)
            il.addWidget(b)
        il.addStretch()
        body.addWidget(self.insp)

        root.addLayout(body, 1)

        # Bottom Storage Strip
        srow = QHBoxLayout()
        srow.setContentsMargins(16, 0, 16, 0)
        t = get_telemetry()
        slbl = QLabel(f"Storage: {t['disk_used_gb']} GB / {t['disk_total_gb']} GB used ({t['disk_pct']}%)")
        slbl.setStyleSheet("color: #94A3B8; font-size: 11px;")
        srow.addWidget(slbl)
        sbar = QProgressBar()
        sbar.setFixedSize(160, 7)
        sbar.setTextVisible(False)
        sbar.setValue(t["disk_pct"])
        sbar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 3px; } QProgressBar::chunk { background: #F59E0B; border-radius: 3px; }")
        srow.addWidget(sbar)
        srow.addStretch()
        self.count_lbl = QLabel("Ready")
        self.count_lbl.setStyleSheet("color: #CBD5E1; font-size: 11px;")
        srow.addWidget(self.count_lbl)
        root.addLayout(srow)

    def _toggle_inspector(self):
        self.insp.setVisible(not self.insp.isVisible())

    def _push_dir(self, new_dir: Path):
        self.current_dir = new_dir
        self.view_mode = "folder"
        self.history = self.history[: self.hist_idx + 1]
        if not self.history or self.history[-1] != new_dir:
            self.history.append(new_dir)
            self.hist_idx = len(self.history) - 1
        self._load_directory()

    def _go_back(self):
        if self.hist_idx > 0:
            self.hist_idx -= 1
            self.current_dir = self.history[self.hist_idx]
            self.view_mode = "folder"
            self._load_directory()

    def _go_forward(self):
        if self.hist_idx < len(self.history) - 1:
            self.hist_idx += 1
            self.current_dir = self.history[self.hist_idx]
            self.view_mode = "folder"
            self._load_directory()

    def _go_up(self):
        if self.current_dir.parent != self.current_dir:
            self._push_dir(self.current_dir.parent)

    def _navigate(self, target):
        if isinstance(target, Path):
            if target.is_dir():
                self._push_dir(target)
        else:
            self.view_mode = str(target)
            self._load_directory()

    def _set_filter(self, fc: str):
        self.active_filter = fc
        for k, b in self.filter_pills.items():
            b.setProperty("active", k == fc)
            b.style().unpolish(b)
            b.style().polish(b)
        self._load_directory()

    def _set_layout_style(self, lkey: str):
        self.layout_style = lkey
        for k, b in self.layout_btns.items():
            b.setProperty("active", k == lkey)
            b.style().unpolish(b)
            b.style().polish(b)
        self._load_directory()

    def _matches(self, p: Path) -> bool:
        if self.active_filter == "All" or p.is_dir():
            return True
        ext = p.suffix.lower()
        return (
            (self.active_filter == "Documents" and ext in DOC_EXTS)
            or (self.active_filter == "Media" and ext in MEDIA_EXTS)
            or (self.active_filter == "Code" and ext in CODE_EXTS)
            or (self.active_filter == "Archives" and ext in ARCH_EXTS)
        )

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
        self.btn_back.setEnabled(self.hist_idx > 0)
        self.btn_fwd.setEnabled(self.hist_idx < len(self.history) - 1)
        q = self.search.text().strip().lower()

        paths = []
        if self.view_mode == "recent":
            self.crumb.setText("Nexus  ›  Recent Stream")
            paths = get_recent_files(24, include_desktop_files=False)
        elif self.view_mode == "starred":
            self.crumb.setText("Nexus  ›  Starred Nodes")
            paths = [Path(p) for p in self.store.get("starred", []) if Path(p).exists()]
        elif self.view_mode.startswith("tag:"):
            tag = self.view_mode.split(":", 1)[1]
            self.crumb.setText(f"Nexus  ›  Tag  ›  {tag}")
            paths = [Path(p) for p, tl in self.store.get("tags", {}).items() if tag in tl and Path(p).exists()]
        else:
            self.crumb.setText("  ›  ".join(["Nexus"] + [x for x in self.current_dir.parts if x != "/"]))
            try:
                paths = [p for p in self.current_dir.iterdir() if not p.name.startswith(".")]
            except Exception:
                paths = []

        visible = self._sort_paths([p for p in paths if self._matches(p) and (not q or q in p.name.lower())])
        self.count_lbl.setText(f"{len(visible)} items")

        if self.layout_style == "list":
            self.view_stack.setCurrentIndex(0)
            self.tree.clear()
            for p in visible[:200]:
                ext = p.suffix.lower()
                ptype = "Folder" if p.is_dir() else (ext[1:].upper() if ext else "File")
                try:
                    st = p.stat()
                    sz = "—" if p.is_dir() else fmt_size(st.st_size)
                    mod = time.strftime("%b %d, %H:%M", time.localtime(st.st_mtime))
                except Exception:
                    sz, mod = "—", "—"
                item = QTreeWidgetItem([p.name, ptype, sz, mod])
                item.setData(0, Qt.UserRole, str(p))
                item.setIcon(0, svg_icon("folder" if p.is_dir() else "file", "#FBBF24" if p.is_dir() else "#94A3B8", 16))
                self.tree.addTopLevelItem(item)
        else:
            self.view_stack.setCurrentIndex(1)
            while self.grid.count():
                it = self.grid.takeAt(0)
                if it.widget():
                    it.widget().deleteLater()
            is_gal = self.layout_style == "gallery"
            cols = 3 if is_gal else 3
            for idx, p in enumerate(visible[:90]):
                r, c = divmod(idx, cols)
                tile = CompactGridTile(p, self._select_item, self._open_item, self._show_item_menu, gallery=is_gal, selected=(p == self.selected_path))
                self.grid.addWidget(tile, r, c)

        if visible and (self.selected_path is None or self.selected_path not in visible):
            self._select_item(visible[0], refresh_grid=False)

    def _on_tree_click(self, item, _col):
        p = Path(item.data(0, Qt.UserRole))
        self._select_item(p, refresh_grid=False)

    def _on_tree_dbl(self, item, _col):
        p = Path(item.data(0, Qt.UserRole))
        self._open_item(p)

    def _on_tree_menu(self, pos):
        item = self.tree.itemAt(pos)
        if item:
            p = Path(item.data(0, Qt.UserRole))
            self._select_item(p, refresh_grid=False)
            self._show_item_menu(p, self.tree.viewport().mapToGlobal(pos))

    def _show_item_menu(self, path: Path, global_pos):
        menu = QMenu(self)
        menu.setStyleSheet("QMenu { background: #121824; border: 1px solid #F59E0B; border-radius: 10px; padding: 6px; color: #F8FAFC; } QMenu::item { padding: 6px 14px; border-radius: 6px; } QMenu::item:selected { background: #2D2212; color: #FCD34D; }")
        menu.addAction("Open", lambda: self._open_item(path))
        menu.addAction("Rename", self._rename_selected)
        menu.addAction("Copy", lambda: setattr(self, "clipboard_path", path))
        if self.clipboard_path and self.clipboard_path.exists():
            menu.addAction(f"Paste '{self.clipboard_path.name}' Here", self._paste_here)
        menu.addAction("Open Terminal Here", lambda: launch_exec(f"konsole --workdir '{path if path.is_dir() else path.parent}'"))
        menu.addSeparator()
        menu.addAction("Move to Trash", self._trash_selected)
        menu.exec(global_pos)

    def _select_item(self, path: Path, refresh_grid: bool = True):
        self.selected_path = path
        self.insp_name.setText(path.name)
        ext = path.suffix.lower()
        if path.is_file() and ext in IMAGE_EXTS:
            px = QPixmap(str(path))
            if not px.isNull():
                self.insp_thumb.setPixmap(px.scaled(214, 98, Qt.KeepAspectRatio, Qt.SmoothTransformation))
            else:
                self.insp_thumb.setText("Image")
        else:
            self.insp_thumb.setPixmap(svg_icon("folder" if path.is_dir() else "file", "#FBBF24", 42).pixmap(42, 42))

        try:
            st = path.stat()
            owner = pwd.getpwuid(st.st_uid).pw_name
            sz = "Folder" if path.is_dir() else fmt_size(st.st_size)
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
        tags = ", ".join(self.store.get("tags", {}).get(str(path), [])) or "None"
        self.insp_meta.setText(f"Type: {'Folder' if path.is_dir() else (ext or 'File')}\nSize: {sz}\nOwner: {owner}\nSHA-256: {sha}\nTags: {tags}")
        if refresh_grid and self.layout_style != "list":
            self._load_directory()

    def _open_item(self, path: Path):
        if path.is_dir():
            self._push_dir(path)
        else:
            launch_exec(f"xdg-open '{path}'")

    def _open_selected(self):
        if self.selected_path:
            self._open_item(self.selected_path)

    def _create_folder(self):
        name, ok = QInputDialog.getText(self, "New Folder", "Folder name:")
        if ok and name.strip():
            try:
                (self.current_dir / name.strip()).mkdir(exist_ok=False)
                self._load_directory()
            except Exception:
                pass

    def _rename_selected(self):
        if not self.selected_path:
            return
        name, ok = QInputDialog.getText(self, "Rename", "New name:", text=self.selected_path.name)
        if ok and name.strip() and name.strip() != self.selected_path.name:
            try:
                new_p = self.selected_path.parent / name.strip()
                self.selected_path.rename(new_p)
                self.selected_path = new_p
                self._load_directory()
            except Exception:
                pass

    def _paste_here(self):
        if not self.clipboard_path or not self.clipboard_path.exists():
            return
        dest = self.current_dir / self.clipboard_path.name
        if dest.exists():
            dest = self.current_dir / f"{self.clipboard_path.stem}_copy{self.clipboard_path.suffix}"
        try:
            if self.clipboard_path.is_dir():
                shutil.copytree(self.clipboard_path, dest)
            else:
                shutil.copy2(self.clipboard_path, dest)
            self._load_directory()
        except Exception:
            pass

    def _trash_selected(self):
        if not self.selected_path or not self.selected_path.exists():
            return
        try:
            r = subprocess.run(["gio", "trash", str(self.selected_path)], capture_output=True)
            if r.returncode != 0:
                trash_dir = Path.home() / ".local/share/Trash/files"
                trash_dir.mkdir(parents=True, exist_ok=True)
                shutil.move(str(self.selected_path), str(trash_dir / self.selected_path.name))
            self.selected_path = None
            self._load_directory()
        except Exception:
            pass

    def _toggle_star(self):
        if not self.selected_path:
            return
        sp = str(self.selected_path)
        st = self.store.setdefault("starred", [])
        st.remove(sp) if sp in st else st.append(sp)
        save_tag_store(self.store)
        self._select_item(self.selected_path, refresh_grid=False)

    def _toggle_tag(self, tag: str):
        if not self.selected_path:
            return
        sp = str(self.selected_path)
        cur = self.store.setdefault("tags", {}).setdefault(sp, [])
        cur.remove(tag) if tag in cur else cur.append(tag)
        save_tag_store(self.store)
        self._select_item(self.selected_path, refresh_grid=False)


def main():
    app = QApplication(sys.argv)
    app.setStyleSheet(OBSIDIAN_QSS)
    win = VyomDataNexus(sys.argv[1] if len(sys.argv) > 1 else None)
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_DATA_PY

chmod +x /usr/lib/vyom/*.py

# Native Vyom Updater executable (FIXES missing executable permissions bug!)
cat <<'EOF_BIN_UPDATER' > /usr/bin/vyom-updater
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_updater.py "$@"
EOF_BIN_UPDATER

# Ensure vyom-marg exists and is executable (for 1-click Kailash/Tapas/Dhyan switching)
cat <<'EOF_BIN_MARG' > /usr/bin/vyom-marg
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
EOF_BIN_MARG

cat <<'EOF_BIN_DAEMON' > /usr/bin/vyom-shell-daemon
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_shell_daemon.py "$@"
EOF_BIN_DAEMON

cat <<'EOF_BIN_PORTAL' > /usr/bin/vyom-nexus-portal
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
EOF_BIN_PORTAL

cat <<'EOF_BIN_CANOPY' > /usr/bin/vyom-app-canopy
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
EOF_BIN_CANOPY

cat <<'EOF_BIN_MENU' > /usr/bin/vyom-context-menu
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
EOF_BIN_MENU

cat <<'EOF_BIN_CORE' > /usr/bin/vyom-system-core
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_system_core.py "$@"
EOF_BIN_CORE

cat <<'EOF_BIN_DATA' > /usr/bin/vyom-data-nexus
#!/usr/bin/env bash
exec python3 /usr/lib/vyom/vyom_data_nexus.py "$@"
EOF_BIN_DATA

# Guarantee executable permissions on EVERY /usr/bin/vyom-* binary (prevents mobile upload 0644 bug!)
chmod +x /usr/bin/vyom-*

cat <<'EOF_AUTO_DAEMON' > /etc/xdg/autostart/vyom-shell-daemon.desktop
[Desktop Entry]
Type=Application
Name=Vyom Shell Daemon
Exec=/usr/bin/vyom-shell-daemon
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
EOF_AUTO_DAEMON

# ------------------------------------------------------------------
# 6. Desktop Entries & Vyom-Only Desktop Right-Click Service Menu
# ------------------------------------------------------------------
cat <<'EOF_DESK1' > /usr/share/applications/vyom-nexus-portal.desktop
[Desktop Entry]
Type=Application
Name=Vyom Start
GenericName=Start Menu & OS Hub
Exec=/usr/bin/vyom-nexus-portal
Icon=/usr/share/vyom/assets/vyom-logo-start.png
Categories=System;
StartupNotify=false
EOF_DESK1

cat <<'EOF_DESK2' > /usr/share/applications/vyom-app-canopy.desktop
[Desktop Entry]
Type=Application
Name=Vyom Prism
GenericName=All Applications Drawer
Exec=/usr/bin/vyom-app-canopy
Icon=/usr/share/vyom/assets/vyom-app-canopy.png
Categories=System;
StartupNotify=false
EOF_DESK2

cat <<'EOF_DESK3' > /usr/share/applications/vyom-system-core.desktop
[Desktop Entry]
Type=Application
Name=Vyom System Core
GenericName=Settings & Control Hub
Exec=/usr/bin/vyom-system-core
Icon=/usr/share/vyom/assets/vyom-system-core.png
Categories=Settings;System;
EOF_DESK3

cat <<'EOF_DESK4' > /usr/share/applications/vyom-data-nexus.desktop
[Desktop Entry]
Type=Application
Name=Vyom Data Nexus
GenericName=Spatial File Explorer
Exec=/usr/bin/vyom-data-nexus %u
Icon=/usr/share/vyom/assets/vyom-data-nexus.png
Categories=System;FileManager;
EOF_DESK4

cat <<'EOF_DESK5' > /usr/share/applications/vyom-terminal.desktop
[Desktop Entry]
Type=Application
Name=Vyom Terminal
GenericName=Terminal (Konsole)
Exec=konsole
Icon=/usr/share/vyom/assets/vyom-terminal.png
Categories=System;TerminalEmulator;
EOF_DESK5

cat <<'EOF_DESK6' > /usr/share/applications/vyom-updater.desktop
[Desktop Entry]
Type=Application
Name=Vyom Update
GenericName=Atomic System Updater
Exec=/usr/bin/vyom-updater
Icon=/usr/share/vyom/assets/vyom-updater.png
Categories=System;
EOF_DESK6

cat <<'EOF_KIOMENU' > /usr/share/kio/servicemenus/vyom-desktop-actions.desktop
[Desktop Entry]
Type=Service
MimeType=inode/directory;
Actions=VyomCore;VyomAesthetics;VyomDisplay;VyomQuickMenu;VyomTerm;VyomKDE;
X-KDE-Priority=TopLevel

[Desktop Action VyomCore]
Name=Open Vyom System Core
Icon=/usr/share/vyom/assets/vyom-system-core.png
Exec=/usr/bin/vyom-system-core

[Desktop Action VyomAesthetics]
Name=Wallpaper & Aesthetics Studio
Icon=/usr/share/vyom/assets/vyom-logo-start.png
Exec=/usr/bin/vyom-system-core --page aesthetics

[Desktop Action VyomDisplay]
Name=Display & Scaling Settings
Icon=/usr/share/vyom/assets/vyom-system-core.png
Exec=/usr/bin/vyom-system-core --page display

[Desktop Action VyomQuickMenu]
Name=Vyom Quick Context Menu
Icon=/usr/share/vyom/assets/vyom-app-canopy.png
Exec=/usr/bin/vyom-context-menu

[Desktop Action VyomTerm]
Name=Open Terminal Here
Icon=/usr/share/vyom/assets/vyom-terminal.png
Exec=konsole --workdir %f

[Desktop Action VyomKDE]
Name=Advanced Linux / KDE Settings
Icon=preferences-system
Exec=systemsettings
EOF_KIOMENU

# ------------------------------------------------------------------
# 7. Upgrade vyom-apply-ui to v2.3.0
#    - Disables KDE login splash (ksplashrc)
#    - Vertical Left-Edge Desktop Icon Arrangement (arrangement=1)
#    - Hides Vyom Prism Start Menu from Taskbar/Pager via KWin Rules
#    - Complete Center Dock + Complete Right Status Pill + Klassy Win11
# ------------------------------------------------------------------
cat <<'EOF_APPLY_UI' > /usr/bin/vyom-apply-ui
#!/usr/bin/env bash
set -euo pipefail

TARGET_REV="2.3.0"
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

# 1. Color Scheme, Wallpaper, Inter Fonts, Papirus-Dark Icons, Skip KDE Splash & Lock Wallpaper
plasma-apply-colorscheme VyomObsidianAmber >/dev/null 2>&1 || true
plasma-apply-wallpaperimage /usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png >/dev/null 2>&1 || true

kwriteconfig6 --file kdeglobals --group General --key font "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key menuFont "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group General --key toolBarFont "Inter,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file kdeglobals --group WM --key activeFont "Inter,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1"

if [[ -d /usr/share/icons/Papirus-Dark ]]; then
    kwriteconfig6 --file kdeglobals --group Icons --key Theme "Papirus-Dark"
else
    kwriteconfig6 --file kdeglobals --group Icons --key Theme "breeze-dark"
fi

# Eliminate the "Plasma Made by KDE" post-login loading splash
kwriteconfig6 --file ksplashrc --group KSplash --key Engine "none"
kwriteconfig6 --file ksplashrc --group KSplash --key Theme "None"
mkdir -p "$HOME/.config/kdedefaults"
printf '[KSplash]
Engine=none
Theme=None
' > "$HOME/.config/kdedefaults/ksplashrc"

# Rich Himalayan Lock Screen Wallpaper
kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin "org.kde.image"
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file:///usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key FillMode 2

# 2. Prevent Vyom Prism Start Menu from appearing as a Taskbar window thumbnail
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

# 3. Populate 6 Clean Desktop Icons (Vertically Down Left Edge)
DESKTOP_DIR="$HOME/Desktop"
mkdir -p "$DESKTOP_DIR"

cat <<'EOF_D1' > "$DESKTOP_DIR/Home - Data Nexus.desktop"
[Desktop Entry]
Type=Application
Name=Home / Data Nexus
Exec=/usr/bin/vyom-data-nexus
Icon=/usr/share/vyom/assets/vyom-data-nexus.png
EOF_D1

cat <<'EOF_D2' > "$DESKTOP_DIR/Vyom System Core.desktop"
[Desktop Entry]
Type=Application
Name=Vyom System Core
Exec=/usr/bin/vyom-system-core
Icon=/usr/share/vyom/assets/vyom-system-core.png
EOF_D2

cat <<'EOF_D3' > "$DESKTOP_DIR/Vyom Update.desktop"
[Desktop Entry]
Type=Application
Name=Vyom Update
Exec=/usr/bin/vyom-updater
Icon=/usr/share/vyom/assets/vyom-updater.png
EOF_D3

cat <<'EOF_D4' > "$DESKTOP_DIR/Terminal.desktop"
[Desktop Entry]
Type=Application
Name=Terminal
Exec=konsole
Icon=/usr/share/vyom/assets/vyom-terminal.png
EOF_D4

cat <<'EOF_D5' > "$DESKTOP_DIR/Firefox.desktop"
[Desktop Entry]
Type=Application
Name=Firefox
Exec=flatpak run org.mozilla.firefox
Icon=org.mozilla.firefox
EOF_D5

cat <<'EOF_D6' > "$DESKTOP_DIR/Trash.desktop"
[Desktop Entry]
Type=Link
Name=Trash
URL=trash:/
Icon=/usr/share/vyom/assets/vyom-trash.png
EOF_D6

chmod +x "$DESKTOP_DIR"/*.desktop || true

# 4. Zero-Lag Performance Tuning & Klassy Windows 11 Buttons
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
    mkdir -p "$HOME/.config"
    echo "tapas" > "$HOME/.config/vyom-marg-mode"
else
    kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
    kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 11
    kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0.75
    mkdir -p "$HOME/.config"
    echo "kailash" > "$HOME/.config/vyom-marg-mode"
fi

if command -v klassy-settings >/dev/null 2>&1 ||    [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration3/org.kde.klassy.so ]] ||    [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration3/klassy.so ]] ||    [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration2/org.kde.klassy.so ]]; then
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library "org.kde.klassy"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "Klassy"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"
    mkdir -p "$HOME/.config/klassy"
    cp -f /etc/xdg/klassy/klassyrc "$HOME/.config/klassy/klassyrc" 2>/dev/null || true
fi

# Strip KDE's stock desktop right-click clutter so Vyom OS actions take priority
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "add panel" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "add widgets" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "configure" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "configure shortcuts" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "manage containments" false

# 5. Configure Left-Edge Vertical Desktop Icons + Complete Split Floating Dock
PLASMA_JS='
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png");
    d.writeConfig("FillMode", 2);
    // Align 6 desktop icons cleanly in a vertical column along the left edge
    d.currentConfigGroup = ["General"];
    d.writeConfig("arrangement", 1);
    d.writeConfig("alignment", 0);
    d.writeConfig("positions", "");
}

var oldPanels = panels();
for (var p = 0; p < oldPanels.length; p++) {
    oldPanels[p].remove();
}

// --- Pill 1: Centered Floating Dock ---
var dock = new Panel();
dock.location = "bottom";
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = true;
dock.height = 54;
dock.hiding = "none";

var portalBtn = dock.addWidget("org.kde.plasma.icon");
portalBtn.currentConfigGroup = ["General"];
portalBtn.writeConfig("url", "file:///usr/share/applications/vyom-nexus-portal.desktop");

var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "preferred://browser",
    "applications:vyom-data-nexus.desktop",
    "applications:vyom-terminal.desktop",
    "applications:vyom-system-core.desktop",
    "applications:vyom-updater.desktop"
]);
tasks.writeConfig("groupingStrategy", 1);

var canopyBtn = dock.addWidget("org.kde.plasma.icon");
canopyBtn.currentConfigGroup = ["General"];
canopyBtn.writeConfig("url", "file:///usr/share/applications/vyom-app-canopy.desktop");

// --- Pill 2: Complete Bottom-Right Floating Status Pill ---
var statusPill = new Panel();
statusPill.location = "bottom";
statusPill.alignment = "right";
statusPill.lengthMode = "fit";
statusPill.floating = true;
statusPill.height = 46;
statusPill.hiding = "none";

statusPill.addWidget("org.kde.plasma.networkmanagement");
statusPill.addWidget("org.kde.plasma.volume");
statusPill.addWidget("org.kde.plasma.battery");
statusPill.addWidget("org.kde.plasma.notifications");

var clock = statusPill.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateFormat", "shortDate");
'

busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$PLASMA_JS" >/dev/null 2>&1 || true
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true

pkill -f vyom_shell_daemon.py >/dev/null 2>&1 || true
nohup /usr/bin/vyom-shell-daemon >/dev/null 2>&1 &

mkdir -p "$(dirname "$STATE_FILE")"
echo "$TARGET_REV" > "$STATE_FILE"

sleep 1
systemctl --user restart plasma-plasmashell.service >/dev/null 2>&1 || true
EOF_APPLY_UI

chmod +x /usr/bin/vyom-apply-ui /usr/bin/vyom-*

if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme vyom || true
fi

gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
gtk-update-icon-cache -f /usr/share/icons/Papirus-Dark >/dev/null 2>&1 || true
update-desktop-database /usr/share/applications >/dev/null 2>&1 || true

echo "================================================================="
echo "  Vyom OS v2.3.0 installation completed cleanly!"
echo "================================================================="
