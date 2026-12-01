# Roadmap

This document tracks what is done and what comes next. Items are grouped by
release milestone; each item lists the concrete deliverable and its exit
criteria so progress is measurable.

## Status legend

- `[x]` shipped
- `[ ]` planned
- `[~]` in progress

---

## v0.1 — Foundation (shipped)

Goal: a correct, useful calendar with a single shared codebase.

- [x] Persian ↔ Gregorian conversion (Borkowski algorithm)
- [x] Persian month grid with Saturday-first week
- [x] Today highlight, month navigation and "today" button
- [x] Selected-date panel with Persian, Gregorian and Hijri dates
- [x] Fixed Iranian holiday markers
- [x] Persian text shaping/bidi helper for the custom renderer
- [x] Unit tests for conversions, month lengths and weekdays
- [x] GitHub Actions: test + Linux/Windows builds + tagged releases
- [x] Android source bundle with NDK/vab recipe
- [x] README, ROADMAP and CHANGELOG

## v0.2 — Android APK (next)

Goal: turn the Android source bundle into an installable APK from CI.

- [ ] Add a minimal JNI/Gradle wrapper around the ui2 Android entry point
      (native activity + `SAPP_MAIN` glue).
      Exit: `./gradlew assembleDebug` succeeds against a released V/ui2 pair.
- [ ] Pin V and ui2 versions in CI instead of tracking HEAD; record the exact
      commit in the release notes.
- [ ] Produce a debug APK on every `v*` tag and attach it to the release.
      Exit: `persian-calendar-v-android-arm64-debug.apk` is downloadable.
- [ ] Add a signed release APK path using a repository secret for the
      keystore. Exit: installable `...-arm64-release.apk` on API 24+.
- [ ] Verify the APK in an emulator/screenshot smoke test.
- [ ] Move from source-tarball artifact to APK as the primary Android asset.

## v0.3 — Calendar depth

Goal: match the date intelligence of the original app.

- [ ] Hijri calendar switchable between tabular and Umm al-Qura tables.
- [ ] Full Iranian holiday/event database with Hijri-based religious dates
      (convert once at build time to a compact embedded table).
- [ ] Event list panel for the selected day with scrollable details.
- [ ] Gregorian and Hijri month-view modes (view selector in header).
- [ ] Year view (12-month overview) and week view.
- [ ] Date picker / jump-to-date dialog for arbitrary Persian dates.
- [ ] Tests for every supported calendar mode and holiday rule.

## v0.4 — Settings and personalization

Goal: make the app configurable without breaking platform neutrality.

- [ ] Settings screen: main calendar, secondary calendars, first day of week,
      Persian vs Latin digits, theme.
- [ ] Persist settings in a small JSON file under the platform config dir.
- [ ] Light/dark/system themes with tokenized colors (single palette module).
- [ ] Font selection for Persian text and configurable text scale.
- [ ] Keyboard shortcuts on desktop: arrows to move by day, PgUp/PgDn by
      month, `T` for today.
- [ ] Accessibility pass: contrast ratios, focus outlines, screen-reader
      labels (`ui2` accessibility hooks where available).

## v0.5 — Desktop polish

Goal: a native-feeling app on Windows/Linux/macOS.

- [ ] macOS CI job and release artifact (x86-64 + arm64 if runner available).
- [ ] Resizable layout with a responsive grid (currently fixed 380×580).
- [ ] System tray icon with quick "today" and a compact month popup.
- [ ] Window position/size persistence.
- [ ] Installer packages (.deb/.rpm/AppImage, MSI/NSIS) or at least a tarball
      with desktop integration files.
- [ ] Offline update check against the GitHub releases API.

## v0.6 — Astronomical and utility features

Goal: optional extras from the original app, behind a feature flag.

- [ ] Prayer times for a configurable location (calculation methods).
- [ ] Sunrise/sunset and moon phase for the selected day.
- [ ] Qibla direction.
- [ ] Convert arbitrary date between all three calendars (tool view).
- [ ] Export month events to ICS.

## v1.0 — Release quality

Goal: a stable, documented, distribution-ready application.

- [ ] Freeze the data model and document it (`CONTEXT.md`).
- [ ] Full test matrix on all three OSes in CI.
- [ ] Reproducible builds with pinned V/ui2 versions.
- [ ] Signed Android APK + desktop installers in a single tagged release.
- [ ] Localization: Persian and English UI strings via an i18n module.
- [ ] Contribution guide, code of conduct and issue templates.
- [ ] Publish the first stable GitHub Release with release notes generated
      from `CHANGELOG.md`.

## Non-goals (for now)

- Wear OS / smartwatch front end.
- Web front end (the original has one; ui2-web is not a target yet).
- Full parity with the Kotlin app's compiler plugin and Gradle infrastructure.
- Compatibility shims for very old Android versions (API < 24).

## How to help

Pick any unchecked item, open an issue describing your approach, and reference
it in the PR. Prefer small, testable changes: a new calendar rule should ship
with a table-driven test in `cal_test.v`, a UI change with a screenshot in the
PR body.
