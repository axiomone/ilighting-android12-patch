#!/usr/bin/env bash
set -e

ORIGINAL="${1:-Ilighting_1.7.1_APKPure.apk}"
OUTPUT="Ilighting_1.7.1_patched.apk"
WORKDIR="$(mktemp -d)"
KEYSTORE="$HOME/.android/debug.keystore"

if [[ ! -f "$ORIGINAL" ]]; then
  echo "Usage: $0 /path/to/Ilighting_1.7.1_APKPure.apk"
  exit 1
fi

# Download apktool if not present
APKTOOL="$HOME/.local/bin/apktool.jar"
if [[ ! -f "$APKTOOL" ]]; then
  mkdir -p "$(dirname "$APKTOOL")"
  echo "Downloading apktool..."
  APKTOOL_URL=$(curl -s https://api.github.com/repos/iBotPeaches/Apktool/releases/latest \
    | grep browser_download_url | grep '\.jar"' | head -1 | cut -d'"' -f4)
  curl -L -o "$APKTOOL" "$APKTOOL_URL"
fi

# Create debug keystore if not present
if [[ ! -f "$KEYSTORE" ]]; then
  mkdir -p "$(dirname "$KEYSTORE")"
  keytool -genkeypair -keystore "$KEYSTORE" -alias androiddebugkey \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" \
    -storepass android -keypass android
fi

echo "Decompiling..."
java -jar "$APKTOOL" d "$ORIGINAL" -o "$WORKDIR/src" --no-src -f

echo "Patching AndroidManifest.xml..."
sed -i \
  's/android:name="com.oe.platform.android.activity.MainActivity"/android:exported="true" android:name="com.oe.platform.android.activity.MainActivity"/' \
  "$WORKDIR/src/AndroidManifest.xml"

# Insert Android 12 Bluetooth permissions after BLUETOOTH_ADMIN
sed -i \
  '/android.permission.BLUETOOTH_ADMIN/a\    <uses-permission android:name="android.permission.BLUETOOTH_SCAN" android:usesPermissionFlags="neverForLocation"/>\n    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>\n    <uses-permission android:name="android.permission.BLUETOOTH_ADVERTISE"/>' \
  "$WORKDIR/src/AndroidManifest.xml"

echo "Recompiling..."
java -jar "$APKTOOL" b "$WORKDIR/src" -o "$WORKDIR/unaligned.apk"

echo "Aligning..."
zipalign -f 4 "$WORKDIR/unaligned.apk" "$WORKDIR/aligned.apk"

echo "Signing..."
apksigner sign \
  --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android \
  --out "$OUTPUT" "$WORKDIR/aligned.apk"

rm -rf "$WORKDIR"
echo "Done: $OUTPUT"
