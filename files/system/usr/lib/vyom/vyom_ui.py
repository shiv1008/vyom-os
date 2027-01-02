"""
Vyom OS 4.4 -- Shared Native Qt6 Theme Engine, Atomic Profile Manager & Sound Bridge.
Single authoritative profile schema (~/.config/vyom/profile.json) shared by
Vyom Customizer, vyom-panel-ctrl, vyom-apply-layout, and vyom-wallpaper-color.
"""
import json
import os
import re
import shutil
import sys
import tempfile
import urllib.request
import urllib.error

VERSION_FILE = "/usr/share/vyom/VERSION"
DEFAULT_WALLPAPER = "/usr/share/wallpapers/VyomObsidian/contents/images/3840x2160.png"
PROFILE_DIR = os.path.expanduser("~/.config/vyom")
PROFILE_PATH = os.path.join(PROFILE_DIR, "profile.json")
PROFILE_BACKUP_PATH = os.path.join(PROFILE_DIR, "profile.json.bak")

_HEX_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")
_SAFE_NAME_RE = re.compile(r"^[A-Za-z0-9 _.-]{1,64}$")


def get_vyom_version():
    try:
        with open(VERSION_FILE, "r", encoding="utf-8") as f:
            v = f.read().strip()
        if v:
            return v
    except OSError:
        pass
    return "4.4"


PALETTES = {
    "Obsidian & Gold": {
        "bg": "#0D0F18", "surface": "#151828", "card": "#1B1F33",
        "accent": "#E8BC6C", "accent2": "#9C7CFF", "text": "#EEF2FF", "muted": "#9EA6C2",
    },
    "Cyber Violet": {
        "bg": "#0C0A18", "surface": "#16122B", "card": "#1F193B",
        "accent": "#B388FF", "accent2": "#5CE1E6", "text": "#F2EEFF", "muted": "#A69BC4",
    },
    "Emerald Matrix": {
        "bg": "#091311", "surface": "#10211D", "card": "#162E28",
        "accent": "#4AE3B5", "accent2": "#E8BC6C", "text": "#E9FFF8", "muted": "#8AB3A7",
    },
    "Crimson Eclipse": {
        "bg": "#120B10", "surface": "#1E121B", "card": "#2A1925",
        "accent": "#F26D85", "accent2": "#F4B860", "text": "#FFF0F3", "muted": "#B89AA4",
    },
    "Arctic Slate": {
        "bg": "#0E141B", "surface": "#16202B", "card": "#1E2C3B",
        "accent": "#66C2FF", "accent2": "#A3B8FF", "text": "#EDF5FF", "muted": "#94AABF",
    },
    "Pure Pitch Black": {
        "bg": "#000000", "surface": "#0B0C10", "card": "#14161E",
        "accent": "#E8BC6C", "accent2": "#9C7CFF", "text": "#FFFFFF", "muted": "#8E96B0",
    },
}

DEFAULT_PROFILE = {
    "version": "4.4",
    "layout_preset": "Vyom Obsidian Bar",
    "taskbar_position": "bottom",
    "taskbar_hiding": "none",
    "bottom_bar_height": 44,
    "bottom_bar_floating": False,
    "show_peek": True,
    "palette": "Obsidian & Gold",
    "bg": "#0D0F18",
    "surface": "#151828",
    "card": "#1B1F33",
    "accent": "#E8BC6C",
    "accent2": "#9C7CFF",
    "text": "#EEF2FF",
    "muted": "#9EA6C2",
    "panel_opacity": 96,
    "border_glow": True,
    "window_buttons": "vyom",
    "icon_theme": "Vyom-Obsidian",
    "cursor_theme": "Vyom-Obsidian-Cursors",
    "cursor_size": 24,
    "font_family": "Inter",
    "font_size": 10,
    "wallpaper": DEFAULT_WALLPAPER,
    "anim_speed": 1.0,
    "magic_lamp": True,
    "blur_enabled": True,
    "low_spec_mode": False,
    "adaptive_wallpaper_icons": False,
    "last_adaptive_wallpaper": "",
    "sounds_enabled": True,
    "click_sounds": True,
    "sound_volume": 75,
}


def validate_wallpaper_path(candidate, require_exists=True):
    """Validate that raw candidate is an explicit absolute or ~/ path before resolving symlinks."""
    if not isinstance(candidate, str):
        return None
    raw = candidate.strip()
    if not raw or any(ord(ch) < 32 for ch in raw):
        return None
    if not (raw.startswith("/") or raw.startswith("~/")):
        return None
    expanded = os.path.expanduser(raw)
    if not os.path.isabs(expanded):
        return None
    real = os.path.realpath(expanded)
    if any(ord(ch) < 32 for ch in real):
        return None
    if require_exists and not os.path.isfile(real):
        return None
    return real


def validate_profile(raw, strict_import=False):
    """Validate and normalize a profile dict against strict types & ranges.
    If strict_import=True, raises ValueError on invalid types (e.g. string booleans or bad hex).
    """
    if not isinstance(raw, dict):
        if strict_import:
            raise ValueError("Profile/theme file must be a JSON object.")
        return dict(DEFAULT_PROFILE)

    prof = dict(DEFAULT_PROFILE)
    prof["version"] = get_vyom_version()

    def check_choice(key, choices):
        if key not in raw:
            return
        v = raw[key]
        if isinstance(v, str) and v in choices:
            prof[key] = v
        elif strict_import:
            raise ValueError(f"Invalid value for '{key}': {v!r}")

    def check_bool(key):
        if key not in raw:
            return
        v = raw[key]
        if isinstance(v, bool):
            prof[key] = v
        elif strict_import:
            raise ValueError(f"'{key}' must be a JSON boolean (true/false), got {type(v).__name__}")

    def check_int(key, lo, hi):
        if key not in raw:
            return
        v = raw[key]
        if isinstance(v, int) and not isinstance(v, bool):
            if lo <= v <= hi:
                prof[key] = v
            elif strict_import:
                raise ValueError(f"'{key}' must be between {lo} and {hi}, got {v}")
            else:
                prof[key] = max(lo, min(hi, v))
        elif strict_import:
            raise ValueError(f"'{key}' must be an integer, got {type(v).__name__}")

    def check_float(key, lo, hi):
        if key not in raw:
            return
        v = raw[key]
        if isinstance(v, (int, float)) and not isinstance(v, bool):
            fv = float(v)
            if lo <= fv <= hi:
                prof[key] = fv
            elif strict_import:
                raise ValueError(f"'{key}' must be between {lo} and {hi}, got {fv}")
            else:
                prof[key] = max(lo, min(hi, fv))
        elif strict_import:
            raise ValueError(f"'{key}' must be a number, got {type(v).__name__}")

    check_choice("layout_preset", ("Vyom Obsidian Bar", "Floating Obsidian Dock", "Compact Top Bar", "Auto-Hide Focus"))
    check_choice("taskbar_position", ("bottom", "top", "left", "right"))
    check_choice("taskbar_hiding", ("none", "autohide", "dodgewindows"))
    check_choice("window_buttons", ("vyom", "macos-left", "breeze"))

    check_int("bottom_bar_height", 36, 68)
    check_int("panel_opacity", 50, 100)
    check_int("font_size", 8, 18)
    check_int("sound_volume", 10, 100)
    check_float("anim_speed", 0.0, 2.0)

    if "cursor_size" in raw:
        v = raw["cursor_size"]
        if isinstance(v, int) and not isinstance(v, bool) and v in (24, 32, 48):
            prof["cursor_size"] = v
        elif strict_import:
            raise ValueError(f"Invalid cursor_size: {v!r}")

    for bkey in (
        "bottom_bar_floating", "show_peek", "border_glow", "magic_lamp",
        "blur_enabled", "low_spec_mode", "adaptive_wallpaper_icons",
        "sounds_enabled", "click_sounds",
    ):
        check_bool(bkey)

    for ckey in ("bg", "surface", "card", "accent", "accent2", "text", "muted"):
        if ckey in raw:
            v = raw[ckey]
            if isinstance(v, str) and _HEX_RE.match(v):
                prof[ckey] = v.upper()
            elif strict_import:
                raise ValueError(f"Invalid hex color for '{ckey}': {v!r}")

    for skey in ("palette", "icon_theme", "cursor_theme", "font_family"):
        if skey in raw:
            v = raw[skey]
            if isinstance(v, str) and _SAFE_NAME_RE.match(v.strip()):
                prof[skey] = v.strip()
            elif strict_import:
                raise ValueError(f"Invalid name for '{skey}': {v!r}")

    if "wallpaper" in raw:
        wp = validate_wallpaper_path(raw["wallpaper"], require_exists=not strict_import)
        if wp:
            prof["wallpaper"] = wp
        elif strict_import:
            raise ValueError(f"Wallpaper must be a valid absolute path without control characters: {raw['wallpaper']!r}")

    if "last_adaptive_wallpaper" in raw:
        v = raw["last_adaptive_wallpaper"]
        if v == "":
            prof["last_adaptive_wallpaper"] = ""
        else:
            wp = validate_wallpaper_path(v, require_exists=False)
            if wp:
                prof["last_adaptive_wallpaper"] = wp

    return prof


def load_profile(path=None):
    target = path or PROFILE_PATH
    backup = (path + ".bak") if path else PROFILE_BACKUP_PATH
    for idx, candidate in enumerate((target, backup)):
        if not os.path.isfile(candidate):
            continue
        try:
            with open(candidate, "r", encoding="utf-8") as f:
                data = json.load(f)
            if not isinstance(data, dict):
                raise ValueError("Profile root is not a JSON object")
            if idx == 1:
                print(f"vyom_ui: Recovered profile from backup: {backup}", file=sys.stderr)
            return validate_profile(data, strict_import=False)
        except Exception as e:
            print(f"vyom_ui: Warning — invalid profile JSON in {candidate}: {e}", file=sys.stderr)
    return validate_profile({}, strict_import=False)


def save_profile(prof, path=None):
    target = path or PROFILE_PATH
    backup = (path + ".bak") if path else PROFILE_BACKUP_PATH
    parent = os.path.dirname(target)
    os.makedirs(parent, exist_ok=True)
    clean = validate_profile(prof, strict_import=False)

    # Preserve last known-good profile before overwriting
    if os.path.isfile(target):
        try:
            with open(target, "r", encoding="utf-8") as f:
                json.load(f)
            shutil.copy2(target, backup)
        except Exception:
            pass

    fd, tmp_path = tempfile.mkstemp(prefix=".profile.", suffix=".tmp", dir=parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as f:
            json.dump(clean, f, indent=2)
            f.write("\n")
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp_path, target)
    except Exception:
        try:
            os.unlink(tmp_path)
        except OSError:
            pass
        raise
    return clean


def hex_to_rgb_str(h):
    h = h.lstrip("#")
    if len(h) != 6:
        return "13,15,24"
    return f"{int(h[0:2], 16)},{int(h[2:4], 16)},{int(h[4:6], 16)}"


def get_qss(prof=None):
    p = prof or load_profile()
    bg = p.get("bg", "#0D0F18")
    surf = p.get("surface", "#151828")
    card = p.get("card", "#1B1F33")
    acc = p.get("accent", "#E8BC6C")
    acc2 = p.get("accent2", "#9C7CFF")
    txt = p.get("text", "#EEF2FF")
    muted = p.get("muted", "#9EA6C2")
    font = p.get("font_family", "Inter")
    fsize = int(p.get("font_size", 10))
    acc_rgb = hex_to_rgb_str(acc)
    acc2_rgb = hex_to_rgb_str(acc2)

    return f"""
    QMainWindow, QDialog, QWidget {{
        background-color: {bg};
        color: {txt};
        font-family: "{font}", "Noto Sans", sans-serif;
        font-size: {fsize}pt;
    }}
    QFrame#VyomCard, QGroupBox {{
        background-color: {surf};
        border: 1px solid rgba({acc_rgb}, 0.28);
        border-radius: 12px;
        margin-top: 8px;
        padding: 10px;
    }}
    QGroupBox::title {{
        subcontrol-origin: margin;
        left: 12px;
        padding: 0 6px;
        color: {acc};
        font-weight: 700;
    }}
    QPushButton {{
        background-color: {card};
        color: {txt};
        border: 1px solid rgba({acc_rgb}, 0.32);
        border-radius: 8px;
        padding: 6px 12px;
        font-weight: 600;
    }}
    QPushButton:hover {{
        background-color: rgba({acc_rgb}, 0.18);
        border-color: {acc};
    }}
    QPushButton:pressed {{
        background-color: rgba({acc_rgb}, 0.32);
    }}
    QPushButton:checked {{
        background-color: rgba({acc2_rgb}, 0.28);
        border-color: {acc2};
        color: #FFFFFF;
    }}
    QPushButton#PrimaryBtn {{
        background-color: {acc};
        color: #0D0F18;
        border: 1px solid {acc};
        font-weight: 700;
    }}
    QPushButton#PrimaryBtn:hover {{
        background-color: #FFF0C2;
    }}
    QPushButton#DangerBtn {{
        background-color: rgba(232, 106, 125, 0.18);
        border: 1px solid rgba(232, 106, 125, 0.55);
        color: #FFADB9;
    }}
    QPushButton#DangerBtn:hover {{
        background-color: #D9415A;
        color: #FFFFFF;
    }}
    QLineEdit, QPlainTextEdit, QTextEdit, QTextBrowser, QComboBox, QSpinBox {{
        background-color: {surf};
        color: {txt};
        border: 1px solid rgba({acc_rgb}, 0.30);
        border-radius: 8px;
        padding: 5px 9px;
        selection-background-color: rgba({acc2_rgb}, 0.45);
        selection-color: #FFFFFF;
    }}
    QLineEdit:focus, QPlainTextEdit:focus, QTextEdit:focus, QComboBox:focus {{
        border: 1.5px solid {acc};
    }}
    QComboBox::drop-down {{ border: none; width: 22px; }}
    QComboBox QAbstractItemView {{
        background-color: {surf};
        color: {txt};
        border: 1px solid {acc};
        selection-background-color: rgba({acc2_rgb}, 0.38);
    }}
    QTabWidget::pane {{
        border: 1px solid rgba({acc_rgb}, 0.24);
        border-radius: 10px;
        background-color: {surf};
    }}
    QTabBar::tab {{
        background-color: {bg};
        color: {muted};
        border: 1px solid rgba({acc_rgb}, 0.20);
        border-bottom: none;
        border-top-left-radius: 8px;
        border-top-right-radius: 8px;
        padding: 7px 14px;
        margin-right: 3px;
    }}
    QTabBar::tab:selected {{
        background-color: {surf};
        color: {acc};
        border-color: {acc};
        font-weight: 700;
    }}
    QListWidget, QTreeWidget {{
        background-color: {surf};
        color: {txt};
        border: 1px solid rgba({acc_rgb}, 0.22);
        border-radius: 10px;
        padding: 4px;
        outline: none;
    }}
    QListWidget::item {{
        padding: 7px 10px;
        border-radius: 7px;
        margin: 2px 0;
    }}
    QListWidget::item:selected {{
        background-color: rgba({acc_rgb}, 0.22);
        color: {acc};
        border: 1px solid rgba({acc_rgb}, 0.55);
        font-weight: 700;
    }}
    QListWidget::item:hover {{
        background-color: rgba(255, 255, 255, 0.06);
    }}
    QSlider::groove:horizontal {{
        height: 6px;
        background: rgba(255, 255, 255, 0.14);
        border-radius: 3px;
    }}
    QSlider::sub-page:horizontal {{
        background: {acc};
        border-radius: 3px;
    }}
    QSlider::handle:horizontal {{
        background: #FFFFFF;
        border: 2px solid {acc};
        width: 14px;
        height: 14px;
        margin: -5px 0;
        border-radius: 8px;
    }}
    QToolBar {{
        background-color: {surf};
        border-bottom: 1px solid rgba({acc_rgb}, 0.24);
        spacing: 6px;
        padding: 5px 8px;
    }}
    QStatusBar {{
        background-color: {surf};
        color: {muted};
        border-top: 1px solid rgba({acc_rgb}, 0.20);
    }}
    QScrollBar:vertical {{
        background: transparent;
        width: 10px;
        margin: 2px;
    }}
    QScrollBar::handle:vertical {{
        background: rgba({acc_rgb}, 0.35);
        border-radius: 5px;
        min-height: 24px;
    }}
    QScrollBar::add-line:vertical, QScrollBar::sub-line:vertical {{ height: 0; }}
    QScrollBar:horizontal {{
        background: transparent;
        height: 10px;
        margin: 2px;
    }}
    QScrollBar::handle:horizontal {{
        background: rgba({acc_rgb}, 0.35);
        border-radius: 5px;
        min-width: 24px;
    }}
    QScrollBar::add-line:horizontal, QScrollBar::sub-line:horizontal {{ width: 0; }}
    QCheckBox::indicator {{
        width: 17px; height: 17px;
        border-radius: 5px;
        border: 1.5px solid rgba({acc_rgb}, 0.55);
        background: {bg};
    }}
    QCheckBox::indicator:checked {{
        background: {acc};
        border-color: {acc};
    }}
    QSplitter::handle {{
        background: rgba({acc_rgb}, 0.18);
    }}
    QLabel#TitleLbl {{
        color: {acc};
        font-size: {fsize + 5}pt;
        font-weight: 800;
    }}
    QLabel#MutedLbl {{
        color: {muted};
    }}
    """


def play_sound(event="click"):
    """Non-blocking sound trigger for Vyom Customizer & desktop tools."""
    import subprocess
    if os.path.exists("/usr/bin/vyom-sound-event"):
        try:
            subprocess.Popen(
                ["/usr/bin/vyom-sound-event", event],
                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            )
        except Exception:
            pass


def install_vyom_click_sounds(app):
    """Attaches crisp, non-intrusive Vyom Obsidian tactile click sounds to any PyQt6 app."""
    try:
        from PyQt6.QtCore import QEvent, QObject
        from PyQt6.QtWidgets import QAbstractButton, QTabBar

        class _ClickSoundFilter(QObject):
            def eventFilter(self, obj, event):
                if event.type() == QEvent.Type.MouseButtonPress:
                    if isinstance(obj, (QAbstractButton, QTabBar)):
                        play_sound("click")
                return False

        flt = _ClickSoundFilter(app)
        app.installEventFilter(flt)
        app._vyom_click_filter = flt
    except Exception:
        pass


def ask_local_ai(prompt, system="You are Vyom AI, a concise helpful local assistant.", timeout=45):
    try:
        req_tags = urllib.request.Request("http://127.0.0.1:11434/api/tags", method="GET")
        with urllib.request.urlopen(req_tags, timeout=3) as resp:
            tags = json.loads(resp.read().decode("utf-8"))
        models = [m.get("name") for m in tags.get("models", []) if m.get("name")]
        if not models:
            return "Local Vyom AI has no model downloaded yet.\nRun 'vyom-ai' in Konsole once to pull a compact local model."
        model = models[0]
        payload = json.dumps({
            "model": model,
            "prompt": f"{system}\n\n{prompt}",
            "stream": False,
        }).encode("utf-8")
        req = urllib.request.Request(
            "http://127.0.0.1:11434/api/generate",
            data=payload,
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            out = json.loads(resp.read().decode("utf-8"))
        return out.get("response", "").strip() or "(Empty response from local AI)"
    except urllib.error.URLError:
        return "Local Vyom AI (Ollama) is not running.\nClick 'Vyom AI' in the Control Center or run 'vyom-ai' once to start it privately on 127.0.0.1."
    except Exception as e:
        return f"Vyom AI error: {e}"
