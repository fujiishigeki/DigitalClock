# Digital Clock

This SwiftUI app targets macOS 14 or later and uses Swift Package Manager
with Swift 6.0 or later.

## Coding and Commit Guidelines

- Limit each line of source code to 79 characters.
- Follow PEP 8 for Python code.
- Write Git commit messages in English.

## GitHub Operations

- Always use the local `gh` CLI for GitHub operations, including creating
  or reviewing pull requests, retrieving diffs, and viewing issues.
- Use only local `git` and `gh` commands for these workflows. Do not use
  web integrations or external connectors.
- Write pull request titles in English.

## Development

- Run `swift run` from the project root to launch the app.
- Run `swift test` to execute the tests in `Tests/DigitalClockTests/`.
- Besides the standard SwiftPM layout, scripts live in `scripts/`
  and all generated output (app bundle, disk image) in `build/`, so
  the root holds only sources, one ignore rule covers the output,
  and `rm -rf build` cleans it.
- Run `scripts/build-app.sh` to build the release app. This replaces
  the existing `build/Digital Clock.app`.
- Run `scripts/release.sh` to build, sign (Developer ID, hardened
  runtime), and notarize `build/DigitalClock-<version>.dmg`
  (`SKIP_NOTARIZE=1` signs only). Signing must stay the last change
  to the bundle.
- Edit source files under `Sources/DigitalClock/`. The `.build/` and
  `build/` directories contain generated files.

## Project Conventions

- Keep English and Japanese UI strings in sync in the `en.lproj` and
  `ja.lproj` directories under `Sources/DigitalClock/Resources/`.
  Use `Localization.text` for translated labels.
- Preserve existing `@AppStorage` keys and stored identifiers when changing
  labels so users retain their settings.
- For clock layout changes, check both time formats at all four font sizes
  with milliseconds enabled at the minimum window width.
