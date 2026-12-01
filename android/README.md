# Android build recipe

The GitHub release ships `persian-calendar-v-android-source.tar.gz`, which is
this repository without `.git`. Application code is platform-neutral; ui2's
Android backend supplies the window and event loop. The missing piece is a
thin JNI/Gradle wrapper that turns the V shared object into an installable APK.

> Status: the APK wrapper is tracked in `ROADMAP.md` v0.2. Until it lands,
> this directory documents the supported manual route.

## Prerequisites

- Linux, macOS or Windows host
- V (same version used for the desktop builds in the release notes)
- [vab](https://github.com/vlang/vab) — V Android Bootstrapper
- Java JDK >= 8
- Android SDK + NDK (Android Studio is not required)

Install `vab`:

```sh
v install vab
v ~/.vmodules/vab          # Linux/macOS
```

Point it at your SDK/NDK if auto-detection fails:

```sh
export ANDROID_SDK_ROOT=/path/to/android_sdk
export ANDROID_NDK_ROOT=/path/to/android_ndk
export JAVA_HOME=/path/to/java-jdk
```

## Building the native library

From the unpacked source bundle:

```sh
export NDK="$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/linux-x86_64/bin"
export ANDROID_CC="$NDK/aarch64-linux-android24-clang"
export CFLAGS="-fPIC"

v -enable-globals -d ui2_custom_rendering \
  -cc "$ANDROID_CC" \
  -shared -o libpersiancalendar.so .
```

Notes:

- Target API 24 or newer (`android24-clang`) — the app uses ui2's Sokol
  backend, which needs GLESv2/EGL.
- The ui2 version packaged in the release notes is the one this was tested
  against; using a different HEAD may require small source adjustments.
- If the compiler asks for `-lGLESv2 -lEGL`, add them with
  `LDFLAGS="-lGLESv2 -lEGL"`.

## Packaging with vab

Once the JNI wrapper from roadmap v0.2 is present, vab handles packaging:

```sh
v ~/.vmodules/vab --package-name com.metif12.persiancalendar \
  --app-name "Persian Calendar" \
  --icon assets/icon.png \
  --version 0.1.0
```

The generated APK lands in `build/outputs/apk/`.

## Installing

```sh
adb install -r build/outputs/apk/app-debug.apk
```

## Known limitations

- Persian text shaping currently relies on the system Arabic-capable font
  (Segoe UI on Windows; Noto Naskh Arabic on most Android installs).
- The fixed-frame 380×580 layout is designed for phones; tablet scaling is a
  v0.5 roadmap item.
