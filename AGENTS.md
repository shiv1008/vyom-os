# Vyom OS v1.1 — Cosmic Dual-Mode Workspace Rules (Google Antigravity)

You are collaborating on **Vyom OS (Cosmic Edition — Dual Mode: Unified + Vyom Worlds)**, an atomic Fedora Kinoite Linux OS built via BlueBuild (`recipes/recipe.yml`) and GitHub Actions (`shiv1008/vyom-os`).

## Core Product Architecture (Do Not Violate)
1. **Base Image & Build System:**
   - Base: `ghcr.io/ublue-os/kinoite-main` (`x86_64`) via BlueBuild (`recipes/recipe.yml`).
   - All overlay files live strictly under `files/system/usr/` and `files/system/etc/`. Never place files in `/usr/local`, `/opt`, `/var`, or `/home` inside `files/system/`.
   - Post-install script is `files/scripts/install-atmosphere.sh` (must stay executable and exit 0).
2. **All-in-One App Engine (Dual Mode):**
   - **Unified Mode (Default):** Users run Linux (Native/Flatpak/AppImage), Windows (`.exe`/`.msi` via Bottles), and Android (`.apk` via Waydroid) side-by-side with shared clipboard (`Cosmic Shelf`) and zero forced switching.
   - **Vyom Worlds Mode:** Users can optionally switch into dedicated themed realms (`cosmic`, `windows`, `android`, `studio`) with a lightweight vector warp transition (`CosmicWarpOverlay`).
   - **0 MB Idle Efficiency:** Keep `vyom-reaper` (5-minute idle shutdown for Wine/Waydroid) and `vyom-hw-tune` (auto `vm-fast` detection for VirtualBox) intact.
3. **Strict UI & VirtualBox Guardrails (Learned from Past Failures):**
   - **NEVER** use heavy screen-grab frosted-glass backdrop crops — they render as opaque boxes in VirtualBox. Use pure vector PySide6 `QPainter` styling with alpha-blended dark indigo surfaces.
   - **NEVER** put `Qt.WindowStaysOnTopHint` on the desktop HUD (`VyomCosmicDesktop`). Always keep `Qt.WindowStaysOnBottomHint` so Konsole and normal apps are never blocked. (Only transient dismissible overlays like `PrivacyCurtainOverlay` and 450ms `CosmicWarpOverlay` may stay on top.)
   - **NEVER** commit `__pycache__/` directories or `.pyc` files.

## Mandatory Verification Before Finishing Any Edit
Before summarizing changes or committing to Git, always run:
1. `python3 -B -m py_compile files/system/usr/bin/vyom-open files/system/usr/share/vyom-cosmic/vyom_cosmic_shell.py`
2. `bash -n files/scripts/install-atmosphere.sh files/system/usr/bin/vyom-* files/system/usr/libexec/vyom-compat/*.sh files/system/etc/profile.d/99-vyom-hw-tier.sh`
3. Verify `vyom-open --dry-run` classifies `.exe` -> `windows-bottles`, `.apk` -> `android-waydroid`, and ELF -> `linux-native`.
4. Always present an **Implementation Plan** artifact before modifying `recipes/recipe.yml` or deleting existing files.

## Upcoming Roadmap (Milestone 4+)
- **Milestone 4:** Cosmic SDDM login theme, 48 kHz Nada Brahma startup/UI sound pack, Sculpted Obsidian cursor theme, and Style DNA Studio presets (Cosmic, Alpine Daybreak, Midnight Obsidian).
- **Milestone 5:** Kavach Pocket Sandbox UI (`bubblewrap` profiles) + optional local Vyom AI Companion integration.
- **Milestone 6:** Optional macOS KVM bridge + ARM64 / Live USB convergence.
