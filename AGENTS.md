# Vyom OS - rules for AI assistants

Vyom OS is an atomic Fedora Kinoite / KDE Plasma 6 image built with BlueBuild (`recipes/recipe.yml` + `recipes/common/`).
One native Plasma desktop. Look: Obsidian, Violet & Warm Gold (`VyomObsidian` theme).

## Do
- Keep overlay files under `files/system/usr/` and `files/system/etc/`. Post-install script: `files/scripts/install-vyom.sh`.
- Preserve the user's original `Vyom-Obsidian` icon style and `Vyom-Obsidian-Cursors` theme; new custom icons (like `vyom-control.svg`) must match that glossy Obsidian & Gold rounded-squircle style.
- Talk to Plasma and KWin with `busctl --user`. Fedora has no `qdbus6` command (it is `qdbus-qt6`).
- Size panel applets with `Layout.minimumWidth/preferredWidth`, not `implicitWidth`.
- Keep every Plasma 9-slice SVG (`panel-background.svg`, `dialogs/background.svg`, `opaque/`, `solid/`) with `id="hint-stretch-borders"` and `stroke="none"` on closed corner fill paths.
- Bump `TARGET_VERSION` in `vyom-migrate` AND `"Version"` in theme/plasmoid `metadata.json` whenever desktop setup changes, and purge `~/.cache/plasma_theme_*`, `~/.cache/plasma-svgelements*`, and `~/.cache/icon-cache.kcache`.
- Run `bash -n` on every Bash script before committing.

## Do not
- Bring back the old overlays (PySide6 shell, "Vyom Worlds", atmosphere layers).
- Leave `.svgz` files alongside `.svg` files in `desktoptheme/VyomObsidian`.
- Hide errors from layout commands or stamp a migration that failed.
- Turn on blur in virtual machines.
- Change `cosign.pub` or the signing setup.
