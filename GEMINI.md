# Rules for AI assistants working on Vyom OS

Goal: a stable, usable desktop. Stability comes before features and effects.

## Keep
- One taskbar made of stock Plasma widgets, including the system tray. Wi-Fi lists,
  notification pop-ups, Bluetooth and USB drives depend on it.
- One recipe (`recipes/recipe.yml`), with the Fedora version pinned.
- Stock Breeze window decoration and KDE's own GTK theme sync.

## Do not
- Replace stock widgets with custom QML panels, search bars or control centres.
- Call anything a sandbox, scanner or self-healing unless it was tested to do that.
- Add boot health checks or timers that reboot or change the user's files.
- Say something is tested or passing unless it was actually run.
- Change `cosign.pub`, `.github/` signing or the image name.

## Before committing
- `bash -n files/system/usr/bin/vyom-* files/scripts/*.sh` (bash scripts only).
- Bump `TARGET_VERSION` in `vyom-migrate` when desktop settings change.
- Change one thing at a time and test it in the VM.
