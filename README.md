# iLighting 1.7.1 — Android 12+ Patch

Patched APK of **iLighting 1.7.1** (CSR Bluetooth LED controller, `com.oe.platform.android.rgbs.neutral`) to work on Android 12 and above. The original app is abandonware and crashes immediately on modern Android due to two missing manifest declarations.

## What was broken

### 1. Missing `android:exported` on `MainActivity`
Android 12+ (API 31+) requires every `<activity>` with an `<intent-filter>` to explicitly declare `android:exported`. The original APK omitted this, failing installation outright.

### 2. Missing Android 12 Bluetooth permissions
The app declared only the legacy `BLUETOOTH` and `BLUETOOTH_ADMIN` permissions. Android 12+ replaced these with runtime-grantable permissions for BLE scanning:
- `BLUETOOTH_SCAN`
- `BLUETOOTH_CONNECT`
- `BLUETOOTH_ADVERTISE`

Without them, the app crashed on every launch with:
```
SecurityException: Need android.permission.BLUETOOTH_SCAN permission
  at com.oe.platform.android.base.BaseActivity.onResume
```

## Download

Grab the patched APK from the [Releases](../../releases) page. Enable **Install from unknown sources** in your Android settings before installing.

## Build it yourself

Requirements: `java`, `apktool`, `zipalign`, `apksigner`, `keytool` (all standard JDK/Android SDK tools).

```bash
bash patch.sh /path/to/Ilighting_1.7.1_APKPure.apk
# outputs: Ilighting_1.7.1_patched.apk
```

The script will create a throwaway debug keystore at `~/.android/debug.keystore` if one doesn't exist.

## Tested on

- Android 14 (Pixel 9 Pro)

## Disclaimer

This entire patch — diagnosis, manifest fixes, build pipeline, and repo — was put together in about an hour using [Claude](https://claude.ai) (Anthropic's AI). It works on the hardware listed above, but comes with no warranty. Use at your own risk.

## Original app

iLighting by OE Platform — last known version 1.7.1, no longer maintained or available on the Play Store.
