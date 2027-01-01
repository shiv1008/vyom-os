# Vyom OS (v2.0 — Phase 2: Native UX, Control Center Hub & Visual Polish)

[![Build Vyom OS](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml/badge.svg)](https://github.com/shiv1008/vyom-os/actions/workflows/build.yml)

**Vyom OS v2.0** completes **Phase 2** of the Vyom OS roadmap: a refined **KDE Plasma 6** atomic desktop operating system featuring a complete Obsidian & Gold Control Center with integrated Notifications & One-Click Atomic Rollback, sculpted window buttons, watermark-free 4K wallpaper, desktop icons, `Super+Space` Command Palette, `plasma-setup` first-boot onboarding, and modular Intel/AMD + NVIDIA BlueBuild editions.

## Highlights in Phase 2 (v2.0)
- **Control Center v2.0 + Integrated Notifications Hub:** Redesigned Obsidian & Gold glass panel with a matching glossy `vyom-control` icon, 2×2 quick tiles (Network, Bluetooth, Night Light, Power Mode), custom tick-free capsule sliders (Volume + Display Brightness), inline Notifications controls (DND toggle, Test, Manage) + tray notification bell, Media card, and **One-Click Atomic Rollback** (`bootc rollback` with confirmation).
- **Sculpted Minimize / Maximize / Close Window Buttons:** Native `VyomObsidian` Aurorae window decoration with warm Gold minimize, Violet-Gold maximize/restore, and Ruby-Gold close `×` buttons.
- **Clean 4K Wallpaper:** Automated build-time `vyom-clean-wallpaper` removes the bottom-right corner watermark from the 4K Obsidian Horizon wallpaper seamlessly.
- **Desktop Icons Out of the Box:** Folder View desktop pre-populated with clean shortcuts (`Home`, `Trash`, `Vyom Store`, `Windows Apps`, `Vyom Health`, `Settings`).
- **Command Palette & Onboarding:** `Super+Space` floating KRunner search, `plasma-setup` first-boot wizard support, and modular `recipes/common/` + `vyom-nvidia-open.yml` / `vyom-nvidia-legacy.yml` editions.
- **Fixed `vyom-doctor` v2.0:** `pipefail`-safe QML log check plus live checks for Aurorae window buttons, desktop icons, and notification applet (`0 FAIL`).
