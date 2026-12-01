# Changelog

All notable changes to this project are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Fixed

- CI: keep the downloaded V release archive out of the Android source bundle.

### Planned

- See [ROADMAP.md](ROADMAP.md) for v0.2 and beyond.

## [0.1.0] - 2026-12-01

### Added

- Persian (Jalali) month calendar with Saturday-first week and today highlight.
- Exact Gregorian ↔ Persian conversion using the Borkowski algorithm.
- Tabular Hijri date display in the selected-date panel.
- Fixed Iranian holiday markers (Nowruz 1–4, 12, 13, 14/15 Khordad, 13 Aban,
  19 Dey, 22 Bahman).
- Month navigation buttons and an "امروز" (today) shortcut.
- Persian text shaping/bidi helper (`fashape`) for ui2's custom renderer.
- Unit tests for conversion round trips, month lengths and weekdays.
- GitHub Actions workflow testing the suite and building Linux, Windows and
  Android-source artifacts; tagged releases attach all artifacts.
- README, ROADMAP and Android build recipe.

[Unreleased]: https://github.com/metif12/persian-calendar-v/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/metif12/persian-calendar-v/releases/tag/v0.1.0
