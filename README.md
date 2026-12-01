# Persian Calendar (V + ui2)

[![build-release](https://github.com/metif12/persian-calendar-v/actions/workflows/build-release.yml/badge.svg)](https://github.com/metif12/persian-calendar-v/actions/workflows/build-release.yml)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

A cross-platform Persian (Jalali / Shamsi / Solar Hijri) calendar written in
[V](https://vlang.io) and built on the [ui2](https://github.com/vlang/ui) UI
layer. It is a from-scratch V recreation of the core of
[persian-calendar/persian-calendar](https://github.com/persian-calendar/persian-calendar),
the popular free and open-source Android Persian calendar.

![Persian Calendar screenshot](assets/screenshot.png)

## Why this exists

The original app is a large Kotlin/Jetpack Compose project with fifteen years
of history and platform-specific front ends. This repository keeps the part
that defines the product — accurate Persian date conversion, a clear month
view, holidays and multi-calendar date details — and implements it once in V.
ui2's custom renderer gives us one codebase for desktop and a path to Android.

## Features

- **Persian calendar grid** — Saturday-first week, today highlight, holiday
  markers, month navigation and a "today" shortcut.
- **Exact conversions** — Borkowski algorithm (the one used by jalaali-js),
  exact for Jalaali years -61…3177 (Gregorian roughly 560…3798).
- **Multi-calendar detail panel** — selected date shown in Persian,
  Gregorian and tabular Islamic (Hijri) calendars, plus the weekday.
- **Persian typography** — bundled `fashape` helper performs joining and
  bidi-lite layout for the custom renderer, which has no HarfBuzz/FriBidi.
- **Holidays** — fixed Iranian national holidays (Nowruz 1–4, 12, 13,
  14/15 Khordad, 13 Aban, 19 Dey, 22 Bahman) with room for a full event DB.
- **Cross-platform** — one application module; ui2 supplies the native
  window on Linux/macOS/Android and the custom renderer on Windows.

## Repository layout

```
.
├── .github/workflows/build-release.yml   CI: test, builds, tagged releases
├── android/README.md                     Android NDK/vab build recipe
├── assets/screenshot.png                 captured app window
├── fashape/fashape.v                     Persian shaping + bidi helper
├── main.v                                app state, UI, event handling
├── cal.v                                 calendar conversions + weekdays
├── cal_test.v                            conversion tests
├── build.vsh                             convenience build script
├── ROADMAP.md                            phased development plan
├── CHANGELOG.md                          release notes
└── v.mod
```

## Build and run locally

You need a recent V compiler and the [ui2 module](https://github.com/vlang/ui2)
installed at `~/.vmodules/ui2` (or a clone next to this project).

```sh
# Desktop (Linux / macOS)
v -enable-globals -d ui2_custom_rendering -o persian-calendar .

# Windows (with a working C compiler)
v -enable-globals -d ui2_custom_rendering -cc gcc -o persian-calendar.exe .

# Or use the helper script
v run build.vsh
```

Then launch `./persian-calendar` (or `persian-calendar.exe`).

### Tests

```sh
v -enable-globals -d ui2_custom_rendering test .
```

The suite covers Gregorian→Persian conversion, round trips across leap years,
Persian month lengths and weekday computation.

## CI and releases

Every push and pull request runs the unit suite and builds Linux and Windows
binaries, plus an Android source bundle. Pushing a `v*` tag runs the same jobs
and publishes a GitHub Release with all artifacts attached.

| Artifact | Platform | Notes |
| --- | --- | --- |
| `persian-calendar-v-linux-amd64` | Linux x86-64 | Native ui2 custom renderer |
| `persian-calendar-v-windows-amd64.exe` | Windows x86-64 | Native ui2 custom renderer |
| `persian-calendar-v-android-source.tar.gz` | Android | Source + NDK/vab recipe; APK packaging is tracked in the roadmap |

See [ROADMAP.md](ROADMAP.md) for the plan to ship a signed APK directly from
CI.

## Platforms

| Platform | Status | Artifact |
| --- | --- | --- |
| Windows | working | `.exe` release asset |
| Linux | working | ELF release asset |
| macOS | source build (not in CI yet) | local build |
| Android | source + build recipe | tarball release asset |

## Contributing

1. Fork and branch from `main`.
2. Keep changes platform-neutral; put UI code in `main.v` and date logic in
   `cal.v` with tests in `cal_test.v`.
3. Run `v -enable-globals -d ui2_custom_rendering test .` before opening a PR.
4. Update `CHANGELOG.md` for user-visible changes.

## License

GPL-3.0 — same license as the original Persian Calendar project. See [LICENSE](LICENSE).
