# Vyom OS (v1.3 — Obsidian & Gold Native Edition)

[![Build Vyom OS (v2.0)](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml/badge.svg)](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml)

**Vyom OS v1.3** is a native **KDE Plasma 6** atomic desktop operating system built with an **Obsidian, Violet & Warm Gold** frosted-glass identity, macOS/iOS-inspired GPU transitions, a centered Start Menu & floating dock, a native Control Center drawer, a subtle top-center Head-Up Display, and zero-maintenance background updates.

## Highlights in v1.3
- **Centered Start Menu & Floating Dock:** Centered full-screen frosted glass Application Dashboard (`vyom-start`) that zooms smoothly in and out from the middle of the dock, paired with **Dodge Windows** behavior.
- **Fluid GPU Transitions & Depth:** Native KWin **Magic Lamp** (windows minimize smoothly back into their dock icon), **Scale** (iOS/Android spring open/close), **Maximize** morphing, **Frosted Blur + Noise**, **Background Contrast**, and **Sliding Popups**.
- **Custom Obsidian & Gold Assets:** Native `Vyom-Obsidian` vector glass icons, compiled binary `Vyom-Obsidian-Cursors` (Default, Precision, Link, animated Orbital), `VyomObsidianGold` system color scheme, 4K Ultra HD **Vyom Obsidian Horizon** wallpaper, and frosted-glass **Konsole** terminal profile.
- **Native Control Center & Top HUD:** Pure Plasma 6 QML Control Center (`org.vyom.controlcenter`) with obsidian-gold toggle tiles, violet-to-gold Volume/Brightness sliders, media controls, and system shortcuts, plus a dodge-windows top-center HUD pill (`org.vyom.hud`).
- **Automatic Updates & Self-Migration:** `uupd.timer` (with stage-only `bootc` fallback) and one-time login migration (`vyom-migrate`) that upgrades your desktop automatically on reboot.

## Commands Inside Vyom OS
- `vyom-doctor` — Full system, VFX, theme, update, and runtime diagnostics.
- `vyom-update` / `vyom-update status` / `vyom-update rollback` — Manage OS updates and instant rollback.
- `vyom-reset-desktop` — Reapply the pristine v1.3 centered dock, HUD, theme, and VFX anytime.
- `vyom-setup all` — Initialize unified Windows (Bottles) & Android (Waydroid) app support.
