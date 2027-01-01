# Vyom OS (v1.5 — Phase 1: Obsidian & Gold Visual Core)

[![Build Vyom OS](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml/badge.svg)](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml)

**Vyom OS v1.5** completes **Phase 1 (Visual Core & Runtime Diagnostics)** of the Vyom OS roadmap: a native **KDE Plasma 6** atomic desktop operating system with a zero-artifact **Obsidian, Violet & Warm Gold** theme across Plasma, Qt, GTK3, GTK4, and Flatpak apps.

## What's New in Phase 1 (v1.5)
- **Zero-Artifact 9-Slice Plasma Theme (`VyomObsidian` v1.5):** Hand-verified `panel-background.svg` and `dialogs/background.svg` across base, `translucent/`, `opaque/`, and `solid/` variants with `hint-stretch-borders` and open exterior gold hairlines—permanently eliminating repeating grey tile blocks and hollow corner cutouts on both bare metal and VirtualBox VMs.
- **True Floating Pill Layout:** Centered floating Top HUD (`VYOM OS // HUD`), compact fit-to-content floating Bottom Dock (Start Menu + pinned apps), and a dedicated floating Bottom-Right Status Pill (System Tray, Control Center, Clock).
- **Unified Qt + GTK3/4 + Flatpak Dark Obsidian Styling:** Matching color scheme (`VyomObsidianGold.colors`), GTK3/GTK4 CSS overrides, and system-wide Flatpak theme bridges so third-party apps match the Obsidian & Gold glass aesthetic.
- **Honest Runtime `vyom-doctor` v1.5:** Audits real SVG `hint-stretch-borders` integrity, checks for shadowing `.svgz` files, scans live `plasmashell` journal errors, inspects GPU acceleration vs. `llvmpipe`, checks PipeWire audio sinks, and verifies atomic update readiness.

## Commands Inside Vyom OS
- `vyom-doctor` — Full runtime health, SVG integrity, QML log, GPU, audio, update, and app-runtime audit.
- `vyom-update` / `vyom-update status` / `vyom-update rollback` — Manage atomic OS updates and instant rollback.
- `vyom-reset-desktop` — Reapply the pristine v1.5 floating HUD, dock, status pill, theme, and GTK sync anytime.
- `vyom-setup all` — Initialize unified Windows (Bottles) & Android (Waydroid) app support.
