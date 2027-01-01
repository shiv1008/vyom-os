#!/usr/bin/env python3
"""
Vyom OS 4.0 -- Build-Time Asset Materializer
Generates all glossy Obsidian & Gold SVG icons, .desktop launchers, MIME handlers,
desktop shortcuts, and Firefox 4K VA-API hardware video defaults cleanly during image build.
"""
import os
import sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else "/"


def w(rel, content, mode=0o644):
    path = os.path.join(ROOT, rel.lstrip("/"))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if not content.endswith("\n"):
        content += "\n"
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(content)
    os.chmod(path, mode)


def squircle_svg(inner_svg, title="Vyom Icon"):
    return (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">\n'
        f'  <!-- Vyom OS 4.0 Obsidian Suite - {title} -->\n'
        '  <defs>\n'
        '    <linearGradient id="obsBg" x1="0%" y1="0%" x2="100%" y2="100%">\n'
        '      <stop offset="0%" stop-color="#232840"/>\n'
        '      <stop offset="50%" stop-color="#121524"/>\n'
        '      <stop offset="100%" stop-color="#090B14"/>\n'
        '    </linearGradient>\n'
        '    <linearGradient id="glassSheen" x1="0%" y1="0%" x2="70%" y2="100%">\n'
        '      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.24"/>\n'
        '      <stop offset="48%" stop-color="#B89EFF" stop-opacity="0.06"/>\n'
        '      <stop offset="100%" stop-color="#FFFFFF" stop-opacity="0"/>\n'
        '    </linearGradient>\n'
        '    <linearGradient id="goldRim" x1="0%" y1="0%" x2="100%" y2="100%">\n'
        '      <stop offset="0%" stop-color="#F6D88F"/>\n'
        '      <stop offset="50%" stop-color="#D4AF37"/>\n'
        '      <stop offset="100%" stop-color="#8F6E1E"/>\n'
        '    </linearGradient>\n'
        '    <linearGradient id="goldGlow" x1="0%" y1="0%" x2="100%" y2="100%">\n'
        '      <stop offset="0%" stop-color="#FFF0C2"/>\n'
        '      <stop offset="50%" stop-color="#E8BC6C"/>\n'
        '      <stop offset="100%" stop-color="#B88928"/>\n'
        '    </linearGradient>\n'
        '    <linearGradient id="violetGlow" x1="0%" y1="0%" x2="100%" y2="100%">\n'
        '      <stop offset="0%" stop-color="#D2C2FF"/>\n'
        '      <stop offset="55%" stop-color="#9C7CFF"/>\n'
        '      <stop offset="100%" stop-color="#6B4CD4"/>\n'
        '    </linearGradient>\n'
        '  </defs>\n'
        '  <rect x="3" y="4" width="58" height="58" rx="16" fill="#000000" fill-opacity="0.42"/>\n'
        '  <rect x="4" y="4" width="56" height="56" rx="15" fill="url(#obsBg)" stroke="url(#goldRim)" stroke-width="2.1"/>\n'
        '  <rect x="6" y="6" width="52" height="52" rx="13" fill="none" stroke="#FFFFFF" stroke-opacity="0.09" stroke-width="1"/>\n'
        '  <path d="M 19,6 H 45 C 52,6 58,12 58,19 V 26 C 45,31 19,31 6,24 V 19 C 6,12 12,6 19,6 Z" fill="url(#glassSheen)"/>\n'
        f'  {inner_svg}\n'
        '</svg>'
    )


ICONS = {
    "vyom-search.svg": (
        "OmniSearch Icon",
        """<circle cx="29" cy="29" r="11.5" fill="#9C7CFF" fill-opacity="0.18" stroke="url(#goldGlow)" stroke-width="3.2"/>
  <circle cx="26" cy="26" r="3" fill="#FFFFFF" fill-opacity="0.35"/>
  <line x1="37.8" y1="37.8" x2="48" y2="48" stroke="url(#goldGlow)" stroke-width="4.2" stroke-linecap="round"/>"""
    ),
    "vyom-net-wifi.svg": (
        "Wi-Fi Active Icon",
        """<path d="M 14,27 C 24,18 40,18 50,27" fill="none" stroke="url(#goldGlow)" stroke-width="3.4" stroke-linecap="round"/>
  <path d="M 20,34 C 27,28 37,28 44,34" fill="none" stroke="url(#goldGlow)" stroke-width="3.4" stroke-linecap="round"/>
  <path d="M 26,41 C 29.5,38 34.5,38 38,41" fill="none" stroke="url(#violetGlow)" stroke-width="3.4" stroke-linecap="round"/>
  <circle cx="32" cy="47" r="3.4" fill="url(#goldGlow)"/>"""
    ),
    "vyom-net-wired.svg": (
        "Wired Fiber Link Icon",
        """<circle cx="32" cy="32" r="15" fill="none" stroke="url(#goldGlow)" stroke-width="2.6"/>
  <ellipse cx="32" cy="32" rx="7.2" ry="15" fill="none" stroke="url(#violetGlow)" stroke-width="2.2"/>
  <line x1="17" y1="32" x2="47" y2="32" stroke="url(#goldGlow)" stroke-width="2.2"/>
  <circle cx="32" cy="32" r="3.2" fill="#FFF0C2"/>"""
    ),
    "vyom-net-off.svg": (
        "Network Off Icon",
        """<path d="M 15,28 C 24,20 40,20 49,28" fill="none" stroke="#6E7694" stroke-width="3.2" stroke-linecap="round"/>
  <path d="M 22,36 C 28,31 36,31 42,36" fill="none" stroke="#6E7694" stroke-width="3.2" stroke-linecap="round"/>
  <line x1="17" y1="47" x2="47" y2="17" stroke="#E86A7D" stroke-width="3.2" stroke-linecap="round"/>"""
    ),
    "vyom-vol-high.svg": (
        "Volume High Icon",
        """<path d="M 15,26 H 23 L 34,17 V 47 L 23,38 H 15 C 13.5,38 12.5,37 12.5,35.5 V 28.5 C 12.5,27 13.5,26 15,26 Z" fill="url(#goldGlow)"/>
  <path d="M 40,24 C 44,28 44,36 40,40" fill="none" stroke="url(#violetGlow)" stroke-width="3.2" stroke-linecap="round"/>
  <path d="M 45.5,19 C 51.5,25.5 51.5,38.5 45.5,45" fill="none" stroke="url(#goldGlow)" stroke-width="3.2" stroke-linecap="round"/>"""
    ),
    "vyom-vol-mute.svg": (
        "Volume Muted Icon",
        """<path d="M 15,26 H 23 L 34,17 V 47 L 23,38 H 15 C 13.5,38 12.5,37 12.5,35.5 V 28.5 C 12.5,27 13.5,26 15,26 Z" fill="#8A92B0"/>
  <line x1="40" y1="25" x2="50" y2="39" stroke="#E86A7D" stroke-width="3.4" stroke-linecap="round"/>
  <line x1="50" y1="25" x2="40" y2="39" stroke="#E86A7D" stroke-width="3.4" stroke-linecap="round"/>"""
    ),
    "vyom-notify.svg": (
        "Notifications Bell Icon",
        """<path d="M 32,14 C 24.5,14 20,19.5 20,27 V 35 L 15.5,41 H 48.5 L 44,35 V 27 C 44,19.5 39.5,14 32,14 Z" fill="url(#goldGlow)"/>
  <path d="M 27,44 C 28,47.5 30,49 32,49 C 34,49 36,47.5 37,44 Z" fill="url(#violetGlow)"/>"""
    ),
    "vyom-notify-dnd.svg": (
        "Notifications DND Icon",
        """<path d="M 32,15 C 25,15 21,20 21,27 V 35 L 17,40 H 47 L 43,35 V 27 C 43,20 39,15 32,15 Z" fill="url(#violetGlow)" fill-opacity="0.72"/>
  <line x1="16" y1="47" x2="48" y2="17" stroke="#F6D88F" stroke-width="3.4" stroke-linecap="round"/>"""
    ),
    "vyom-battery.svg": (
        "Battery Icon",
        """<rect x="13" y="21" width="33" height="22" rx="5" fill="#171B2E" stroke="url(#goldGlow)" stroke-width="2.6"/>
  <rect x="47.5" y="27" width="4" height="10" rx="2" fill="url(#goldGlow)"/>
  <rect x="17" y="25" width="21" height="14" rx="2.5" fill="url(#goldGlow)"/>"""
    ),
    "vyom-battery-charging.svg": (
        "Battery Charging Icon",
        """<rect x="13" y="21" width="33" height="22" rx="5" fill="#171B2E" stroke="url(#goldGlow)" stroke-width="2.6"/>
  <rect x="47.5" y="27" width="4" height="10" rx="2" fill="url(#goldGlow)"/>
  <polygon points="31,23 24,33 30,33 28,41 36,30 30,30" fill="#FFF0C2"/>"""
    ),
    "vyom-calendar.svg": (
        "Calendar Icon",
        """<rect x="15" y="18" width="34" height="30" rx="6" fill="#181C30" stroke="url(#goldGlow)" stroke-width="2.4"/>
  <rect x="15" y="18" width="34" height="9" rx="4" fill="url(#goldGlow)"/>
  <circle cx="24" cy="35" r="2.6" fill="url(#violetGlow)"/>
  <circle cx="32" cy="35" r="2.6" fill="#FFF0C2"/>
  <circle cx="40" cy="35" r="2.6" fill="url(#violetGlow)"/>
  <circle cx="24" cy="42" r="2.6" fill="#9EA6C2"/>
  <circle cx="32" cy="42" r="2.6" fill="#9EA6C2"/>"""
    ),
    "vyom-ai.svg": (
        "Vyom AI Icon",
        """<polygon points="32,12 37,27 52,32 37,37 32,52 27,37 12,32 27,27" fill="url(#violetGlow)"/>
  <polygon points="32,20 35,29 44,32 35,35 32,44 29,35 20,32 29,29" fill="url(#goldGlow)"/>"""
    ),
    "vyom-shield.svg": (
        "Vyom Shield Icon",
        """<path d="M 32,13 L 48,19 V 32 C 48,42 41,49 32,53 C 23,49 16,42 16,32 V 19 Z" fill="#1C1F34" stroke="url(#goldGlow)" stroke-width="2.8"/>
  <path d="M 25,32 L 30,37 L 40,26" fill="none" stroke="url(#goldGlow)" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/>"""
    ),
    "vyom-peek.svg": (
        "Peek at Desktop Icon",
        """<rect x="14" y="16" width="36" height="26" rx="5" fill="#171B2E" stroke="url(#goldGlow)" stroke-width="2.5"/>
  <path d="M 17,37 L 26,27 L 33,33 L 39,25 L 47,37 Z" fill="url(#violetGlow)" fill-opacity="0.82"/>
  <circle cx="24" cy="23" r="2.4" fill="#FFF0C2"/>
  <rect x="18" y="46" width="28" height="4" rx="2" fill="url(#goldGlow)"/>"""
    ),
    "vyom-customizer.svg": (
        "Vyom Customizer Studio Icon",
        """<line x1="16" y1="22" x2="48" y2="22" stroke="url(#goldGlow)" stroke-width="3" stroke-linecap="round"/>
  <circle cx="26" cy="22" r="5" fill="url(#violetGlow)" stroke="#FFF0C2" stroke-width="2"/>
  <line x1="16" y1="33" x2="48" y2="33" stroke="url(#goldGlow)" stroke-width="3" stroke-linecap="round"/>
  <circle cx="40" cy="33" r="5" fill="url(#goldGlow)" stroke="#FFF0C2" stroke-width="2"/>
  <line x1="16" y1="44" x2="48" y2="44" stroke="url(#goldGlow)" stroke-width="3" stroke-linecap="round"/>
  <circle cx="23" cy="44" r="5" fill="url(#violetGlow)" stroke="#FFF0C2" stroke-width="2"/>"""
    ),
    "vyom-notes.svg": (
        "Vyom Notes Notepad Icon",
        """<rect x="17" y="14" width="30" height="36" rx="5" fill="#181C30" stroke="url(#goldGlow)" stroke-width="2.5"/>
  <line x1="23" y1="23" x2="41" y2="23" stroke="url(#goldGlow)" stroke-width="2.8" stroke-linecap="round"/>
  <line x1="23" y1="31" x2="41" y2="31" stroke="url(#violetGlow)" stroke-width="2.6" stroke-linecap="round"/>
  <line x1="23" y1="39" x2="35" y2="39" stroke="#CFD6EE" stroke-width="2.6" stroke-linecap="round"/>
  <polygon points="39,43 49,33 52,36 42,46 38,47" fill="url(#goldGlow)"/>"""
    ),
    "vyom-vision.svg": (
        "Vyom Vision Photo Viewer & Editor Icon",
        """<rect x="13" y="16" width="38" height="32" rx="6" fill="#171B2E" stroke="url(#goldGlow)" stroke-width="2.6"/>
  <path d="M 16,44 L 27,30 L 35,38 L 41,28 L 49,44 Z" fill="url(#violetGlow)"/>
  <circle cx="24" cy="24" r="3.6" fill="url(#goldGlow)"/>"""
    ),
    "vyom-play.svg": (
        "Vyom Play Media Player Icon",
        """<circle cx="32" cy="32" r="17" fill="#171B2E" stroke="url(#violetGlow)" stroke-width="2.6"/>
  <polygon points="27,22 45,32 27,42" fill="url(#goldGlow)"/>"""
    ),
    "vyom-browser.svg": (
        "Vyom Browser Icon",
        """<circle cx="32" cy="32" r="17" fill="#171B2E" stroke="url(#goldGlow)" stroke-width="2.6"/>
  <ellipse cx="32" cy="32" rx="8.5" ry="17" fill="none" stroke="url(#violetGlow)" stroke-width="2.2"/>
  <line x1="15" y1="32" x2="49" y2="32" stroke="url(#goldGlow)" stroke-width="2"/>
  <polygon points="32,18 36,32 32,46 28,32" fill="url(#goldGlow)" fill-opacity="0.85"/>"""
    ),
}

for fname, (title, inner) in ICONS.items():
    svg = squircle_svg(inner, title)
    w(f"/usr/share/icons/Vyom-Obsidian/scalable/apps/{fname}", svg)

APPS = {
    "/usr/share/applications/vyom-customizer.desktop": """[Desktop Entry]
Type=Application
Name=Vyom Customizer
GenericName=Master OS Customization Studio
Comment=Customize layouts, taskbars, colors, icons, window buttons, wallpapers, motion & theme packs
Exec=/usr/bin/vyom-customizer
Icon=vyom-customizer
Terminal=false
Categories=Settings;DesktopSettings;Qt;
Keywords=theme;customize;layout;taskbar;colors;vyom;
""",
    "/usr/share/applications/vyom-notes.desktop": """[Desktop Entry]
Type=Application
Name=Vyom Notes
GenericName=Notepad & Markdown Editor
Comment=Fast multi-tab notepad with syntax highlighting, live Markdown preview, PDF export & local Vyom AI
Exec=/usr/bin/vyom-notes %F
Icon=vyom-notes
Terminal=false
Categories=Utility;TextEditor;Qt;
MimeType=text/plain;text/markdown;text/x-python;application/json;application/x-yaml;text/x-shellscript;
""",
    "/usr/share/applications/vyom-vision.desktop": """[Desktop Entry]
Type=Application
Name=Vyom Vision
GenericName=Photo Viewer & Studio Editor
Comment=Instant photo gallery viewer with crop, filters, color grading, privacy pixelate redaction & export
Exec=/usr/bin/vyom-vision %F
Icon=vyom-vision
Terminal=false
Categories=Graphics;Viewer;RasterGraphics;Qt;
MimeType=image/png;image/jpeg;image/webp;image/bmp;image/gif;image/tiff;
""",
    "/usr/share/applications/vyom-play.desktop": """[Desktop Entry]
Type=Application
Name=Vyom Play
GenericName=4K & Anime Media Player
Comment=Hardware-accelerated mpv media player with SSA/ASS anime subtitles, track switching, playlists & A-B loop
Exec=/usr/bin/vyom-play %F
Icon=vyom-play
Terminal=false
Categories=AudioVideo;Video;Player;Qt;
MimeType=video/mp4;video/x-matroska;video/webm;video/avi;video/quicktime;audio/mpeg;audio/flac;audio/ogg;audio/wav;
""",
    "/usr/share/applications/vyom-browser.desktop": """[Desktop Entry]
Type=Application
Name=Vyom Browser
GenericName=Private Web Browser
Comment=Obsidian WebEngine browser with Ad/Tracker Shield, RAM-saving Tab Sleep, Split View, Vyom AI & Shield downloads
Exec=/usr/bin/vyom-browser %U
Icon=vyom-browser
Terminal=false
Categories=Network;WebBrowser;Qt;
MimeType=text/html;x-scheme-handler/http;x-scheme-handler/https;
""",
    "/usr/share/applications/vyom-android-apps.desktop": """[Desktop Entry]
Type=Application
Name=Android Apps
Comment=Open Vyom DroidCore (Android 13, Multi-Window & ARM Setup)
Exec=/usr/bin/vyom-droid-setup menu
Icon=waydroid
Terminal=false
Categories=System;Utility;
""",
    "/usr/share/applications/vyom-apk-handler.desktop": """[Desktop Entry]
Type=Application
Name=Vyom DroidCore (APK Installer)
Comment=Scan with Vyom Shield and install Android .apk apps into Waydroid
Exec=/usr/bin/vyom-apk-launch %f
Icon=waydroid
Terminal=false
Categories=System;Utility;
MimeType=application/vnd.android.package-archive;
NoDisplay=false
""",
    "/usr/share/applications/vyom-exe-handler.desktop": """[Desktop Entry]
Type=Application
Name=Vyom WinCore (Windows Runner)
Comment=Inspect with Vyom Shield and run Windows .exe/.msi apps via Bottles
Exec=/usr/bin/vyom-exe-launch %f
Icon=com.usebottles.bottles
Terminal=false
Categories=System;Utility;
MimeType=application/x-ms-dos-executable;application/x-msi;application/vnd.microsoft.portable-executable;application/x-dosexec;
NoDisplay=false
""",
    "/usr/share/kio/servicemenus/vyom-refresh.desktop": """[Desktop Entry]
Type=Service
MimeType=inode/directory;
Actions=VyomRefreshDesktop;VyomCustomizeBars;
X-KDE-Priority=TopLevel

[Desktop Action VyomRefreshDesktop]
Name=Refresh Desktop
Icon=view-refresh
Exec=/usr/bin/vyom-refresh-desktop

[Desktop Action VyomCustomizeBars]
Name=Customize Taskbar & HUD...
Icon=vyom-customizer
Exec=/usr/bin/vyom-customizer
""",
}

for path, content in APPS.items():
    w(path, content, 0o755)

DESKTOP_ICONS = {
    "Vyom-Home.desktop": """[Desktop Entry]
Type=Application
Name=Home
Comment=Open your personal files
Exec=dolphin
Icon=user-home
Terminal=false
""",
    "Vyom-Trash.desktop": """[Desktop Entry]
Type=Link
Name=Trash
URL=trash:/
Icon=user-trash
""",
    "Vyom-Customizer.desktop": """[Desktop Entry]
Type=Application
Name=Vyom Customizer
Comment=Customize entire Vyom OS look, layout, colors & icons
Exec=/usr/bin/vyom-customizer
Icon=vyom-customizer
Terminal=false
""",
    "Vyom-Software.desktop": """[Desktop Entry]
Type=Application
Name=Vyom Store
Comment=Install Linux apps & updates
Exec=plasma-discover
Icon=plasmadiscover
Terminal=false
""",
    "Vyom-Windows-Apps.desktop": """[Desktop Entry]
Type=Application
Name=Windows Apps
Comment=Run Windows .exe & .msi programs
Exec=flatpak run com.usebottles.bottles
Icon=com.usebottles.bottles
Terminal=false
""",
    "Vyom-Android-Apps.desktop": """[Desktop Entry]
Type=Application
Name=Android Apps
Comment=Open Vyom DroidCore (Android 13 & APK Installer)
Exec=/usr/bin/vyom-droid-setup menu
Icon=waydroid
Terminal=false
""",
    "Vyom-Health.desktop": """[Desktop Entry]
Type=Application
Name=Vyom Health
Comment=Check Vyom OS diagnostics & self-heal
Exec=konsole --hold -e /usr/bin/vyom-doctor
Icon=vyom-shield
Terminal=false
""",
    "Vyom-Settings.desktop": """[Desktop Entry]
Type=Application
Name=Settings
Comment=System Settings
Exec=systemsettings
Icon=preferences-system
Terminal=false
""",
}

for fname, content in DESKTOP_ICONS.items():
    w(f"/usr/share/vyom/desktop-icons/{fname}", content, 0o755)

FIREFOX_4K_PREFS = """// Vyom OS 4.0 -- Hardware 4K Video Decoding (VA-API / WebRender)
pref("media.ffmpeg.vaapi.enabled", true);
pref("media.rdd-ffmpeg.enabled", true);
pref("media.hardware-video-decoding.enabled", true);
pref("gfx.webrender.all", true);
pref("widget.dmabuf.force-enabled", true);
pref("media.av1.enabled", true);
"""
w("/usr/lib64/firefox/browser/defaults/preferences/vyom-4k-hwaccel.js", FIREFOX_4K_PREFS, 0o644)

print(f"vyom-build-assets: Materialized {len(ICONS)} SVGs, {len(APPS)} app entries, {len(DESKTOP_ICONS)} desktop shortcuts, and Firefox 4K VA-API defaults.")
