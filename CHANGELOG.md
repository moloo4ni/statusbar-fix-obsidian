# Changelog

## v1.4

Cleanup release based on a full audit of the module against Android 15/16
(lineage-22.0 and lineage-23.0) and TrebleDroid sources.

### Fixed
- Removed six SystemUI dimen overrides that no longer exist in Android
  15/16 SystemUI and were silently ignored (`status_bar_height`,
  `status_bar_header_height`, `quick_qs_offset_height`,
  `quick_qs_total_height`, `quick_qs_total_height_with_media`,
  `qs_header_top_padding`).
- Removed the "AMOLED burn-in protection" overlay
  (`config_statusBarBurnInProtection` / `config_shift_interval`): these
  resources do not exist in AOSP/LineageOS SystemUI on any release, so the
  feature never worked.
- Raised overlay priority from 1 to 9999 so the module's static overlays
  win over TrebleDroid device overlays (static overlays cannot be
  reordered at runtime).
- Removed the overlay enable/disable logic from `service.sh`: static
  overlays are immutable on Android 11+, so those commands always failed.
  The only overlay the old loop could actually disable was
  `me.phh.treble.overlay.systemui.falselocks`, which is unrelated to the
  status bar and was racing treble_app every boot.
- Removed `settings delete secure sysui_rounded_*` calls (these settings
  have no effect on Android 15/16).
- `service.sh` now backs up the Phh Treble padding props on first boot
  (to `/data/adb/statusbar-fix-obsidian/`, so the backup survives module
  updates); a new `uninstall.sh` restores them when the module is removed.
- Removed duplicated `values-port/` resource directories (byte-identical
  to `values/`).
- Overlays are now signed with the AOSP platform testkey instead of a
  freshly generated key per build — the certificate is stable across
  releases.
- v4 signature files (`.idsig`) are no longer produced, so they can no
  longer leak into the module zip.
- CI now installs a pinned Android SDK (build-tools 35.0.0,
  platform android-35), pins the runner image, and pins all actions by
  commit SHA.
- Added `updateJson` to `module.prop` so root managers can offer updates.

### Docs
- README rewritten as plain text (no badges) and split into English
  (`README.md`) and Russian (`README.ru.md`).
- Removed wrong Ubuntu/Fedora dependency instructions (an `aapt2` distro
  package does not exist; the build requires an SDK tree).
- Compatibility claim narrowed from "Android 13+" to the actually tested
  target (Android 16 GSI; resources also verified against Android 15);
  added a warning that removing the display
  cutout lets apps draw under the camera hole.

## v1.3
- Dynamic version in build, CI refactor, `.idsig` cleanup.

## v1.2
- Notch killer and burn-in protection (the latter turned out to be
  ineffective, removed in v1.4).

## v1.1
- CI/CD migration, dimens updates.
