#!/usr/bin/env bash
set -euo pipefail

echo "================================================================="
echo "  Vyom OS v2.2.0 Complete Installer (3D VFX + Instant Daemon)"
echo "================================================================="

mkdir -p /usr/lib/vyom /usr/share/vyom/assets /usr/share/applications
mkdir -p /usr/share/plymouth/themes/vyom /usr/share/sddm/themes/vyom-obsidian
mkdir -p /usr/share/kio/servicemenus /etc/plymouth /etc/sddm.conf.d /etc/xdg/klassy /etc/xdg/autostart

# ------------------------------------------------------------------
# 1. Release Branding, Klassy Win11 Preset & 3D VFX Plymouth Script
# ------------------------------------------------------------------
cat <<'EOF_RELEASE' > /etc/vyom-release
VYOM_NAME="Vyom OS"
VYOM_VERSION="2.2.0"
VYOM_CODENAME="Obsidian Glass"
VYOM_UI_REVISION="2026.12.29-v220"
EOF_RELEASE

cat <<'EOF_ABOUT' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/vyom/assets/vyom-logo.png
Website=https://github.com/shiv1008/vyom-os
Variant=Obsidian Glass (v2.2.0)
EOF_ABOUT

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

cat <<'EOF_PLYMOUTH_CONF' > /etc/plymouth/plymouthd.conf
[Daemon]
Theme=vyom
ShowDelay=0
DeviceTimeout=8
EOF_PLYMOUTH_CONF

cat <<'EOF_PLYMOUTH' > /usr/share/plymouth/themes/vyom/vyom.plymouth
[Plymouth Theme]
Name=Vyom OS
Description=Vyom OS 3D VFX Animated Boot, Shutdown & Restart Splash
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/vyom
ScriptFile=/usr/share/plymouth/themes/vyom/vyom.script
EOF_PLYMOUTH

cat <<'EOF_PLYMOUTH_SCRIPT' > /usr/share/plymouth/themes/vyom/vyom.script
# Vyom OS v2.2.0 — 3D VFX Animated Boot, Shutdown & Restart Splash
Window.SetBackgroundTopColor(0.0, 0.0, 0.0);
Window.SetBackgroundBottomColor(0.0, 0.0, 0.0);

sw = Window.GetWidth();
sh = Window.GetHeight();
cx = sw / 2;
cy = sh / 2;

mode = Plymouth.GetMode();

# Volumetric golden light flare (behind emblem)
flare_img = Image("flare.png");
flare_sp = Sprite(flare_img);
flare_sp.SetX(cx - flare_img.GetWidth() / 2);
flare_sp.SetY(cy - flare_img.GetHeight() / 2 - 24);
flare_sp.SetZ(2);

# Outer & Inner rotating 3D golden geometric rings
ring_outer_base = Image("ring_outer.png");
ring_outer_sp = Sprite(ring_outer_base);
ring_outer_sp.SetZ(4);

ring_inner_base = Image("ring_inner.png");
ring_inner_sp = Sprite(ring_inner_base);
ring_inner_sp.SetZ(6);

# Winged V, Trishul, Meditating Shiva & VYOM OS centerpiece
hero_img = Image("hero.png");
hero_sp = Sprite(hero_img);
hero_sp.SetX(cx - hero_img.GetWidth() / 2);
hero_sp.SetY(cy - hero_img.GetHeight() / 2 - 8);
hero_sp.SetZ(12);

# Drifting golden ember particles (14 lightweight sprites for smooth VM framerate)
ember_img = Image("ember.png");
ember_count = 14;
for (i = 0; i < ember_count; i++) {
    e[i].sp = Sprite(ember_img);
    e[i].x = cx - 380 + ((i * 197) % 760);
    e[i].y = cy - 220 + ((i * 131) % 440);
    e[i].speed = 0.7 + ((i % 4) * 0.35);
    e[i].phase = i * 0.6;
    e[i].sp.SetZ(15);
}

# Golden progress track & animated glider
bar_bg_img = Image("bar_bg.png");
bar_bg_sp = Sprite(bar_bg_img);
bar_bg_sp.SetX(cx - bar_bg_img.GetWidth() / 2);
bar_bg_sp.SetY(cy + 270);
bar_bg_sp.SetZ(20);

bar_fg_img = Image("bar_fg.png");
bar_fg_sp = Sprite(bar_fg_img);
bar_fg_sp.SetY(cy + 270);
bar_fg_sp.SetZ(21);

# Mode-aware status subtitle
status_txt = "AWAKENING VYOM OS";
if (mode == "shutdown") status_txt = "ENTERING SLUMBER  •  SHUTTING DOWN";
if (mode == "reboot")   status_txt = "REINITIALIZING VYOM CORE  •  RESTARTING";
if (mode == "updates")  status_txt = "APPLYING VYOM SYSTEM UPDATE";

sub_img = Image.Text(status_txt, 0.96, 0.78, 0.38);
sub_sp = Sprite(sub_img);
sub_sp.SetX(cx - sub_img.GetWidth() / 2);
sub_sp.SetY(cy + 290);
sub_sp.SetZ(22);

t = 0;
angle_outer = 0;
angle_inner = 0;
intro = 0.0;

fun refresh_callback() {
    t += 0.06;

    if (mode == "shutdown") {
        # Reverse energy collapse: rings slow & dim smoothly
        angle_outer -= 0.014;
        angle_inner += 0.022;
        if (intro < 1.0) intro += 0.03;
        hero_alpha = 1.0 - (0.35 * intro);
        flare_alpha = 0.70 - (0.45 * intro);
    } else if (mode == "reboot") {
        # Energetic double-ring spin
        angle_outer += 0.024;
        angle_inner -= 0.036;
        if (intro < 1.0) intro += 0.05;
        hero_alpha = intro;
        flare_alpha = 0.65 + 0.30 * Math.Sin(t * 2.0);
    } else {
        # Boot emergence: smooth fade-in + volumetric glow breathing
        angle_outer += 0.015;
        angle_inner -= 0.024;
        if (intro < 1.0) intro += 0.04;
        hero_alpha = intro;
        flare_alpha = intro * (0.62 + 0.28 * Math.Sin(t * 1.4));
    }

    hero_sp.SetOpacity(hero_alpha);
    flare_sp.SetOpacity(flare_alpha);

    rot_out = ring_outer_base.Rotate(angle_outer);
    ring_outer_sp.SetImage(rot_out);
    ring_outer_sp.SetX(cx - rot_out.GetWidth() / 2);
    ring_outer_sp.SetY(cy - rot_out.GetHeight() / 2 - 22);
    ring_outer_sp.SetOpacity(hero_alpha * 0.78);

    rot_in = ring_inner_base.Rotate(angle_inner);
    ring_inner_sp.SetImage(rot_in);
    ring_inner_sp.SetX(cx - rot_in.GetWidth() / 2);
    ring_inner_sp.SetY(cy - rot_in.GetHeight() / 2 - 22);
    ring_inner_sp.SetOpacity(hero_alpha * 0.90);

    # Animate floating golden embers
    for (i = 0; i < ember_count; i++) {
        if (mode == "shutdown") {
            e[i].y += e[i].speed;
            if (e[i].y > cy + 250) e[i].y = cy - 230;
        } else {
            e[i].y -= e[i].speed;
            if (e[i].y < cy - 250) e[i].y = cy + 230;
        }
        ex = e[i].x + 14 * Math.Sin(t + e[i].phase);
        e[i].sp.SetX(ex);
        e[i].sp.SetY(e[i].y);
        e[i].sp.SetOpacity(hero_alpha * (0.35 + 0.55 * Math.Abs(Math.Sin(t + e[i].phase))));
    }

    # Animated amber progress glider
    span = bar_bg_img.GetWidth() - bar_fg_img.GetWidth();
    glide = 0.5 + 0.5 * Math.Sin(t * 1.6);
    bar_fg_sp.SetX(cx - bar_bg_img.GetWidth() / 2 + glide * span);
    bar_bg_sp.SetOpacity(hero_alpha * 0.85);
    bar_fg_sp.SetOpacity(hero_alpha);
    sub_sp.SetOpacity(hero_alpha * 0.92);
}
Plymouth.SetRefreshFunction(refresh_callback);

msg_sp = Sprite();
msg_sp.SetZ(25);
fun message_callback(text) {
    mi = Image.Text(text, 0.85, 0.75, 0.52);
    msg_sp.SetImage(mi);
    msg_sp.SetX(cx - mi.GetWidth() / 2);
    msg_sp.SetY(cy + 318);
}
Plymouth.SetMessageFunction(message_callback);
EOF_PLYMOUTH_SCRIPT

# ------------------------------------------------------------------
# 2. Build SDDM Obsidian Glass Qt6 Login Screen (No Empty Screen!)
# ------------------------------------------------------------------
cat <<'EOF_SDDM_CONF' > /etc/sddm.conf.d/99-vyom.conf
[Theme]
Current=vyom-obsidian
CursorTheme=breeze_cursors
EOF_SDDM_CONF

cat <<'EOF_SDDM_META' > /usr/share/sddm/themes/vyom-obsidian/metadata.desktop
[SddmGreeterTheme]
Name=Vyom Obsidian Glass
Description=Vyom OS v2.2.0 Himalayan Twilight Obsidian Glass Login
Author=Vyom OS
Version=2.2.0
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
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0B0E14"

    property string currentUser: userModel.lastUser || "shiv"
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0

    Image {
        anchors.fill: parent
        source: "/usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#770B0E14" }
            GradientStop { position: 0.55; color: "#330B0E14" }
            GradientStop { position: 1.0; color: "#AA0B0E14" }
        }
    }

    // Large Elegant Top Clock & Date
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.12
        spacing: 4

        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(new Date(), "hh:mm")
            color: "#F8FAFC"
            font.pixelSize: 82
            font.weight: Font.DemiBold
        }
        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
            color: "#E2E8F0"
            font.pixelSize: 20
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
        width: 350
        height: 318
        radius: 24
        color: "#D8101622"
        border.color: "#F59E0B"
        border.width: 1.5
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 85

        Column {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 14

            Image {
                width: 66; height: 66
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
                font.letterSpacing: 3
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
                color: "#EE182132"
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
        spacing: 14

        Repeater {
            model: [
                { label: "Sleep", action: "suspend" },
                { label: "Restart", action: "reboot" },
                { label: "Power Off", action: "poweroff" }
            ]
            Rectangle {
                width: 88; height: 34; radius: 17
                color: "#CC141B29"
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
}
EOF_SDDM_QML

# ------------------------------------------------------------------
# 3. Process Emblem, 3D VFX Plymouth Sprites & All 6 Custom Icons
# ------------------------------------------------------------------
cat <<'EOF_ASSETS_PY' > /usr/lib/vyom/process_assets.py
#!/usr/bin/env python3
"""Vyom OS v2.2.0 Asset & 3D VFX Plymouth Generator.
- Processes 32533.png into watermark-free transparent emblem across Dock, Lock Screen, Login & Apps.
- Processes 32577.png (if uploaded) OR builds a 3D VFX winged-ring centerpiece from 32533.png.
- Generates animated Plymouth 3D VFX layers (rotating concentric golden rings, volumetric flare, embers)
  that run on Boot, Shutdown, AND Restart.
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


def build_plymouth_vfx_layers(full_rgba, hero_src):
    """Build pure-black 3D VFX animated Plymouth sprites (hero + rotating golden rings + flare + embers)."""
    # 1. Hero centerpiece (1024x576)
    if hero_src and os.path.isfile(hero_src):
        im = Image.open(hero_src).convert("RGB")
        arr = np.array(im, dtype=np.uint8)
        h, w, _ = arr.shape
        # Cleanly erase bottom-right sparkle watermark on 16:9 image
        arr[int(h * 0.84):, int(w * 0.90):] = 0
        hero = Image.fromarray(arr, "RGB").resize((1024, 576), Image.Resampling.LANCZOS)
        # Convert pure black exterior to transparent so rotating rings layer behind & in front smoothly
        harr = np.array(hero, dtype=np.float32)
        hmax = harr.max(axis=2)
        halpha = np.clip((hmax - 8.0) / 36.0, 0.0, 1.0)
        # Keep center emblem solidly opaque
        yy, xx = np.ogrid[:576, :1024]
        ell = ((xx - 512) / 340.0) ** 2 + ((yy - 270) / 215.0) ** 2
        halpha = np.where(ell < 0.72, np.maximum(halpha, np.clip((hmax - 3.0) / 14.0, 0.0, 1.0)), halpha)
        hero_rgba = Image.fromarray(np.dstack([harr, np.clip(halpha * 255, 0, 255)]).astype(np.uint8), "RGBA")
    else:
        # Compose dramatic 3D hero directly from 32533.png + metallic gold VYOM OS text
        hero_rgba = Image.new("RGBA", (1024, 576), (0, 0, 0, 0))
        if full_rgba is not None:
            emb = full_rgba.resize((360, 360), Image.Resampling.LANCZOS)
            hero_rgba.alpha_composite(emb, (512 - 180, 62))
        d = ImageDraw.Draw(hero_rgba)
        font_path = next((fp for fp in (
            "/usr/share/fonts/rsms-inter-fonts/Inter-SemiBold.otf",
            "/usr/share/fonts/dejavu-sans-fonts/DejaVuSans-Bold.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        ) if os.path.isfile(fp)), None)
        fnt = ImageFont.truetype(font_path, 42) if font_path else ImageFont.load_default()
        txt = "V  Y  O  M     O  S"
        bbox = d.textbbox((0, 0), txt, font=fnt)
        tw = bbox[2] - bbox[0]
        d.text((512 - tw // 2, 466), txt, font=fnt, fill=(245, 196, 108, 255))

    hero_rgba.save(os.path.join(PLYMOUTH_DIR, "hero.png"), "PNG", optimize=True)
    # Also save logo.png fallback
    if full_rgba is not None:
        full_rgba.resize((340, 340), Image.Resampling.LANCZOS).save(os.path.join(PLYMOUTH_DIR, "logo.png"), "PNG", optimize=True)
    else:
        hero_rgba.save(os.path.join(PLYMOUTH_DIR, "logo.png"), "PNG", optimize=True)

    # 2. Rotating Inner Golden Mandala Ring (460x460, transparent)
    R1 = 460
    ring1 = Image.new("RGBA", (R1, R1), (0, 0, 0, 0))
    d1 = ImageDraw.Draw(ring1)
    c1 = R1 // 2
    d1.ellipse((c1 - 208, c1 - 208, c1 + 208, c1 + 208), outline=(245, 158, 11, 130), width=2)
    d1.ellipse((c1 - 186, c1 - 186, c1 + 186, c1 + 186), outline=(251, 191, 36, 190), width=3)
    for deg in range(0, 360, 5):
        rad = math.radians(deg)
        r_in = 191 if deg % 15 == 0 else 197
        r_out = 205
        x0, y0 = c1 + r_in * math.cos(rad), c1 + r_in * math.sin(rad)
        x1, y1 = c1 + r_out * math.cos(rad), c1 + r_out * math.sin(rad)
        col = (253, 224, 130, 210) if deg % 15 == 0 else (245, 158, 11, 110)
        d1.line([(x0, y0), (x1, y1)], fill=col, width=2 if deg % 15 == 0 else 1)
    for start in (15, 135, 255):
        d1.arc((c1 - 216, c1 - 216, c1 + 216, c1 + 216), start, start + 52, fill=(254, 240, 138, 225), width=5)
    ring1.save(os.path.join(PLYMOUTH_DIR, "ring_inner.png"), "PNG", optimize=True)

    # 3. Counter-Rotating Outer Orbital Energy Ring (560x560, transparent)
    R2 = 560
    ring2 = Image.new("RGBA", (R2, R2), (0, 0, 0, 0))
    d2 = ImageDraw.Draw(ring2)
    c2 = R2 // 2
    d2.ellipse((c2 - 262, c2 - 262, c2 + 262, c2 + 262), outline=(245, 158, 11, 85), width=2)
    d2.ellipse((c2 - 246, c2 - 246, c2 + 246, c2 + 246), outline=(251, 191, 36, 120), width=2)
    for start in (0, 90, 180, 270):
        d2.arc((c2 - 270, c2 - 270, c2 + 270, c2 + 270), start + 8, start + 48, fill=(245, 158, 11, 185), width=4)
    for deg in range(0, 360, 10):
        rad = math.radians(deg)
        x0, y0 = c2 + 250 * math.cos(rad), c2 + 250 * math.sin(rad)
        x1, y1 = c2 + 258 * math.cos(rad), c2 + 258 * math.sin(rad)
        d2.line([(x0, y0), (x1, y1)], fill=(251, 191, 36, 125), width=2)
    ring2.save(os.path.join(PLYMOUTH_DIR, "ring_outer.png"), "PNG", optimize=True)

    # 4. Soft Volumetric Golden Flare (520x520)
    F = 520
    yy, xx = np.mgrid[0:F, 0:F]
    dist = np.sqrt((xx - F / 2) ** 2 + (yy - F / 2) ** 2) / (F / 2)
    fall = np.clip(1.0 - dist, 0.0, 1.0) ** 2.6
    flare = np.zeros((F, F, 4), dtype=np.uint8)
    flare[:, :, 0] = 255
    flare[:, :, 1] = 185
    flare[:, :, 2] = 64
    flare[:, :, 3] = np.clip(fall * 135.0, 0, 255).astype(np.uint8)
    Image.fromarray(flare, "RGBA").save(os.path.join(PLYMOUTH_DIR, "flare.png"), "PNG", optimize=True)

    # 5. Glowing Golden Ember Particle (18x18)
    E = 18
    yy, xx = np.mgrid[0:E, 0:E]
    ed = np.sqrt((xx - E / 2) ** 2 + (yy - E / 2) ** 2) / (E / 2)
    ef = np.clip(1.0 - ed, 0.0, 1.0) ** 1.8
    emb = np.zeros((E, E, 4), dtype=np.uint8)
    emb[:, :, 0] = 255
    emb[:, :, 1] = 212
    emb[:, :, 2] = 110
    emb[:, :, 3] = np.clip(ef * 240.0, 0, 255).astype(np.uint8)
    Image.fromarray(emb, "RGBA").save(os.path.join(PLYMOUTH_DIR, "ember.png"), "PNG", optimize=True)

    # 6. Golden Progress Bar Track & Fill
    bar_bg = Image.new("RGBA", (320, 6), (0, 0, 0, 0))
    ImageDraw.Draw(bar_bg).rounded_rectangle((0, 0, 319, 5), radius=3, fill=(45, 52, 68, 190))
    bar_bg.save(os.path.join(PLYMOUTH_DIR, "bar_bg.png"), "PNG", optimize=True)

    bar_fg = Image.new("RGBA", (96, 6), (0, 0, 0, 0))
    ImageDraw.Draw(bar_fg).rounded_rectangle((0, 0, 95, 5), radius=3, fill=(251, 191, 36, 255))
    bar_fg.save(os.path.join(PLYMOUTH_DIR, "bar_fg.png"), "PNG", optimize=True)


def generate_custom_icons():
    # 1. 9-Dot Amber Grid -> Vyom Prism App Drawer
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

    # 6. Trash Orbit (Desktop icon)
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
print(f"[Vyom VFX] Built Plymouth 3D VFX animation layers (hero={hero_src or 'procedural'}).")

generate_custom_icons()
print("[Vyom Icons] Generated all 6 Obsidian Glass dock & desktop icons.")

EOF_ASSETS_PY
python3 /usr/lib/vyom/process_assets.py || true

# ------------------------------------------------------------------
# 4. Install Vyom Core Python Library, Instant Daemon & Frameless Apps
# ------------------------------------------------------------------
cat <<'EOF_COMMON_PY' > /usr/lib/vyom/vyom_common.py
#!/usr/bin/env python3
"""Shared Obsidian Glass & Amber styling, inline SVG icons, telemetry, and IPC helpers (v2.2.0)."""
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

from PySide6.QtCore import Qt, QByteArray, QPoint
from PySide6.QtGui import QIcon, QPixmap, QPainter
from PySide6.QtWidgets import QFrame, QHBoxLayout, QLabel, QPushButton, QWidget

try:
    from PySide6.QtSvg import QSvgRenderer
except Exception:
    QSvgRenderer = None

try:
    import psutil
except Exception:
    psutil = None

VYOM_VERSION = "2.2.0"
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
    "marg_mode": "kailash",
    "icon_theme": "Papirus-Dark",
    "icon_style": "celestial",
    "accent": "#F59E0B",
    "glass_opacity": 82,
    "corner_radius": 14,
    "font_size": 10,
}

# Crisp inline SVG vector icons (zero blurry emojis!)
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
    "star": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linejoin="round"><polygon points="12 2 15 9 22 9.5 16.5 14 18.2 21 12 17.3 5.8 21 7.5 14 2 9.5 9 9 12 2"/></svg>',
    "tag": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L2 12V2h10l8.6 8.6a2 2 0 0 1 0 2.8z"/><circle cx="7" cy="7" r="1.5" fill="{c}"/></svg>',
    "gear": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.6 1.6 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.6 1.6 0 0 0-1.8-.3 1.6 1.6 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.6 1.6 0 0 0-1-1.5 1.6 1.6 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.6 1.6 0 0 0 .3-1.8 1.6 1.6 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.6 1.6 0 0 0 1.5-1 1.6 1.6 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.6 1.6 0 0 0 1.8.3h.1a1.6 1.6 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.6 1.6 0 0 0 1 1.5 1.6 1.6 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.6 1.6 0 0 0-.3 1.8v.1a1.6 1.6 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.6 1.6 0 0 0-1.5 1z"/></svg>',
    "terminal": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="3" y="4" width="18" height="16" rx="3"/><polyline points="7 10 10 12.5 7 15"/><line x1="12" y1="15" x2="17" y2="15"/></svg>',
    "shield": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M12 2l8 4v6c0 5-3.4 9.4-8 10-4.6-.6-8-5-8-10V6l8-4z"/><polyline points="9 12 11.2 14.2 15.5 9.8"/></svg>',
    "clock": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><polyline points="12 7 12 12 15 14"/></svg>',
    "trash": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><polyline points="3 6 5 6 21 6"/><path d="M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2"/><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/></svg>',
    "open": '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>',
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
    border-radius: 11px;
    padding: 7px 13px;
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
QPushButton[pill="true"] {
    border-radius: 15px;
    padding: 6px 15px;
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
    padding: 6px 11px;
    color: #F8FAFC;
}
QComboBox QAbstractItemView {
    background: #121824;
    border: 1px solid #F59E0B;
    selection-background-color: #F59E0B;
    selection-color: #0B0E14;
}
"""


class ObsidianTitleBar(QFrame):
    """Frameless draggable titlebar with crisp Windows 11 (— ▢ ✕) buttons built directly into the glass shell."""

    def __init__(self, parent_win: QWidget, title: str, subtitle: str = "", extra_widget: QWidget = None):
        super().__init__(parent_win)
        self.parent_win = parent_win
        self._drag_pos = None
        self.setFixedHeight(56)
        self.setStyleSheet("QFrame { background: transparent; border: none; border-bottom: 1px solid #232D40; }")

        lay = QHBoxLayout(self)
        lay.setContentsMargins(16, 6, 10, 6)
        lay.setSpacing(10)

        logo = QLabel()
        logo.setStyleSheet("border: none; background: transparent;")
        if os.path.isfile(LOGO_PATH):
            logo.setPixmap(QPixmap(LOGO_PATH).scaled(34, 34, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        lay.addWidget(logo)

        t_lbl = QLabel(title)
        t_lbl.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 16px; letter-spacing: 0.8px; border: none;")
        lay.addWidget(t_lbl)

        if subtitle:
            s_lbl = QLabel(f"•  {subtitle}")
            s_lbl.setStyleSheet("color: #94A3B8; font-size: 11.5px; border: none;")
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
    cpu, ram, temp = 10, 30, 42
    disk_used_gb, disk_total_gb, disk_pct = 0.0, 1.0, 0
    cpu_model, ram_total_gb = "Vyom Workstation CPU", 8.0

    if psutil:
        try:
            cpu = int(round(psutil.cpu_percent(interval=None)))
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
                seen.add(df.name)
                apps.append({
                    "id": df.name,
                    "name": name,
                    "comment": comment[:38],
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
            for bm in reversed(tree.getroot().findall("bookmark")):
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

cat <<'EOF_DAEMON_PY' > /usr/lib/vyom/vyom_shell_daemon.py
#!/usr/bin/env python3
"""Vyom Shell Daemon (v2.2.0) — Pre-loaded resident daemon for instant (<30ms) toggle of:
  1. Vyom Nexus Portal (Start Menu on Vyom Emblem — compact floating, matches 32542_2.png)
  2. Vyom Prism Compact App Drawer (9-Dot Grid — compact floating, NOT fullscreen!)
  3. Vyom Desktop Right-Click Context Menu (Obsidian Glass Vyom-only actions)"""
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
    def __init__(self, title: str, value: int = 18, size: int = 64, parent=None):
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


class SegmentedAuraRing(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.setFixedSize(98, 98)

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        cx, cy = self.width() / 2, self.height() / 2
        for r, alpha, w in ((42, 70, 2), (34, 180, 3.5), (24, 110, 1.5)):
            p.setPen(QPen(QColor(245, 158, 11, alpha), w))
            p.drawEllipse(QPointF(cx, cy), r, r)
        pen = QPen(QColor("#FCD34D"), 4)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        p.drawArc(QRectF(cx - 34, cy - 34, 68, 68), 30 * 16, 120 * 16)
        grad = QLinearGradient(cx - 14, cy - 14, cx + 14, cy + 14)
        grad.setColorAt(0, QColor(245, 158, 11, 90))
        grad.setColorAt(1, QColor(14, 19, 27, 20))
        p.setBrush(grad)
        p.setPen(Qt.NoPen)
        p.drawEllipse(QPointF(cx, cy), 18, 18)


class OrbitalCanvas(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.setMinimumSize(390, 225)

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        w, h = self.width(), self.height()
        cx, cy = w / 2, h / 2
        for rx, ry, alpha, width in (
            (w * 0.44, h * 0.37, 85, 2.0),
            (w * 0.39, h * 0.30, 150, 2.2),
            (w * 0.30, h * 0.22, 65, 1.4),
        ):
            p.save()
            p.translate(cx, cy)
            p.rotate(-9)
            p.setPen(QPen(QColor(245, 158, 11, alpha), width))
            p.drawEllipse(QPointF(0, 0), rx, ry)
            p.restore()


class VyomNexusPortalPopup(QWidget):
    """Exact compact floating Obsidian Glass Start Menu (matches 32542_2.png)."""
    MODES = ["WORKSPACE", "CREATION", "SYSTEM CORE", "TRANSIT", "MEDITATE"]

    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Nexus Portal")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(980, 600)

        self.all_apps = discover_desktop_apps()
        self.active_mode = "WORKSPACE"
        self.mode_buttons = {}
        self._build_ui()

        self.tel_timer = QTimer(self)
        self.tel_timer.timeout.connect(self._refresh_if_visible)
        self.tel_timer.start(3000)

    def toggle_open(self):
        if self.isVisible():
            self.hide()
            return
        self._refresh_telemetry()
        screen = QApplication.primaryScreen().availableGeometry()
        x = screen.x() + (screen.width() - self.width()) // 2
        y = screen.y() + screen.height() - self.height() - 78
        self.move(max(screen.x() + 12, x), max(screen.y() + 12, y))
        self.show()
        self.raise_()
        self.activateWindow()
        self.search.setFocus()
        self.search.clear()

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
        shell.setObjectName("portalShell")
        shell.setStyleSheet("#portalShell { background: #0E131D; border: 1.5px solid #D97706; border-radius: 20px; }")
        root.addWidget(shell)

        main = QVBoxLayout(shell)
        main.setContentsMargins(20, 16, 20, 14)
        main.setSpacing(12)

        # Header
        hdr = QHBoxLayout()
        logo = QLabel()
        if os.path.isfile(LOGO_PATH):
            logo.setPixmap(QPixmap(LOGO_PATH).scaled(40, 40, Qt.KeepAspectRatio, Qt.SmoothTransformation))
        hdr.addWidget(logo)
        tc = QVBoxLayout()
        tc.setSpacing(0)
        t1 = QLabel("VYOM NEXUS PORTAL")
        t1.setStyleSheet("font-size: 17px; font-weight: 800; color: #FBBF24; letter-spacing: 0.9px;")
        t2 = QLabel(f"OS v{VYOM_VERSION}  •  Intent & Gateway")
        t2.setStyleSheet("font-size: 11px; color: #94A3B8;")
        tc.addWidget(t1)
        tc.addWidget(t2)
        hdr.addLayout(tc)
        hdr.addStretch()

        self.search = QLineEdit()
        self.search.setPlaceholderText("What do you want to create or find?")
        self.search.setFixedWidth(340)
        self.search.textChanged.connect(self._populate_orbit)
        self.search.returnPressed.connect(self._launch_first)
        hdr.addWidget(self.search)
        main.addLayout(hdr)

        sep = QFrame()
        sep.setFixedHeight(1)
        sep.setStyleSheet("background: qlineargradient(x1:0,y1:0,x2:1,y2:0,stop:0 rgba(245,158,11,0.05),stop:0.5 rgba(245,158,11,0.75),stop:1 rgba(245,158,11,0.05));")
        main.addWidget(sep)

        # Mode pills
        mrow = QHBoxLayout()
        mrow.addStretch()
        for m in self.MODES:
            b = QPushButton(m)
            b.setProperty("pill", True)
            b.setProperty("active", m == self.active_mode)
            b.clicked.connect(lambda _=False, mode=m: self._select_mode(mode))
            self.mode_buttons[m] = b
            mrow.addWidget(b)
        mrow.addStretch()
        main.addLayout(mrow)

        # Body 3 Columns
        body = QHBoxLayout()
        body.setSpacing(16)

        # Left: Intelligent Spheres
        left = QVBoxLayout()
        left.setSpacing(6)
        lh = QLabel("Intelligent Spheres")
        lh.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 12.5px;")
        left.addWidget(lh)

        groups = [
            ("CORE SYSTEM", [
                ("System Core", "vyom-system-core", "/usr/share/vyom/assets/vyom-system-core.png"),
                ("Terminal", "konsole", "/usr/share/vyom/assets/vyom-terminal.png"),
                ("Monitor", "plasma-systemmonitor", "utilities-system-monitor"),
                ("Vyom Update", "vyom-updater", "/usr/share/vyom/assets/vyom-updater.png"),
            ]),
            ("EXPLORATION & TOOLS", [
                ("Data Nexus", "vyom-data-nexus", "/usr/share/vyom/assets/vyom-data-nexus.png"),
                ("Firefox", "flatpak run org.mozilla.firefox", "firefox"),
                ("Discover", "plasma-discover", "plasmadiscover"),
                ("All Apps", "vyom-app-canopy", "/usr/share/vyom/assets/vyom-app-canopy.png"),
            ]),
        ]
        for gt, entries in groups:
            gl = QLabel(gt)
            gl.setStyleSheet("color: #64748B; font-size: 9.5px; font-weight: 700; margin-top: 6px;")
            left.addWidget(gl)
            ggrid = QGridLayout()
            ggrid.setSpacing(6)
            for idx, (lbl, cmd, ic) in enumerate(entries):
                b = QPushButton(f" {lbl}")
                icon = QIcon(ic) if os.path.isfile(ic) else QIcon.fromTheme(ic)
                b.setIcon(icon)
                b.setIconSize(QSize(16, 16))
                b.setStyleSheet("QPushButton { text-align: left; padding: 7px 8px; background: #131A26; border: 1px solid #222C3E; border-radius: 10px; font-size: 11px; } QPushButton:hover { background: #2A2012; border: 1px solid #F59E0B; }")
                b.clicked.connect(lambda _=False, c=cmd: self._run(c))
                ggrid.addWidget(b, idx // 2, idx % 2)
            left.addLayout(ggrid)
        left.addStretch()
        lw = QWidget()
        lw.setLayout(left)
        lw.setFixedWidth(252)
        body.addWidget(lw)

        # Center: Spatial Orbit & Active Stream
        center = QVBoxLayout()
        center.setSpacing(8)
        ch = QLabel("Spatial Orbit & Quick Launch")
        ch.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 12.5px;")
        center.addWidget(ch)

        self.orbit = OrbitalCanvas()
        self.orbit_grid = QGridLayout(self.orbit)
        self.orbit_grid.setContentsMargins(14, 14, 14, 14)
        self.orbit_grid.setSpacing(12)
        center.addWidget(self.orbit, 1)

        ah = QLabel("ACTIVE STREAM")
        ah.setStyleSheet("color: #94A3B8; font-size: 10px; font-weight: 700; letter-spacing: 0.7px;")
        center.addWidget(ah)

        srow = QHBoxLayout()
        srow.setSpacing(8)
        for p in get_recent_files(3):
            cb = QPushButton(f"{p.name[:18]}\n{p.parent.name}")
            cb.setStyleSheet("QPushButton { text-align: left; padding: 8px 10px; background: #141B29; border: 1px solid #263145; border-radius: 11px; font-size: 10.5px; } QPushButton:hover { border: 1px solid #F59E0B; }")
            cb.clicked.connect(lambda _=False, fp=str(p): self._run(f"xdg-open '{fp}'"))
            srow.addWidget(cb)
        center.addLayout(srow)
        body.addLayout(center, 1)

        # Right: System Aura & Stats
        rcard = QFrame()
        rcard.setFixedWidth(198)
        rcard.setStyleSheet("QFrame { background: #131A26; border: 1px solid rgba(245, 158, 11, 0.35); border-radius: 15px; }")
        rl = QVBoxLayout(rcard)
        rl.setContentsMargins(12, 12, 12, 12)
        rl.setSpacing(6)

        rh = QLabel("System Aura & Stats")
        rh.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 12px; border: none;")
        rl.addWidget(rh, alignment=Qt.AlignCenter)

        self.marg_lbl = QLabel("MARG MODE:\nTAPAS")
        self.marg_lbl.setAlignment(Qt.AlignCenter)
        self.marg_lbl.setStyleSheet("color: #FCD34D; font-weight: 800; font-size: 11.5px; border: none;")
        rl.addWidget(self.marg_lbl)

        rl.addWidget(SegmentedAuraRing(), alignment=Qt.AlignCenter)

        gr = QHBoxLayout()
        self.cpu_g = RingGauge("CPU Aura", 15)
        self.ram_g = RingGauge("RAM Aura", 30)
        gr.addWidget(self.cpu_g)
        gr.addWidget(self.ram_g)
        rl.addLayout(gr)

        mr = QHBoxLayout()
        mr.setSpacing(4)
        for mk, ml in (("kailash", "Kailash"), ("tapas", "Tapas"), ("dhyan", "Dhyan")):
            mb = QPushButton(ml)
            mb.setStyleSheet("QPushButton { padding: 4px 5px; font-size: 10px; border-radius: 8px; }")
            mb.clicked.connect(lambda _=False, m=mk: self._switch_marg(m))
            mr.addWidget(mb)
        rl.addLayout(mr)
        rl.addStretch()
        body.addWidget(rcard)

        main.addLayout(body, 1)

        # Footer
        foot = QHBoxLayout()
        ul = QLabel(f"●  {get_username()}  •  Administrator")
        ul.setStyleSheet("color: #E2E8F0; font-weight: 600; font-size: 12px;")
        foot.addWidget(ul)
        foot.addStretch()
        for icon_key, tip, cmd in (
            ("lock", "Lock Screen", "loginctl lock-session"),
            ("restart", "Restart Vyom OS", "systemctl reboot"),
            ("power", "Shut Down", "systemctl poweroff"),
        ):
            pb = QPushButton("")
            pb.setIcon(svg_icon(icon_key, "#F59E0B", 18))
            pb.setToolTip(tip)
            pb.setFixedSize(36, 32)
            pb.clicked.connect(lambda _=False, c=cmd: self._run(c))
            foot.addWidget(pb)
        main.addLayout(foot)

        self._populate_orbit("")

    def _populate_orbit(self, query: str = ""):
        while self.orbit_grid.count():
            item = self.orbit_grid.takeAt(0)
            if item.widget():
                item.widget().deleteLater()

        defaults = [
            ("Firefox", "flatpak run org.mozilla.firefox", "firefox"),
            ("Data Nexus", "vyom-data-nexus", "/usr/share/vyom/assets/vyom-data-nexus.png"),
            ("Terminal", "konsole", "/usr/share/vyom/assets/vyom-terminal.png"),
            ("System Core", "vyom-system-core", "/usr/share/vyom/assets/vyom-system-core.png"),
            ("Vyom Update", "vyom-updater", "/usr/share/vyom/assets/vyom-updater.png"),
            ("All Apps", "vyom-app-canopy", "/usr/share/vyom/assets/vyom-app-canopy.png"),
            ("Dolphin", "dolphin", "system-file-manager"),
            ("Discover", "plasma-discover", "plasmadiscover"),
        ]
        q = query.strip().lower()
        tiles = []
        if q:
            for a in self.all_apps:
                if q in a["name"].lower() or q in a["comment"].lower():
                    tiles.append((a["name"][:13], a["exec"], a["icon"]))
                if len(tiles) >= 8:
                    break
        elif self.active_mode == "WORKSPACE":
            tiles = defaults
        else:
            cmap = {"CREATION": "Creation", "SYSTEM CORE": "System", "TRANSIT": "Workspace", "MEDITATE": "Media"}
            want = cmap.get(self.active_mode, "")
            for a in self.all_apps:
                if a["category"] == want:
                    tiles.append((a["name"][:13], a["exec"], a["icon"]))
                if len(tiles) >= 8:
                    break
            for item in defaults:
                if len(tiles) >= 8:
                    break
                tiles.append(item)

        self._tiles = tiles
        for idx, (name, cmd, ic) in enumerate(tiles[:8]):
            r, c = divmod(idx, 4)
            b = QPushButton(name)
            b.setFixedSize(96, 84)
            icon = QIcon(ic) if os.path.isfile(ic) else QIcon.fromTheme(ic, QIcon.fromTheme("application-x-executable"))
            b.setIcon(icon)
            b.setIconSize(QSize(30, 30))
            border = "#F59E0B" if idx == 0 else "#2A364D"
            b.setStyleSheet(f"QPushButton {{ background: #141B29; border: 1.5px solid {border}; border-radius: 14px; padding: 6px; font-size: 10.5px; font-weight: 600; }} QPushButton:hover {{ background: #302412; border: 1.5px solid #FBBF24; }}")
            b.clicked.connect(lambda _=False, command=cmd: self._run(command))
            self.orbit_grid.addWidget(b, r, c, Qt.AlignCenter)

    def _select_mode(self, mode: str):
        self.active_mode = mode
        for m, b in self.mode_buttons.items():
            b.setProperty("active", m == mode)
            b.style().unpolish(b)
            b.style().polish(b)
        self._populate_orbit(self.search.text())

    def _launch_first(self):
        if getattr(self, "_tiles", None):
            self._run(self._tiles[0][1])

    def _switch_marg(self, mode: str):
        s = load_ui_settings()
        s["marg_mode"] = mode
        save_ui_settings(s)
        subprocess.Popen(["vyom-marg", "mode", mode], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self._refresh_telemetry()

    def _refresh_if_visible(self):
        if self.isVisible():
            self._refresh_telemetry()

    def _refresh_telemetry(self):
        t = get_telemetry()
        self.cpu_g.set_value(t["cpu"])
        self.ram_g.set_value(t["ram"])
        self.marg_lbl.setText(f"MARG MODE:\n{t['marg_mode']}")

    def _run(self, cmd: str):
        self.hide()
        launch_exec(cmd)


class VyomPrismCompactDrawer(QWidget):
    """Compact Floating Obsidian Glass App Drawer (780x520 — NOT fullscreen! Instant toggle)."""

    def __init__(self):
        super().__init__()
        self.setWindowTitle("Vyom Prism App Drawer")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(790, 530)

        self.apps = discover_desktop_apps()
        self.active_cat = "All"
        self.active_letter = ""
        self.cat_pills = {}
        self.az_btns = {}
        self._build_ui()

    def toggle_open(self):
        if self.isVisible():
            self.hide()
            return
        screen = QApplication.primaryScreen().availableGeometry()
        x = screen.x() + (screen.width() - self.width()) // 2
        y = screen.y() + screen.height() - self.height() - 78
        self.move(max(screen.x() + 12, x), max(screen.y() + 12, y))
        self.show()
        self.raise_()
        self.activateWindow()
        self.search.setFocus()
        self.search.clear()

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
        shell.setObjectName("prismShell")
        shell.setStyleSheet("#prismShell { background: #0E131D; border: 1.5px solid #D97706; border-radius: 20px; }")
        root.addWidget(shell)

        main = QVBoxLayout(shell)
        main.setContentsMargins(18, 16, 14, 14)
        main.setSpacing(10)

        hdr = QHBoxLayout()
        t = QLabel("VYOM PRISM  •  ALL APPS")
        t.setStyleSheet("color: #FBBF24; font-weight: 800; font-size: 15px; letter-spacing: 0.8px;")
        hdr.addWidget(t)
        hdr.addStretch()
        self.search = QLineEdit()
        self.search.setPlaceholderText("Search installed apps...")
        self.search.setFixedWidth(290)
        self.search.textChanged.connect(self._render)
        hdr.addWidget(self.search)
        main.addLayout(hdr)

        prow = QHBoxLayout()
        for cat in ("All", "Workspace", "Creation", "System", "Media", "Utilities"):
            b = QPushButton(cat)
            b.setProperty("pill", True)
            b.setProperty("active", cat == "All")
            b.clicked.connect(lambda _=False, c=cat: self._set_cat(c))
            self.cat_pills[cat] = b
            prow.addWidget(b)
        prow.addStretch()
        main.addLayout(prow)

        mid = QHBoxLayout()
        mid.setSpacing(8)

        self.scroll = QScrollArea()
        self.scroll.setWidgetResizable(True)
        self.host = QWidget()
        self.host.setStyleSheet("background: transparent;")
        self.grid = QGridLayout(self.host)
        self.grid.setContentsMargins(2, 4, 6, 8)
        self.grid.setSpacing(10)
        self.scroll.setWidget(self.host)
        mid.addWidget(self.scroll, 1)

        # Compact right vertical A-Z jump bar
        az_col = QVBoxLayout()
        az_col.setSpacing(0)
        az_col.setContentsMargins(0, 0, 0, 0)
        for ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZ":
            ab = QPushButton(ch)
            ab.setFixedSize(22, 15)
            ab.setStyleSheet("QPushButton { background: transparent; border: none; color: #94A3B8; font-size: 9px; font-weight: 700; padding: 0; } QPushButton:hover { color: #FBBF24; }")
            ab.clicked.connect(lambda _=False, letter=ch: self._set_letter(letter))
            self.az_btns[ch] = ab
            az_col.addWidget(ab)
        mid.addLayout(az_col)

        main.addLayout(mid, 1)
        self._render()

    def _set_cat(self, cat: str):
        self.active_cat = cat
        for c, b in self.cat_pills.items():
            b.setProperty("active", c == cat)
            b.style().unpolish(b)
            b.style().polish(b)
        self._render()

    def _set_letter(self, ch: str):
        self.active_letter = "" if self.active_letter == ch else ch
        for l, b in self.az_btns.items():
            if l == self.active_letter:
                b.setStyleSheet("QPushButton { background: #F59E0B; border: none; border-radius: 6px; color: #0B0E14; font-size: 9px; font-weight: 800; padding: 0; }")
            else:
                b.setStyleSheet("QPushButton { background: transparent; border: none; color: #94A3B8; font-size: 9px; font-weight: 700; padding: 0; } QPushButton:hover { color: #FBBF24; }")
        self._render()

    def _render(self):
        while self.grid.count():
            item = self.grid.takeAt(0)
            if item.widget():
                item.widget().deleteLater()
        q = self.search.text().strip().lower()
        shown = []
        for a in self.apps:
            if self.active_cat != "All" and a["category"] != self.active_cat:
                continue
            if self.active_letter and not a["name"].upper().startswith(self.active_letter):
                continue
            if q and q not in a["name"].lower() and q not in a["comment"].lower():
                continue
            shown.append(a)
        for idx, a in enumerate(shown):
            r, c = divmod(idx, 4)
            btn = QPushButton(f"{a['name'][:15]}\n{a['comment'][:18]}")
            btn.setFixedHeight(74)
            ic = a["icon"]
            icon = QIcon(ic) if os.path.isfile(ic) else QIcon.fromTheme(ic, QIcon.fromTheme("application-x-executable"))
            btn.setIcon(icon)
            btn.setIconSize(QSize(28, 28))
            btn.setStyleSheet("QPushButton { text-align: left; padding: 8px 10px; background: #141B29; border: 1px solid #263145; border-radius: 13px; font-size: 11px; } QPushButton:hover { background: #2D2212; border: 1.5px solid #F59E0B; }")
            btn.clicked.connect(lambda _=False, cmd=a["exec"]: self._launch(cmd))
            self.grid.addWidget(btn, r, c)

    def _launch(self, cmd: str):
        self.hide()
        launch_exec(cmd)


class VyomDesktopContextMenu(QWidget):
    """Custom Obsidian Glass Vyom-Only Desktop Context Menu (matches Preview 3)."""

    def __init__(self):
        super().__init__()
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Popup)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.setFixedWidth(282)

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
        add_item("New Folder on Desktop", "folder", self._new_folder)
        add_item("New File on Desktop", "open", self._new_file)
        add_item("Open Terminal Here", "terminal", lambda: launch_exec(f"konsole --workdir '{Path.home() / 'Desktop'}'"))
        add_item("Refresh Desktop & Dock", "restart", lambda: launch_exec("vyom-apply-ui --force"))

        sep = QFrame()
        sep.setFixedHeight(1)
        sep.setStyleSheet("background: #253045; border: none;")
        lay.addWidget(sep)

        # Quick Marg Mode strip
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

    def _new_file(self):
        desk = Path.home() / "Desktop"
        desk.mkdir(exist_ok=True)
        idx = 1
        while (desk / f"New Note {idx}.txt").exists():
            idx += 1
        (desk / f"New Note {idx}.txt").write_text("")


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

    portal = VyomNexusPortalPopup()
    prism = VyomPrismCompactDrawer()
    ctx = VyomDesktopContextMenu()
    bridge = CommandBridge()

    def handle_cmd(cmd: str):
        c = cmd.strip()
        if c == "toggle:portal":
            prism.hide()
            ctx.hide()
            portal.toggle_open()
        elif c in ("toggle:prism", "toggle:canopy"):
            portal.hide()
            ctx.hide()
            prism.toggle_open()
        elif c == "toggle:menu":
            portal.hide()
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

    t = threading.Thread(target=serve, daemon=True)
    t.start()
    app.exec()


if __name__ == "__main__":
    main()

EOF_DAEMON_PY

cat <<'EOF_CORE_PY' > /usr/lib/vyom/vyom_system_core.py
#!/usr/bin/env python3
"""Vyom System Core v2.2.0 — Frameless Obsidian Glass & Amber Settings Hub (matches 32544_2.png)."""
import os
import subprocess
import sys

from PySide6.QtCore import Qt, QPointF, QRectF, QSize, QTimer
from PySide6.QtGui import QColor, QFont, QLinearGradient, QPainter, QPen, QPixmap
from PySide6.QtWidgets import (
    QApplication,
    QComboBox,
    QFrame,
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


class TelemetryMandalaOrb(QWidget):
    """High-contrast concentric golden Mandala driven on 3s telemetry updates (zero VM lag)."""

    def __init__(self, parent=None):
        super().__init__(parent)
        self.phase = 35.0
        self.setFixedSize(134, 134)

    def set_cpu_phase(self, cpu: int):
        np = (35.0 + cpu * 2.6) % 360.0
        if abs(np - self.phase) >= 2.0:
            self.phase = np
            self.update()

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        cx, cy = self.width() / 2, self.height() / 2
        for r, alpha, w in ((60, 75, 1.5), (50, 145, 2.5), (39, 210, 3.0), (26, 170, 2.0)):
            p.setPen(QPen(QColor(245, 158, 11, alpha), w))
            p.drawEllipse(QPointF(cx, cy), r, r)
        pen = QPen(QColor("#FDE68A"), 4.0)
        pen.setCapStyle(Qt.RoundCap)
        p.setPen(pen)
        p.drawArc(QRectF(cx - 50, cy - 50, 100, 100), int(self.phase * 16), 115 * 16)
        p.drawArc(QRectF(cx - 39, cy - 39, 78, 78), int(-self.phase * 16), 85 * 16)
        grad = QLinearGradient(cx - 18, cy - 18, cx + 18, cy + 18)
        grad.setColorAt(0, QColor("#FEF08A"))
        grad.setColorAt(1, QColor(245, 158, 11, 45))
        p.setBrush(grad)
        p.setPen(Qt.NoPen)
        p.drawEllipse(QPointF(cx, cy), 14, 14)


class LiveDesktopPreview(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.accent = "#F59E0B"
        self.opacity_pct = 82
        self.radius = 14
        self.setFixedSize(230, 152)
        self.wp = None
        if os.path.isfile(WALLPAPER_PATH):
            raw = QPixmap(WALLPAPER_PATH)
            if not raw.isNull():
                self.wp = raw.scaled(226, 148, Qt.KeepAspectRatioByExpanding, Qt.SmoothTransformation)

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
        p.drawRoundedRect(QRectF(72, 24, 140, 86), r, r)
        p.setPen(QColor("#CBD5E1"))
        p.setFont(QFont("Inter", 7))
        p.drawText(QRectF(170, 28, 36, 14), Qt.AlignRight, "— ▢ ✕")

        p.setBrush(QColor(15, 21, 33, 240))
        p.setPen(QPen(QColor(self.accent), 1.2))
        p.drawRoundedRect(QRectF(42, 124, 146, 20), 9, 9)
        for ix in range(56, 176, 20):
            p.setBrush(QColor(self.accent) if ix == 56 else QColor("#64748B"))
            p.setPen(Qt.NoPen)
            p.drawEllipse(QPointF(ix, 134), 4.2, 4.2)

        p.setBrush(Qt.NoBrush)
        p.setPen(QPen(QColor("#334155"), 1.2))
        p.drawRoundedRect(rect, 12, 12)


class VyomSystemCore(QWidget):
    REALMS = [
        ("01 • SYSTEM CORE", ["System Info", "Vyom OS Update", "Kernel & Security", "Hardware Matrix"]),
        ("02 • PRANA / AESTHETICS", ["Theme Studio", "Marg Modes (Kailash/Tapas/Dhyan)", "Icon & Cursor", "Fonts & Typography"]),
        ("03 • VYŪHA / INTERFACE", ["Dock & Panels", "Spatial Workspaces", "Gestures & Shortcuts", "Notifications"]),
        ("04 • AKASH / CONNECTIVITY", ["Wi-Fi & Networks", "Bluetooth Transit", "Audio & Devices", "Printers"]),
        ("05 • KARMA / PERFORMANCE", ["Power & Thermal", "Storage Mandala", "Startup Apps", "System Monitor"]),
        ("06 • IDENTITY & KEYS", ["User Profile", "Login & Lock Screen", "Security & Firewall", "KDE Modules"]),
    ]

    ACCENTS = [
        ("#0F172A", "Obsidian"), ("#F59E0B", "Vyom Amber"), ("#3B82F6", "Blue"),
        ("#6366F1", "Indigo"), ("#A855F7", "Violet"), ("#10B981", "Emerald"),
        ("#EF4444", "Crimson"), ("#F8FAFC", "Snow"), ("#94A3B8", "Slate"), ("#475569", "Steel"),
    ]

    def __init__(self, initial_page: int = 1):
        super().__init__()
        self.setWindowTitle("Vyom System Core")
        self.setWindowFlags(Qt.FramelessWindowHint | Qt.Window)
        self.setAttribute(Qt.WA_TranslucentBackground)
        self.resize(1160, 710)

        self.settings = load_ui_settings()
        self.realm_frames = []
        self.marg_btns = {}
        self.style_btns = {}

        self._build_ui()
        self._switch_realm(initial_page)

        self.tel_timer = QTimer(self)
        self.tel_timer.timeout.connect(self._refresh_telemetry)
        self.tel_timer.start(3000)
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
        root.setSpacing(10)

        self.search = QLineEdit()
        self.search.setPlaceholderText("Search settings, toggles, hardware...")
        self.search.setFixedWidth(280)
        self.search.textChanged.connect(self._filter_realms)

        titlebar = ObsidianTitleBar(self, "VYOM SYSTEM CORE", f"OS v{VYOM_VERSION} • Cosmic Mandala Settings", extra_widget=self.search)
        root.addWidget(titlebar)

        body = QHBoxLayout()
        body.setContentsMargins(16, 4, 16, 0)
        body.setSpacing(14)

        # Left Sidebar: 6 Nested Cosmic Realm Cards (matches 32544_2.png)
        lscroll = QScrollArea()
        lscroll.setWidgetResizable(True)
        lscroll.setFixedWidth(252)
        lhost = QWidget()
        lhost.setStyleSheet("background: transparent;")
        llay = QVBoxLayout(lhost)
        llay.setContentsMargins(0, 0, 4, 0)
        llay.setSpacing(8)

        lhdr = QLabel("Cosmic Realms")
        lhdr.setStyleSheet("color: #E2E8F0; font-weight: 700; font-size: 13px;")
        llay.addWidget(lhdr)

        for idx, (rtitle, subs) in enumerate(self.REALMS):
            rf = QFrame()
            rfl = QVBoxLayout(rf)
            rfl.setContentsMargins(11, 9, 11, 9)
            rfl.setSpacing(3)

            top_btn = QPushButton(rtitle)
            top_btn.setStyleSheet("QPushButton { text-align: left; background: transparent; border: none; color: #FBBF24; font-weight: 800; font-size: 10.5px; padding: 1px 0; }")
            top_btn.clicked.connect(lambda _=False, i=idx: self._switch_realm(i))
            rfl.addWidget(top_btn)

            for sub in subs:
                sb = QPushButton(f"  •  {sub}")
                sb.setStyleSheet("QPushButton { text-align: left; background: transparent; border: none; color: #CBD5E1; font-size: 10.8px; padding: 2px 2px; } QPushButton:hover { color: #FCD34D; }")
                sb.clicked.connect(lambda _=False, i=idx: self._switch_realm(i))
                rfl.addWidget(sb)

            self.realm_frames.append(rf)
            llay.addWidget(rf)
        llay.addStretch()
        lscroll.setWidget(lhost)
        body.addWidget(lscroll)

        # Center Main Panel
        center = QVBoxLayout()
        center.setSpacing(11)

        chdr = QLabel("The System Mandala & Control Hub")
        chdr.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 14px;")
        center.addWidget(chdr)

        top_card = QFrame()
        top_card.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 15px; }")
        tl = QHBoxLayout(top_card)
        tl.setContentsMargins(16, 10, 16, 10)
        tl.setSpacing(14)

        self.orb = TelemetryMandalaOrb()
        tl.addWidget(self.orb)

        bars = QVBoxLayout()
        bars.setSpacing(5)
        self.cpu_lbl = QLabel("CPU: 12%")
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

        self.therm_lbl = QLabel("Thermal: 42°C  •  KAILASH MODE Active")
        self.therm_lbl.setStyleSheet("color: #FCD34D; font-size: 11px; font-weight: 600; border: none;")
        for w in (self.cpu_lbl, self.cpu_bar, self.ram_lbl, self.ram_bar, self.therm_lbl):
            bars.addWidget(w)
        tl.addLayout(bars, 1)

        upd_box = QFrame()
        upd_box.setStyleSheet("QFrame { background: #171F2E; border: 1px solid rgba(245, 158, 11, 0.50); border-radius: 13px; }")
        ul = QVBoxLayout(upd_box)
        ul.setContentsMargins(14, 10, 14, 10)
        u1 = QLabel(f"Vyom OS v{VYOM_VERSION}  •  Up to Date")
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

        self.stack = QStackedWidget()
        self.stack.addWidget(self._page_system())
        self.stack.addWidget(self._page_aesthetics())
        self.stack.addWidget(self._page_interface())
        self.stack.addWidget(self._page_connectivity())
        self.stack.addWidget(self._page_performance())
        self.stack.addWidget(self._page_identity())
        center.addWidget(self.stack, 1)

        # Hardware Matrix & Storage Strip
        hw_row = QHBoxLayout()
        hw_row.setSpacing(10)
        self.hw_cpu = QLabel("Processor\nDetecting...")
        self.hw_ram = QLabel("Memory & Graph\nDetecting...")
        self.hw_disk = QLabel("Storage Mandala\nDetecting...")
        for lbl in (self.hw_cpu, self.hw_ram, self.hw_disk):
            lbl.setStyleSheet("background: #121824; border: 1px solid #263145; border-radius: 12px; padding: 9px 12px; font-size: 11px; color: #CBD5E1;")
            hw_row.addWidget(lbl)
        center.addLayout(hw_row)
        body.addLayout(center, 1)

        # Right Column: Live Customization Preview
        right = QVBoxLayout()
        right.setSpacing(10)
        rh = QLabel("Live Customization Preview")
        rh.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 13px;")
        right.addWidget(rh)

        self.preview = LiveDesktopPreview()
        self.preview.update_preview(self.settings["accent"], self.settings["glass_opacity"], self.settings["corner_radius"])
        right.addWidget(self.preview)

        pnote = QLabel("Drag sliders or pick a Marg preset to preview live, then apply across Vyom OS.")
        pnote.setWordWrap(True)
        pnote.setStyleSheet("color: #94A3B8; font-size: 11px;")
        right.addWidget(pnote)

        abtn = QPushButton("Apply Visual Changes")
        abtn.setProperty("accent", True)
        abtn.clicked.connect(self._apply_visuals)
        right.addWidget(abtn)

        kbtn = QPushButton("Advanced KDE Settings")
        kbtn.clicked.connect(lambda: launch_exec("systemsettings"))
        right.addWidget(kbtn)
        right.addStretch()

        uf = QLabel(f"User: {get_username()} • Administrator\nSecurity: Enforced")
        uf.setStyleSheet("color: #64748B; font-size: 10.5px;")
        right.addWidget(uf)

        rw = QWidget()
        rw.setLayout(right)
        rw.setFixedWidth(238)
        body.addWidget(rw)

        root.addLayout(body, 1)

    def _card(self, title: str):
        f = QFrame()
        f.setStyleSheet("QFrame { background: #121824; border: 1px solid #263145; border-radius: 15px; }")
        l = QVBoxLayout(f)
        l.setContentsMargins(15, 12, 15, 12)
        l.setSpacing(9)
        tl = QLabel(title)
        tl.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 12.5px; border: none;")
        l.addWidget(tl)
        return f, l

    def _page_system(self):
        f, l = self._card("01 • System Core — OS Info & Updates")
        info = QLabel(f"Vyom OS v{VYOM_VERSION} (Obsidian Glass & Amber)\nBase: Fedora Kinoite Atomic (bootc)\n3D VFX Boot/Shutdown/Restart Splash: Enabled")
        info.setStyleSheet("color: #CBD5E1; border: none;")
        l.addWidget(info)
        for lbl, cmd in (
            ("Run One-Click Vyom OS Update", "vyom-updater"),
            ("Re-Apply Vyom Dock, Desktop Icons & Theme", "vyom-apply-ui --force"),
            ("About This System (KDE)", "kcmshell6 kcm_about-distro"),
        ):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            l.addWidget(b)
        l.addStretch()
        return f

    def _page_aesthetics(self):
        f, l = self._card("Prana • Theme & Aesthetics Studio")
        split = QHBoxLayout()
        split.setSpacing(14)

        # Left: Marg Mode Presets with crisp SVG icons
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
            b.setIcon(svg_icon(key, "#FBBF24", 24))
            b.setIconSize(QSize(24, 24))
            b.clicked.connect(lambda _=False, k=key: self._set_marg(k))
            self.marg_btns[key] = b
            ml.addWidget(b)
        ml.addStretch()
        split.addLayout(ml, 1)

        # Right: Visual Customization
        vl = QVBoxLayout()
        vl.setSpacing(8)
        vh = QLabel("VISUAL CUSTOMIZATION")
        vh.setStyleSheet("color: #94A3B8; font-size: 10px; font-weight: 700; border: none;")
        vl.addWidget(vh)

        # Icon Style Toggle Cards (Celestial Glass / Amber Vector)
        st_row = QHBoxLayout()
        st_row.setSpacing(8)
        for skey, slbl, theme_name in (("celestial", "Celestial Glass", "Papirus-Dark"), ("amber", "Amber Vector", "breeze-dark")):
            sb = QPushButton(slbl)
            sb.setFixedHeight(44)
            sb.clicked.connect(lambda _=False, sk=skey, tn=theme_name: self._set_icon_style(sk, tn))
            self.style_btns[skey] = sb
            st_row.addWidget(sb)
        vl.addLayout(st_row)

        # Accent Color Swatches (2 rows of 5)
        al = QLabel("Accent Color:")
        al.setStyleSheet("border: none; color: #CBD5E1; font-size: 11px;")
        vl.addWidget(al)
        sw1, sw2 = QHBoxLayout(), QHBoxLayout()
        sw1.setSpacing(6)
        sw2.setSpacing(6)
        for idx, (hx, name) in enumerate(self.ACCENTS):
            sb = QPushButton("")
            sb.setToolTip(name)
            sb.setFixedSize(24, 24)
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

        tr = QHBoxLayout()
        tl = QLabel("Typography:")
        tl.setStyleSheet("border: none; color: #CBD5E1; font-size: 11px;")
        self.font_cb = QComboBox()
        self.font_cb.addItems(["Inter UI • 9pt", "Inter UI • 10pt", "Inter UI • 11pt", "Inter UI • 12pt"])
        self.font_cb.setCurrentIndex(1)
        tr.addWidget(tl)
        tr.addWidget(self.font_cb, 1)
        vl.addLayout(tr)

        vl.addStretch()
        split.addLayout(vl, 1)
        l.addLayout(split)
        self._highlight_marg()
        self._highlight_style()
        return f

    def _page_interface(self):
        f, l = self._card("03 • Vyūha — Dock, Workspaces & Gestures")
        for lbl, cmd in (
            ("Restore Vyom Split Floating Dock & Desktop Icons", "vyom-apply-ui --force"),
            ("Display & Monitor Resolution", "kcmshell6 kcm_kscreen"),
            ("Window Behavior & Snapping", "kcmshell6 kcm_kwinoptions"),
            ("Keyboard Shortcuts & Gestures", "kcmshell6 kcm_keys"),
            ("Notifications & Do Not Disturb", "kcmshell6 kcm_notifications"),
        ):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            l.addWidget(b)
        l.addStretch()
        return f

    def _page_connectivity(self):
        f, l = self._card("04 • Akash — Wi-Fi, Bluetooth & Devices")
        for lbl, cmd in (
            ("Wi-Fi, Ethernet & VPN Networks", "kcmshell6 kcm_networkmanagement"),
            ("Bluetooth Devices", "kcmshell6 kcm_bluetooth"),
            ("Audio & Soundscapes", "kcmshell6 kcm_pulseaudio"),
            ("Printers & Scanners", "kcmshell6 kcm_printer_manager"),
        ):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            l.addWidget(b)
        l.addStretch()
        return f

    def _page_performance(self):
        f, l = self._card("05 • Karma — Power, Storage & Monitor")
        for lbl, cmd in (
            ("Open System Monitor", "plasma-systemmonitor"),
            ("Power & Thermal Profiles", "kcmshell6 kcm_powerdevilprofilesconfig"),
            ("Startup Applications", "kcmshell6 kcm_autostart"),
            ("Disk Usage Analyzer (Filelight)", "filelight"),
        ):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            l.addWidget(b)
        l.addStretch()
        return f

    def _page_identity(self):
        f, l = self._card("06 • Identity & Keys — Security & Account")
        for lbl, cmd in (
            ("User Account & Avatar", "kcmshell6 kcm_users"),
            ("Login Screen (SDDM Obsidian Theme)", "kcmshell6 kcm_sddm"),
            ("Screen Lock & Timeout", "kcmshell6 kcm_screenlocker"),
            ("Firewall & Permissions", "kcmshell6 kcm_firewall"),
        ):
            b = QPushButton(lbl)
            b.clicked.connect(lambda _=False, c=cmd: launch_exec(c))
            l.addWidget(b)
        l.addStretch()
        return f

    def _switch_realm(self, idx: int):
        self.stack.setCurrentIndex(idx)
        for i, rf in enumerate(self.realm_frames):
            if i == idx:
                rf.setStyleSheet("QFrame { background: #1F1B14; border: 1.5px solid #F59E0B; border-radius: 13px; }")
            else:
                rf.setStyleSheet("QFrame { background: #121824; border: 1px solid #242E42; border-radius: 13px; }")

    def _filter_realms(self, text: str):
        q = text.strip().lower()
        for i, (rt, subs) in enumerate(self.REALMS):
            hit = not q or q in rt.lower() or any(q in s.lower() for s in subs)
            self.realm_frames[i].setVisible(hit)

    def _highlight_marg(self):
        cur = self.settings.get("marg_mode", "tapas")
        for k, b in self.marg_btns.items():
            if k == cur:
                b.setStyleSheet("QPushButton { text-align: left; padding: 10px 12px; background: #2D2212; border: 1.5px solid #F59E0B; border-radius: 12px; color: #FCD34D; font-weight: 700; font-size: 11px; }")
            else:
                b.setStyleSheet("QPushButton { text-align: left; padding: 10px 12px; background: #101622; border: 1px solid #263145; border-radius: 12px; color: #CBD5E1; font-size: 11px; } QPushButton:hover { border: 1px solid #F59E0B; }")

    def _highlight_style(self):
        cur = self.settings.get("icon_style", "celestial")
        for k, b in self.style_btns.items():
            if k == cur:
                b.setStyleSheet("QPushButton { background: #2D2212; border: 1.5px solid #F59E0B; border-radius: 11px; color: #FCD34D; font-weight: 700; }")
            else:
                b.setStyleSheet("QPushButton { background: #101622; border: 1px solid #263145; border-radius: 11px; color: #CBD5E1; }")

    def _set_marg(self, mode: str):
        self.settings["marg_mode"] = mode
        save_ui_settings(self.settings)
        self._highlight_marg()
        subprocess.Popen(["vyom-marg", "mode", mode], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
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
    page = 1
    if "--page" in sys.argv:
        idx = sys.argv.index("--page")
        if idx + 1 < len(sys.argv) and sys.argv[idx + 1] == "aesthetics":
            page = 1
    win = VyomSystemCore(initial_page=page)
    win.show()
    app.exec()


if __name__ == "__main__":
    main()

EOF_CORE_PY

cat <<'EOF_DATA_PY' > /usr/lib/vyom/vyom_data_nexus.py
#!/usr/bin/env python3
"""Vyom Data Nexus v2.2.0 — Frameless Spatial Visual File Explorer (matches 32543_2.png)."""
import hashlib
import json
import os
import pwd
import sys
import time
from pathlib import Path

from PySide6.QtCore import Qt, QPointF, QRectF, QSize
from PySide6.QtGui import QColor, QPainter, QPen, QPixmap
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


class MiniNodeGraph(QWidget):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.setFixedHeight(96)

    def paintEvent(self, event):
        p = QPainter(self)
        p.setRenderHint(QPainter.Antialiasing)
        w, h = self.width(), self.height()
        p.setBrush(QColor("#0D121B"))
        p.setPen(QPen(QColor("#263145"), 1))
        p.drawRoundedRect(QRectF(1, 1, w - 2, h - 2), 12, 12)
        center = QPointF(w * 0.5, h * 0.5)
        nodes = [QPointF(w * 0.22, h * 0.30), QPointF(w * 0.78, h * 0.26), QPointF(w * 0.28, h * 0.78), QPointF(w * 0.75, h * 0.75)]
        p.setPen(QPen(QColor(245, 158, 11, 175), 1.6))
        for n in nodes:
            p.drawLine(center, n)
        for n in nodes:
            p.setBrush(QColor("#1E293B"))
            p.setPen(QPen(QColor("#CBD5E1"), 1.2))
            p.drawRoundedRect(QRectF(n.x() - 9, n.y() - 9, 18, 18), 5, 5)
        p.setBrush(QColor("#F59E0B"))
        p.setPen(QPen(QColor("#FDE68A"), 2))
        p.drawRoundedRect(QRectF(center.x() - 11, center.y() - 11, 22, 22), 6, 6)


class FileNodeCard(QFrame):
    def __init__(self, path: Path, on_select, on_open, selected: bool = False):
        super().__init__()
        self.path, self.on_select, self.on_open = path, on_select, on_open
        self.setFixedHeight(154)
        border = "#F59E0B" if selected else "#263145"
        bg = "#241D12" if selected else "#131A26"
        self.setStyleSheet(f"QFrame {{ background: {bg}; border: 1.5px solid {border}; border-radius: 14px; }}")

        lay = QVBoxLayout(self)
        lay.setContentsMargins(10, 8, 10, 8)
        lay.setSpacing(5)

        ext = path.suffix.lower()
        badge_txt = "DIR" if path.is_dir() else (ext[1:].upper() if ext else "FILE")
        badge_col = "#F59E0B" if path.is_dir() else ("#EF4444" if ext == ".pdf" else ("#3B82F6" if ext in CODE_EXTS else "#94A3B8"))

        top_r = QHBoxLayout()
        top_r.addStretch()
        bdg = QLabel(badge_txt[:8])
        bdg.setStyleSheet(f"background: {badge_col}; color: #0B0E14; font-weight: 800; font-size: 9px; padding: 1px 6px; border-radius: 6px; border: none;")
        top_r.addWidget(bdg)
        lay.addLayout(top_r)

        prev = QLabel()
        prev.setFixedHeight(70)
        prev.setAlignment(Qt.AlignCenter)
        prev.setStyleSheet("background: #0B0F17; border: 1px solid #1E283A; border-radius: 9px; color: #94A3B8; font-family: monospace; font-size: 9.5px;")

        if path.is_dir():
            prev.setPixmap(svg_icon("folder", "#FBBF24", 36).pixmap(36, 36))
        elif ext in IMAGE_EXTS:
            px = QPixmap(str(path))
            if not px.isNull():
                prev.setPixmap(px.scaled(205, 68, Qt.KeepAspectRatioByExpanding, Qt.SmoothTransformation))
            else:
                prev.setText("IMAGE")
        elif ext in CODE_EXTS:
            try:
                snip = path.read_text(encoding="utf-8", errors="ignore")[:105].strip()
                prev.setAlignment(Qt.AlignLeft | Qt.AlignTop)
                prev.setText(snip or badge_txt)
            except Exception:
                prev.setText(badge_txt)
        else:
            prev.setText(badge_txt)
            prev.setStyleSheet(prev.styleSheet() + " color: #CBD5E1; font-size: 13px; font-weight: 700;")
        lay.addWidget(prev)

        nl = QLabel(path.name[:24])
        nl.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 11.5px; border: none;")
        lay.addWidget(nl)

        try:
            st = path.stat()
            meta = f"{'Folder' if path.is_dir() else fmt_size(st.st_size)}  •  {time.strftime('%b %d', time.localtime(st.st_mtime))}"
        except Exception:
            meta = "Item"
        ml = QLabel(meta)
        ml.setStyleSheet("color: #94A3B8; font-size: 10px; border: none;")
        lay.addWidget(ml)

    def mousePressEvent(self, event):
        self.on_select(self.path)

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
        self.view_mode = "folder"
        self.active_filter = "All"
        self.selected_path = None
        self.store = load_tag_store()
        self.filter_pills = {}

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
        root.setSpacing(10)

        bar_tools = QWidget()
        btl = QHBoxLayout(bar_tools)
        btl.setContentsMargins(0, 0, 8, 0)
        btl.setSpacing(6)
        up_b = QPushButton("↑ Up")
        up_b.clicked.connect(self._go_up)
        btl.addWidget(up_b)
        dol_b = QPushButton("Open in Dolphin")
        dol_b.clicked.connect(lambda: launch_exec(f"dolphin '{self.current_dir}'"))
        btl.addWidget(dol_b)

        root.addWidget(ObsidianTitleBar(self, "VYOM DATA NEXUS", f"Anveshan Vector v{VYOM_VERSION}", extra_widget=bar_tools))

        body = QHBoxLayout()
        body.setContentsMargins(16, 4, 16, 0)
        body.setSpacing(14)

        # Left Anchors & Spheres in 4 grouped boxes (matches 32543_2.png)
        lscroll = QScrollArea()
        lscroll.setWidgetResizable(True)
        lscroll.setFixedWidth(218)
        lhost = QWidget()
        lhost.setStyleSheet("background: transparent;")
        llay = QVBoxLayout(lhost)
        llay.setContentsMargins(0, 0, 4, 0)
        llay.setSpacing(8)

        lhdr = QLabel("Spatial Anchors & Spheres")
        lhdr.setStyleSheet("color: #E2E8F0; font-weight: 700; font-size: 12.5px;")
        llay.addWidget(lhdr)

        sections = [
            ("SPHERES", [
                ("Home Workspace", "folder", Path.home()),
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
                ("#Kailash (Amber)", "tag", "tag:#Kailash"),
                ("#System", "tag", "tag:#System"),
                ("#Media", "tag", "tag:#Media"),
                ("#Pending", "tag", "tag:#Pending"),
            ]),
        ]
        for stitle, entries in sections:
            box = QFrame()
            box.setStyleSheet("QFrame { background: #121824; border: 1px solid #242E42; border-radius: 13px; }")
            bl = QVBoxLayout(box)
            bl.setContentsMargins(9, 8, 9, 8)
            bl.setSpacing(4)
            sl = QLabel(stitle)
            sl.setStyleSheet("color: #64748B; font-size: 9.5px; font-weight: 800; border: none;")
            bl.addWidget(sl)
            for lbl, ik, target in entries:
                b = QPushButton(f"  {lbl}")
                b.setIcon(svg_icon(ik, "#F59E0B" if ik in ("folder", "tag") else "#CBD5E1", 15))
                b.setStyleSheet("QPushButton { text-align: left; padding: 6px 8px; background: transparent; border: 1px solid transparent; border-radius: 9px; font-size: 11px; } QPushButton:hover { background: #241D12; border: 1px solid #F59E0B; }")
                b.clicked.connect(lambda _=False, t=target: self._navigate(t))
                bl.addWidget(b)
            llay.addWidget(box)
        llay.addStretch()
        lscroll.setWidget(lhost)
        body.addWidget(lscroll)

        # Center Spatial Canvas
        center = QVBoxLayout()
        center.setSpacing(9)

        nav = QHBoxLayout()
        self.crumb = QLabel(str(self.current_dir))
        self.crumb.setStyleSheet("background: #121824; border: 1px solid #263145; border-radius: 12px; padding: 7px 12px; color: #E2E8F0; font-size: 11.5px;")
        nav.addWidget(self.crumb, 1)

        self.search = QLineEdit()
        self.search.setPlaceholderText("Search metadata, tags, or file name...")
        self.search.setFixedWidth(250)
        self.search.textChanged.connect(self._load_directory)
        nav.addWidget(self.search)
        center.addLayout(nav)

        frow = QHBoxLayout()
        ch = QLabel("Spatial File Nodes & Canvas")
        ch.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 13px;")
        frow.addWidget(ch)
        frow.addStretch()
        for fc in ("All", "Documents", "Media", "Code", "Archives"):
            b = QPushButton(fc)
            b.setProperty("pill", True)
            b.setProperty("active", fc == "All")
            b.clicked.connect(lambda _=False, c=fc: self._set_filter(c))
            self.filter_pills[fc] = b
            frow.addWidget(b)
        center.addLayout(frow)

        self.scroll = QScrollArea()
        self.scroll.setWidgetResizable(True)
        self.grid_host = QWidget()
        self.grid_host.setStyleSheet("background: transparent;")
        self.grid = QGridLayout(self.grid_host)
        self.grid.setSpacing(11)
        self.scroll.setWidget(self.grid_host)
        center.addWidget(self.scroll, 1)

        clh = QLabel("Section: Semantic Clusters (Related Project Nodes)")
        clh.setStyleSheet("color: #94A3B8; font-size: 11px; font-weight: 700;")
        center.addWidget(clh)
        self.cluster_row = QHBoxLayout()
        self.cluster_row.setSpacing(8)
        center.addLayout(self.cluster_row)
        body.addLayout(center, 1)

        # Right Contextual Nexus Inspector
        insp = QFrame()
        insp.setFixedWidth(254)
        insp.setStyleSheet("QFrame { background: #121824; border: 1px solid rgba(245, 158, 11, 0.35); border-radius: 15px; }")
        il = QVBoxLayout(insp)
        il.setContentsMargins(14, 12, 14, 12)
        il.setSpacing(8)

        ih = QLabel("Contextual Nexus Inspector")
        ih.setStyleSheet("color: #FBBF24; font-weight: 700; font-size: 12.5px; border: none;")
        il.addWidget(ih)

        self.insp_thumb = QLabel("Select an item")
        self.insp_thumb.setFixedHeight(104)
        self.insp_thumb.setAlignment(Qt.AlignCenter)
        self.insp_thumb.setStyleSheet("background: #0B0F17; border: 1.5px solid rgba(245,158,11,0.45); border-radius: 13px; color: #94A3B8;")
        il.addWidget(self.insp_thumb)

        self.insp_name = QLabel("No selection")
        self.insp_name.setWordWrap(True)
        self.insp_name.setStyleSheet("color: #F8FAFC; font-weight: 700; font-size: 12.5px; border: none;")
        il.addWidget(self.insp_name)

        self.insp_meta = QLabel("Type: —\nSize: —\nOwner: —\nSHA-256: —\nTags: —")
        self.insp_meta.setWordWrap(True)
        self.insp_meta.setStyleSheet("color: #CBD5E1; font-size: 10.8px; border: none;")
        il.addWidget(self.insp_meta)

        il.addWidget(MiniNodeGraph())

        for lbl, ik, cb in (
            ("Open Selected Item", "open", self._open_selected),
            ("Toggle Starred Node", "star", self._toggle_star),
            ("Tag as #Kailash", "tag", lambda: self._toggle_tag("#Kailash")),
            ("Copy Full Path", "folder", self._copy_path),
        ):
            b = QPushButton(f"  {lbl}")
            b.setIcon(svg_icon(ik, "#F59E0B", 15))
            b.setStyleSheet("QPushButton { text-align: left; padding: 8px 11px; background: #171F2E; border: 1px solid rgba(245,158,11,0.45); border-radius: 10px; color: #F8FAFC; font-size: 11px; } QPushButton:hover { background: #2D2212; border: 1px solid #FBBF24; }")
            b.clicked.connect(cb)
            il.addWidget(b)
        il.addStretch()
        body.addWidget(insp)

        root.addLayout(body, 1)

        # Bottom Storage Strip
        srow = QHBoxLayout()
        srow.setContentsMargins(18, 0, 18, 0)
        t = get_telemetry()
        slbl = QLabel(f"Storage: {t['disk_used_gb']} GB / {t['disk_total_gb']} GB used ({t['disk_pct']}%)")
        slbl.setStyleSheet("color: #94A3B8; font-size: 11px;")
        srow.addWidget(slbl)
        sbar = QProgressBar()
        sbar.setFixedSize(170, 7)
        sbar.setTextVisible(False)
        sbar.setValue(t["disk_pct"])
        sbar.setStyleSheet("QProgressBar { background: #1E293B; border-radius: 3px; } QProgressBar::chunk { background: #F59E0B; border-radius: 3px; }")
        srow.addWidget(sbar)
        srow.addStretch()
        self.count_lbl = QLabel("Ready")
        self.count_lbl.setStyleSheet("color: #CBD5E1; font-size: 11px;")
        srow.addWidget(self.count_lbl)
        root.addLayout(srow)

    def _navigate(self, target):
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

    def _set_filter(self, fc: str):
        self.active_filter = fc
        for k, b in self.filter_pills.items():
            b.setProperty("active", k == fc)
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
            self.crumb.setText("Nexus  ›  Recent Stream")
            paths = get_recent_files(18)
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
                paths = sorted([p for p in self.current_dir.iterdir() if not p.name.startswith(".")], key=lambda x: (not x.is_dir(), x.name.lower()))
            except Exception:
                paths = []

        visible = [p for p in paths if self._matches(p) and (not q or q in p.name.lower())]
        self.count_lbl.setText(f"{len(visible)} items shown")

        for idx, p in enumerate(visible[:45]):
            r, c = divmod(idx, 3)
            self.grid.addWidget(FileNodeCard(p, self._select_item, self._open_item, selected=(p == self.selected_path)), r, c)

        for cp in visible[:4]:
            cb = QPushButton(f"●  {cp.name[:18]}")
            cb.setStyleSheet("QPushButton { background: #141B29; border: 1px solid rgba(245,158,11,0.50); border-radius: 10px; padding: 6px 11px; font-size: 10.5px; }")
            cb.clicked.connect(lambda _=False, x=cp: self._select_item(x))
            self.cluster_row.addWidget(cb)
        self.cluster_row.addStretch()

        if visible and (self.selected_path is None or self.selected_path not in visible):
            self._select_item(visible[0], refresh=False)

    def _select_item(self, path: Path, refresh: bool = True):
        self.selected_path = path
        self.insp_name.setText(path.name)
        ext = path.suffix.lower()
        if path.is_file() and ext in IMAGE_EXTS:
            px = QPixmap(str(path))
            if not px.isNull():
                self.insp_thumb.setPixmap(px.scaled(218, 98, Qt.KeepAspectRatio, Qt.SmoothTransformation))
            else:
                self.insp_thumb.setText("Image")
        else:
            self.insp_thumb.setPixmap(svg_icon("folder" if path.is_dir() else "open", "#FBBF24", 44).pixmap(44, 44))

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
                    for ch in iter(lambda: f.read(65536), b""):
                        h.update(ch)
                sha = h.hexdigest()[:14] + "..."
            except Exception:
                pass
        tags = ", ".join(self.store.get("tags", {}).get(str(path), [])) or "None"
        self.insp_meta.setText(f"Type: {'Folder' if path.is_dir() else (ext or 'File')}\nSize: {sz}\nOwner: {owner}\nSHA-256: {sha}\nTags: {tags}")
        if refresh:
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
        st = self.store.setdefault("starred", [])
        st.remove(sp) if sp in st else st.append(sp)
        save_tag_store(self.store)
        self._select_item(self.selected_path, refresh=False)

    def _toggle_tag(self, tag: str):
        if not self.selected_path:
            return
        sp = str(self.selected_path)
        cur = self.store.setdefault("tags", {}).setdefault(sp, [])
        cur.remove(tag) if tag in cur else cur.append(tag)
        save_tag_store(self.store)
        self._select_item(self.selected_path, refresh=False)

    def _copy_path(self):
        if self.selected_path:
            QApplication.clipboard().setText(str(self.selected_path))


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

# Instant socket-toggle CLI wrappers (<30ms open & disappear!)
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

chmod +x /usr/bin/vyom-shell-daemon /usr/bin/vyom-nexus-portal /usr/bin/vyom-app-canopy /usr/bin/vyom-context-menu /usr/bin/vyom-system-core /usr/bin/vyom-data-nexus

# Autostart the pre-loaded daemon silently on login so Start Menu & App Drawer open instantly
cat <<'EOF_AUTO_DAEMON' > /etc/xdg/autostart/vyom-shell-daemon.desktop
[Desktop Entry]
Type=Application
Name=Vyom Shell Daemon
Exec=/usr/bin/vyom-shell-daemon
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
EOF_AUTO_DAEMON

# ------------------------------------------------------------------
# 5. Desktop Entries & Vyom-Only Desktop Right-Click Service Menu
# ------------------------------------------------------------------
cat <<'EOF_DESK1' > /usr/share/applications/vyom-nexus-portal.desktop
[Desktop Entry]
Type=Application
Name=Vyom Nexus Portal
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
GenericName=Compact All-Apps Drawer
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
GenericName=OS System Updater
Exec=/usr/bin/vyom-updater
Icon=/usr/share/vyom/assets/vyom-updater.png
Categories=System;
EOF_DESK6

# KIO Top-Level Desktop Right-Click Menu -> Opens YOUR Vyom Settings, NOT KDE's!
cat <<'EOF_KIOMENU' > /usr/share/kio/servicemenus/vyom-desktop-actions.desktop
[Desktop Entry]
Type=Service
MimeType=inode/directory;
Actions=VyomCore;VyomAesthetics;VyomQuickMenu;VyomTerm;VyomKDE;
X-KDE-Priority=TopLevel

[Desktop Action VyomCore]
Name=Open Vyom System Core
Icon=/usr/share/vyom/assets/vyom-system-core.png
Exec=/usr/bin/vyom-system-core

[Desktop Action VyomAesthetics]
Name=Wallpaper & Aesthetics Studio
Icon=/usr/share/vyom/assets/vyom-logo-start.png
Exec=/usr/bin/vyom-system-core --page aesthetics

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
# 6. Upgrade vyom-apply-ui to v2.2.0
#    - 6 Clean Desktop Shortcuts (No Empty Desktop!)
#    - Rich Himalayan Lock Screen (kscreenlockerrc)
#    - Complete Center Dock + Complete Right Status Pill (Direct Widgets!)
#    - Strips KDE's Configure/Edit from Desktop Right-Click
#    - Klassy Windows 11 Buttons + Auto VM Speed Tuning
# ------------------------------------------------------------------
cat <<'EOF_APPLY_UI' > /usr/bin/vyom-apply-ui
#!/usr/bin/env bash
set -euo pipefail

TARGET_REV="2.2.0"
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

# 1. Color Scheme, Wallpaper, Inter Fonts, Papirus-Dark Icons & Rich Lock Screen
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

# Configure Plasma Lock Screen with Himalayan Twilight wallpaper (no more empty black lock screen!)
kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin "org.kde.image"
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file:///usr/share/wallpapers/VyomHimalaya/contents/images/1920x1080.png"
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key FillMode 2

# 2. Populate 6 Clean Desktop Icons so the Desktop Never Looks Empty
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

# 3. Zero-Lag Performance Tuning (Auto-detects VirtualBox / VM)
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

# 4. Windows 11-Style (Redmond — ▢ ✕) Window Buttons via Klassy
if command -v klassy-settings >/dev/null 2>&1 ||    [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration3/org.kde.klassy.so ]] ||    [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration3/klassy.so ]] ||    [[ -f /usr/lib64/qt6/plugins/org.kde.kdecoration2/org.kde.klassy.so ]]; then
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library "org.kde.klassy"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "Klassy"
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"
    mkdir -p "$HOME/.config/klassy"
    cp -f /etc/xdg/klassy/klassyrc "$HOME/.config/klassy/klassyrc" 2>/dev/null || true
fi

# Hide KDE's stock desktop right-click items so Vyom OS actions take priority
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "add panel" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "add widgets" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "configure" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "configure shortcuts" false
kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group ActionPlugins --group 0 --group "RightButton;NoModifier" --key "manage containments" false

# 5. Build Folder Desktop + Complete Center Dock + Complete Right Status Pill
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

// --- Pill 1: Centered Floating Dock (Every Icon Crisp & Guaranteed) ---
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

// --- Pill 2: Complete Bottom-Right Floating Status Pill (Direct Widgets — Never Empty!) ---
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

# Start the pre-loaded daemon right away
pkill -f vyom_shell_daemon.py >/dev/null 2>&1 || true
nohup /usr/bin/vyom-shell-daemon >/dev/null 2>&1 &

mkdir -p "$(dirname "$STATE_FILE")"
echo "$TARGET_REV" > "$STATE_FILE"

sleep 1
systemctl --user restart plasma-plasmashell.service >/dev/null 2>&1 || true
EOF_APPLY_UI

chmod +x /usr/bin/vyom-apply-ui

# Register 3D VFX Plymouth theme BEFORE BlueBuild runs the initramfs module!
if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme vyom || true
fi

gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
gtk-update-icon-cache -f /usr/share/icons/Papirus-Dark >/dev/null 2>&1 || true
update-desktop-database /usr/share/applications >/dev/null 2>&1 || true

echo "================================================================="
echo "  Vyom OS v2.2.0 installation completed cleanly!"
echo "================================================================="
