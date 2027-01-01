# Vyom OS - rules for AI assistants

Vyom OS is an atomic Fedora Kinoite / KDE Plasma 6 image built with BlueBuild (`recipes/recipe.yml`).
One native Plasma desktop. Look: Obsidian, Violet & Warm Gold (`VyomObsidian` theme).

## Do
- Keep overlay files under `files/system/usr/` and `files/system/etc/`. Post-install script: `files/scripts/install-vyom.sh`.
- Talk to Plasma and KWin with `busctl --user`. Fedora has no `qdbus6` command (it is `qdbus-qt6`).
- Size panel applets with `Layout.minimumWidth/preferredWidth`, not `implicitWidth`.
- Ensure every Plasma 9-slice SVG (`panel-background.svg`, `dialogs/background.svg`, and their `opaque/` & `solid/` variants) includes `id="hint-stretch-borders"` and uses `stroke="none"` on closed corner fill paths so panels never tile or show white corner cutouts.
- Bump `TARGET_VERSION` in `vyom-migrate` AND `"Version"` in `VyomObsidian/metadata.json` whenever desktop config or SVGs change, and purge `~/.cache/plasma_theme_*` + `~/.cache/plasma-svgelements*`.
- Run `bash -n files/system/usr/bin/vyom-* files/scripts/*.sh` before committing.

## Do not
- Bring back the old overlays (PySide6 shell, "Vyom Worlds", atmosphere layers).
- Leave `.svgz` files alongside `.svg` files in `desktoptheme/VyomObsidian` (Plasma prioritizes `.svgz`).
- Hide errors from layout commands or stamp a migration that failed.
- Turn on blur in virtual machines.
- Delete user themes or settings that Vyom did not create.
- Change `cosign.pub` or the signing setup.
