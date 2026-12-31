# Vyom OS (v1.2 — Native Foundation)

[![Build Vyom OS (v2.0)](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml/badge.svg)](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml)

**Vyom OS** is an immutable, atomic Linux desktop built on **Fedora Kinoite (KDE Plasma 6)** via BlueBuild, designed as a clean all-in-one operating system for **Linux**, **Windows (Bottles)**, and **Android (Waydroid)** applications.

## What Is Included in v1.2
- **Native KDE Plasma 6 Desktop:** Breeze Dark theme, right-side window controls, Papirus-Dark icons, Inter UI font, and the minimalist **Vyom Horizon** dark wallpaper (zero gimmicky floating overlays).
- **Official System Identity:** Branded `/usr/lib/os-release` and KDE *About This System* metadata while preserving full Fedora repository compatibility.
- **Automatic Per-Version Migration (`vyom-migrate`):** Runs once per version jump at login to purge legacy configs and apply clean defaults without overwriting future user tweaks.
- **Hands-Free Background Updates:** Automated updates via `uupd.timer` (with a stage-only `bootc-fetch-apply-updates.timer` fallback), plus `vyom-update` and 1-command `vyom-update rollback`.
- **All-in-One Runtimes:** Pre-configured **Bottles** (Windows `.exe`) and **Waydroid** (Android `.apk`), paired with `vyom-setup` for guided initialization.

## Useful Commands Inside Vyom OS
- `vyom-doctor` — Verify OS version, migration state, auto-updater, and runtimes.
- `vyom-update` — Check and stage OS + Flatpak updates immediately.
- `vyom-update rollback` — Safely revert to the previous working OS image.
- `vyom-setup all` — Initialize Windows (Bottles) and Android (Waydroid multi-window) runtimes.
