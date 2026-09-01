#!/bin/bash
set -euo pipefail

# --- Locate Android SDK ---------------------------------------------------
# Priority: $SDK_DIR > $ANDROID_HOME > $ANDROID_SDK_ROOT > /opt/android-sdk
SDK_DIR="${SDK_DIR:-${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/opt/android-sdk}}}"

if [ ! -d "$SDK_DIR" ]; then
    echo "Error: Android SDK not found at $SDK_DIR." >&2
    echo "Install the SDK (build-tools + a platform) and set SDK_DIR or ANDROID_HOME." >&2
    exit 1
fi

# Pin exact versions via env (used by CI); default to newest installed.
if [ -n "${BUILD_TOOLS_VERSION:-}" ]; then
    BUILD_TOOLS_DIR="$SDK_DIR/build-tools/$BUILD_TOOLS_VERSION"
else
    BUILD_TOOLS_DIR=$({ find "$SDK_DIR/build-tools" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort -V | tail -n 1; } || true)
fi

if [ -n "${PLATFORM:-}" ]; then
    ANDROID_JAR="$SDK_DIR/platforms/$PLATFORM/android.jar"
else
    ANDROID_JAR="$({ find "$SDK_DIR/platforms" -mindepth 1 -maxdepth 1 -type d -name 'android-*' 2>/dev/null | sort -V | tail -n 1; } || true)/android.jar"
fi

if [ -z "$BUILD_TOOLS_DIR" ] || [ ! -d "$BUILD_TOOLS_DIR" ] || [ ! -f "$ANDROID_JAR" ]; then
    echo "Error: could not find build-tools or android.jar inside $SDK_DIR." >&2
    echo "Run: sdkmanager 'build-tools;35.0.0' 'platforms;android-35'" >&2
    exit 1
fi

export PATH="$BUILD_TOOLS_DIR:$PATH"
echo "Using build-tools: $BUILD_TOOLS_DIR"
echo "Using android.jar: $ANDROID_JAR"

# --- Prepare output -------------------------------------------------------
OUT_DIR="out"
rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"

MODULE_VER=$(grep '^version=' module_template/module.prop | cut -d= -f2)
ZIP_NAME="StatusbarFixObsidian-v${MODULE_VER}.zip"

# Signing key: the well-known AOSP platform testkey (checked into keys/),
# so the overlay certificate stays identical across releases.
SIGN_KEY="keys/testkey.pk8"
SIGN_CERT="keys/testkey.x509.pem"

# Clean compiled overlays from the module skeleton
rm -rf module_template/system/product/overlay
mkdir -p module_template/system/product/overlay

# --- Build both RRO overlays ----------------------------------------------
for TARGET in android systemui; do
    echo "Building overlay: $TARGET"

    COMPILED_RES="$OUT_DIR/compiled_$TARGET"
    UNSIGNED_APK="$OUT_DIR/unsigned_$TARGET.apk"
    ALIGNED_APK="$OUT_DIR/aligned_$TARGET.apk"

    if [ "$TARGET" = "android" ]; then
        FOLDER_NAME="StatusbarFixObsidianAndroid"
    else
        FOLDER_NAME="StatusbarFixObsidianSystemUI"
    fi

    TARGET_DIR="module_template/system/product/overlay/$FOLDER_NAME"
    mkdir -p "$COMPILED_RES" "$TARGET_DIR"

    aapt2 compile --dir "src/$TARGET/res" -o "$COMPILED_RES/"

    aapt2 link -o "$UNSIGNED_APK" \
        -I "$ANDROID_JAR" \
        --manifest "src/$TARGET/AndroidManifest.xml" \
        -R "$COMPILED_RES"/*.flat \
        --no-resource-removal \
        --auto-add-overlay

    zipalign -f -p 4 "$UNSIGNED_APK" "$ALIGNED_APK"

    # v4 signing off: it emits .idsig side files that would otherwise be
    # magic-mounted into /product/overlay alongside the APK.
    apksigner sign \
        --key "$SIGN_KEY" \
        --cert "$SIGN_CERT" \
        --v4-signing-enabled false \
        --out "$TARGET_DIR/$FOLDER_NAME.apk" \
        "$ALIGNED_APK"
done

# --- Package the Magisk/KernelSU/APatch module ----------------------------
(cd module_template && zip -r "../$OUT_DIR/$ZIP_NAME" . -x '*.bak' > /dev/null)

echo "Build complete: $OUT_DIR/$ZIP_NAME"
