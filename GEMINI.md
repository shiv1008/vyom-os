# Vyom OS - rules for AI assistants

Vyom OS is an atomic Fedora Kinoite / KDE Plasma 6 image built with BlueBuild (`recipes/recipe.yml`).
One native Plasma desktop. Look: Obsidian, Violet & Gold.

## Do
- Keep overlay files under `files/system/usr/` and `files/system/etc/`. Post-install script: `files/scripts/install-vyom.sh`.
- Talk to Plasma and KWin with `busctl --user`. Fedora has no `qdbus6` command (it is `qdbus-qt6`).
- Size panel applets with `Layout.minimumWidth/preferredWidth`, not `implicitWidth`.
- Bump `TARGET_VERSION` in `vyom-migrate` when the desktop setup changes, or existing installs ignore it.
- Run `bash -n files/system/usr/bin/vyom-* files/scripts/*.sh` before committing.

## Do not
- Bring back the old overlays (PySide6 shell, "Vyom Worlds", atmosphere layers).
- Hide errors from layout commands or stamp a migration that failed.
- Turn on blur in virtual machines.
- Delete user themes or settings that Vyom did not create.
- Change `cosign.pub` or the signing setup.
