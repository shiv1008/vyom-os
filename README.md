# Vyom OS (v2.5 — Obsidian Sentinel: Phase 3A + 3B)

[![Build Vyom OS](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml/badge.svg)](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml)

**Vyom OS v2.5 (Obsidian Sentinel)** unites **Phase 3A** and **Phase 3B** into an autonomous, self-defending atomic operating system built on Fedora Kinoite + KDE Plasma 6:

- **Vyom WinCore (`vyom-exe-launch`):** Double-click any Windows `.exe` or `.msi` to scan via Vyom Shield and run seamlessly inside an isolated Bottles environment.
- **Vyom DroidCore (`vyom-droid-setup`, `vyom-apk-launch`):** Zero-terminal Android 13 Hub supporting Privacy Mode (Vanilla + Aurora Store/F-Droid) or Google Play (GApps), native Multi-Window Mode + Full Android Mode, automatic VM/NVIDIA display safeguards, automatic Intel (`libhoudini`) / AMD (`libndk`) ARM translation, and double-click `.apk` installation.
- **Vyom Shield (`vyom-shield`, `vyom-sandbox`):** Pre-launch immune system checking double-extensions, binary/APK headers, developer signatures, and ClamAV antivirus definitions. Suspicious files can be quarantined (`chmod 000`) or executed inside a disposable `bubblewrap` Lockdown Sandbox with zero access to `/home`.
- **Vyom Sentinel (`greenboot` + `vyom-doctor --heal` + `vyom-sentinel.timer`):** Mandatory boot health verification with automatic atomic rollback on repeated boot failure, plus periodic silent desktop self-repair.
- **Low-Spec E-Waste Revival Mode + `recipes/vyom-lite.yml`:** Automatically tunes animations, ZRAM, and compositing for older 4–8 GB RAM laptops.
- **Vyom AI (`vyom-ai`):** Optional 100% local, $0, zero-cloud private AI assistant powered by Ollama with RAM-aware open-weights model selection.
