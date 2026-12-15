# Neon Ronin — Android build and deployment

## Current build status

The Godot project is prepared with Android export presets, package metadata, a landscape display configuration, an original launcher icon, an offline manifest configuration, and build scripts. **No APK or AAB has been built or device-tested in this workspace.** Godot 4, Android SDK/ADB, Java/keytool, export templates, and release signing credentials were not available here. The release outputs and installation checks below are therefore pending; do not treat this as a deployed build.

## Release profile

- Display name: **Neon Ronin**
- Android application ID: `com.neonronin.game` — choose/finalize this before the first Play upload; it is effectively permanent after publication.
- Version name/code: `1.0.0` / `1`
- Orientation: landscape, immersive full-screen.
- Minimum Android API: 23 (Android 6.0); target API: 36. Use a current Godot 4 Android export template and Android SDK/platform tools that support API 36.
- CPU architectures: ARMv7 and ARM64 enabled; x86 variants disabled.
- Permissions: Internet and custom permissions disabled. The game uses local `user://` saves and has no network client or online service dependency. No storage permission is needed for app-private save data.
- Renderer: Godot Compatibility renderer for broad mobile-GPU support.
- Icon: `Assets/neon_ronin_icon.png` (512×512), plus `Assets/neon_ronin_icon_192.png` for the Android launcher.

These settings cover the app’s declared configuration; final manifest values must still be inspected from a generated APK/AAB.

## One-time workstation setup

1. Install a current stable **Godot 4.x** release, its matching Android export templates, Android SDK command-line tools, platform/build tools for API 36, and a compatible JDK. Configure the SDK/JDK paths in Godot Editor’s Android Editor Settings.
2. Run `scripts/setup_android_export.sh`. This creates a mode-600 local `export_presets.cfg` from the checked-in template. The local file is ignored by Git.
3. In Godot, open **Project → Export**. The three presets are **Android Debug APK**, **Android Release APK**, and **Android Play AAB**. Confirm the package ID, version, API levels, landscape orientation, architecture, icon, and Internet permission setting.
4. Create or use a developer-owned release keystore outside this repository. For a new upload key, `keytool` can prompt interactively (do not put passwords on the command line):

   ```sh
   mkdir -p "$HOME/.android"
   keytool -genkeypair -v \
     -keystore "$HOME/.android/neon-ronin-upload.keystore" \
     -alias neonronin \
     -keyalg RSA -keysize 4096 -validity 10000
   ```

   Back up the keystore and alias securely. In the Godot Export UI, set the release keystore path, alias, and passwords locally for both release presets. Godot stores export preset secrets in its local preset file; keep that file mode-restricted and **never commit, upload, paste, or log it**. `.gitignore` excludes the local presets and keystore formats. For Play, enable Play App Signing and retain the upload key securely. Do not regenerate or replace a production key without following Google Play’s key-rotation process.
5. Confirm the application ID is owned by the intended publisher and increment `version/code` for every subsequent Play release.

## Build artifacts

From the repository root, after local SDK/templates and signing are configured:

```sh
./scripts/build_android.sh debug    # build/android/NeonRonin-debug.apk
./scripts/build_android.sh release  # release APK and Play AAB
./scripts/build_android.sh all      # all three artifacts
```

The script uses `GODOT_BIN` if set, otherwise searches for `godot` or `godot4`. It fails if Godot is unavailable or an export file is not produced. Release APK/AAB export requires the developer’s local release key. Build artifacts are intentionally ignored by Git; archive and distribute the generated outputs through the appropriate private testing or Play Console channels.

## Installation and deployment validation checklist

Run on at least one physical ARM64 Android phone and one different screen size/aspect-ratio device or emulator. Use the debug APK for internal QA, then install-test the signed release APK. Inspect the AAB with `bundletool` and validate Play Console pre-launch reports.

- [ ] `adb install -r build/android/NeonRonin-debug.apk`, launch, and inspect startup/logcat.
- [ ] Verify landscape lock, immersive UI, aspect-ratio behavior, safe touch targets, and multi-finger movement/attack/ability input.
- [ ] Exercise combat, all five abilities, all enemy types, all boss phases, level unlocks, rewards, shop purchases, and customization.
- [ ] Pause/resume, settings, restart, main-menu navigation, Android app background/foreground, and force-stop/relaunch.
- [ ] Earn currency, make a purchase, force-stop, relaunch, and verify balances/unlocks/upgrades/settings persist.
- [ ] Check APK manifest/Play AAB for application ID, version, min/target API, landscape orientation, app icon, and absence of unneeded permissions (especially `INTERNET`).
- [ ] Test with airplane mode enabled; verify launch, gameplay, audio, and local saves.
- [ ] Profile frame time, memory, thermals, and battery on a low-end supported device during the busiest waves and boss fights.
- [ ] Build and install the signed release APK; upload the AAB to a Play internal-testing track and resolve policy/pre-launch warnings.

## QA report at handoff

| Area | Current evidence | Still required |
|---|---|---|
| Godot project source/config | Present; Godot app metadata and Android preset template added | Open/import in the actual target Godot version and resolve any export-preset/version compatibility warnings |
| Package/version/orientation/icon | Configured as above; app icon assets generated | Verify exported manifest and launcher icon on device |
| Permissions/offline | Internet permission disabled in template; source has no remote client; saves are local | Inspect actual package manifest and run airplane-mode test |
| Debug APK | Not generated | Build and install with Android SDK/export templates |
| Signed release APK | Not generated; no developer key supplied | Configure developer-owned signing locally, export, install-test |
| Release AAB | Not generated; no developer key supplied | Export with release key, inspect using bundletool, upload to Play internal test |
| Device launch, save, performance | Not run; no Android device/ADB available | Complete checklist above |

No successful build, installation, device test, or deployment is claimed until those checks are completed with generated artifacts.
