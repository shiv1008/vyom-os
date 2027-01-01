# Vyom OS 3.0

An atomic Fedora Kinoite 45 (KDE Plasma 6) image built with BlueBuild.

- One taskbar: Start, apps, system tray, clock.
- Windows programs through Bottles, Android apps through Waydroid.
- Automatic updates; `vyom-update rollback` returns to the previous version.

Tools: `vyom-doctor` (check), `vyom-reset-desktop` (rebuild the taskbar), `vyom-update`.
If the taskbar ever disappears: press Ctrl+Alt+T and run `vyom-reset-desktop`.

Update an installed system: `sudo bootc upgrade && systemctl reboot`
