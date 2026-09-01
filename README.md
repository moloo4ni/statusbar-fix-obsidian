# Redmi Note 14 Pro 4G (obsidian) — Status Bar & QS Height Fix

[Русская версия](README.ru.md)

A Magisk / KernelSU / APatch module that fixes the oversized status bar,
Quick Settings header, and lock screen offsets on the Redmi Note 14 Pro 4G
(codename `obsidian`) when running a GSI.

Tested configuration:

- Device: Redmi Note 14 Pro 4G (obsidian)
- GSI: LineageOS 23.x (Android 16) by MisterZtr (TrebleDroid-based)
- Root: Magisk

Other Android 15/16 GSIs may work but are untested — every overridden
resource has been verified to exist in both lineage-22.0 (Android 15) and
lineage-23.0 (Android 16). Older GSIs (Android 13/14) are not supported:
SystemUI resource names changed between releases.

## What it does

- Ships two resource overlays (RRO): one for the Android framework
  (`android`), one for SystemUI (`com.android.systemui`).
- Sets the status bar height to 36 dp (24 dp in landscape) and aligns the
  Quick Settings header offsets to match.
- Clears the display cutout definition so the system no longer enforces a
  minimum status bar height around the punch-hole camera.
- Clears the Phh Treble status bar padding properties on every boot, since
  they would override the static overlays. Your original values are backed
  up on first boot and restored when the module is uninstalled.

## Warning: display cutout removal

The module empties `config_mainBuiltInDisplayCutout`, which means the system
stops being aware of the punch-hole camera entirely. Fullscreen apps and
videos may draw content under the camera hole. This is the trade-off that
allows the smaller status bar; if that bothers you, this module is not for
you.

## Installation

1. Download the latest zip from the Releases page.
2. Flash it in Magisk, KernelSU, or APatch.
3. Reboot.

The module clears the Phh Treble status bar padding automatically. If you
have previously set custom values in Phh Treble Settings → Misc features
(rounded corners diameter, status bar paddings), they will be cleared on
boot and restored on uninstall.

## Building from source

Requirements: JDK 17+, `zip`, and an Android SDK tree containing
`build-tools/` and `platforms/android-*/android.jar`.

On Arch Linux everything is available via pacman/AUR (installs into
`/opt/android-sdk`, which build.sh finds automatically):

```
sudo pacman -S jdk17-openjdk zip
paru -S android-sdk-build-tools android-platform
./build.sh
```

On other distros, install the SDK components with Google's sdkmanager
(standalone distro packages of aapt2/apksigner are not enough — the
script needs the SDK directory layout):

```
sdkmanager "build-tools;35.0.0" "platforms;android-35"
./build.sh
```

The SDK is located via `$SDK_DIR`, `$ANDROID_HOME`, or `$ANDROID_SDK_ROOT`
(in that order), falling back to `/opt/android-sdk`. Exact versions can be
pinned with `BUILD_TOOLS_VERSION` and `PLATFORM`:

```
SDK_DIR=~/Android/Sdk BUILD_TOOLS_VERSION=35.0.0 PLATFORM=android-35 ./build.sh
```

The flashable zip appears in `out/`. Overlays are signed with the public
AOSP platform testkey (`keys/`), so the certificate is identical across
builds and releases.

## Repository layout

```
src/android/res/       framework RRO (status bar heights, cutout config)
src/systemui/res/      SystemUI RRO (QS header heights, paddings)
module_template/       module skeleton (module.prop, service.sh, uninstall.sh)
keys/                  AOSP platform testkey used for signing
build.sh               builds both overlays and packages the module zip
```

Pushing a `v*` tag triggers GitHub Actions, which builds the module with a
pinned SDK and attaches the zip to a release.

## License

GPL-3.0 — see [LICENSE](LICENSE).
