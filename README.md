# Vyom OS (4.4 — Obsidian)

[![Build Vyom OS](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml/badge.svg)](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml)

**Vyom OS 4.4** is an atomic Fedora Kinoite 45 desktop built with [BlueBuild](https://blue-build.org/), pairing a reliable single-taskbar KDE Plasma 6 desktop and daily security updates with Vyom's signature Obsidian identity.

> **Naming note:** Vyom OS is an independent desktop Linux image project (`shiv1008/vyom-os`) unrelated to any third-party robotics platform using a similar name.

## Key Features (4.4)
- **Reliable Standard Taskbar + Real System Tray (`vyom-apply-layout`):** Single Plasma panel with Kickoff (`vyom-start`), pinned apps (**Dolphin**, **Brave Browser**, **Vyom Customizer**, **Konsole**, **Discover**, **Bottles**), real `org.kde.plasma.systemtray`, `org.kde.plasma.digitalclock`, and optional Show Desktop. Preserves unrelated/secondary-monitor panels, validates every widget before replacing the Vyom panel, rolls back on failure, and supports `--self-test`.
- **Daily-Driver Ready:** Includes **Brave Browser** (RPM via BlueBuild `dnf` module), **Kate**, **Gwenview**, **Okular**, **Ark**, **Spectacle**, and **KCalc**, plus daily scheduled GitHub Actions rebuilds (`03:00 UTC`) so browser and Fedora security updates arrive automatically.
- **Vyom Obsidian Identity Preserved:** **Vyom Customizer** (single-taskbar controls wired atomically to `~/.config/vyom/profile.json`), 44.1 kHz stereo **Vyom-Obsidian Soundscape**, Material You **Wallpaper-Adaptive System Icons**, genuine watermark-free **3840×2160** 4K Obsidian mountain wallpaper, and **3D Diamond-V Boot/Restart/Shutdown Splash with LUKS disk encryption passphrase prompts**.
- **Hardened Security (`vyom-shield`, `vyom-sandbox`, `vyom-exe-launch`, `vyom-droid-setup`):**
  - **Fail-closed security prompt** (Esc, Cancel, window close, or dialog error always blocks execution).
  - **Explicit ClamAV exit-code handling** (`0` clean, `1` malware quarantine, `2` scanner error blocked — never misreported as clean or malware) with independent `main` + `daily` database checks.
  - **TOCTOU-safe private staging** before scanning `.exe`/`.msi`/`.apk` files, zero broad Bottles home/launcher overrides, and child-process sandbox execution so temporary files are always deleted on exit.
  - **Audited DroidCore ARM setup** requiring explicit commit/SHA-256 verification before privileged execution, plus backup + confirmation before Waydroid reinitialization.
- **Local Private AI (`vyom-ai`):** Multi-arch (`amd64`/`arm64`) Ollama `.tar.zst` user-space installer (`~/.local`) with official `sha256sum.txt` verification and loopback-only (`127.0.0.1:11434`) serving.
- **Atomic Updates & Self-Healing:** `greenboot` rollback hooks, `uupd` (or `bootc` stage-only + independent `flatpak-system-update.timer` fallback), and `vyom-doctor` with proper non-zero exit codes on failures.

## Installation & Switching

### Switch an Existing Fedora Kinoite / `bootc` System
**Production (`main` -> `:latest`):**
```bash
sudo bootc switch ghcr.io/shiv1008/vyom-os:latest
sudo systemctl reboot
```

**Testing Branch (`testing` -> `:br-testing-45` — kept strictly separate from `:latest`):**
```bash
sudo bootc switch ghcr.io/shiv1008/vyom-os:br-testing-45
sudo systemctl reboot
```

### Generate an Installable ISO
Using the [BlueBuild CLI](https://blue-build.org/how-to/generate-iso/):
```bash
bluebuild generate-iso --iso-name vyom-os-4.4.iso image ghcr.io/shiv1008/vyom-os:latest
```

### Verification & Rollback After Boot
```bash
# Run full diagnostics (returns exit code 1 if any FAIL exists)
vyom-doctor

# Non-destructive layout self-test
vyom-apply-layout --self-test

# Update ClamAV offline signatures for full Vyom Shield verification
sudo freshclam

# Roll back to previous working deployment if needed
sudo bootc rollback && sudo systemctl reboot
```

## Editions
- `recipes/recipe.yml` — Main Vyom OS 4.4 image (built automatically by `.github/workflows/build.yml`).
- `recipes/vyom-lite.yml`, `recipes/vyom-nvidia-open.yml`, `recipes/vyom-nvidia-legacy.yml` — Synchronized 4.4 variant recipes (optional; wire into `build.yml` matrix if you want GitHub Actions to publish them alongside the main image).
