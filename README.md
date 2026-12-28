# Digital Clock

A digital clock app for macOS, implemented in SwiftUI with the
Swift Package Manager, so it can be built without an Xcode project.

## Requirements

- macOS 14 or later
- Swift 6.0 or later Swift toolchain

## Usage

### Launching

```sh
swift run
```

### Creating a `.app` bundle

```sh
scripts/build-app.sh
open "build/Digital Clock.app"
```

Copy the generated `build/Digital Clock.app` to the Applications
folder (or elsewhere) to use it.

### Creating a signed disk image

`scripts/release.sh` signs the app with a Developer ID Application
certificate, packs it into `build/DigitalClock-<version>.dmg`, and
notarizes and staples the disk image. Store notary credentials once with:

```sh
xcrun notarytool store-credentials notary \
    --apple-id <Apple ID> --team-id <Team ID>
```

Set `SIGN_ID` to choose the identity, `NOTARY_PROFILE` for another
keychain profile, or `SKIP_NOTARIZE=1` to sign only.

## Features

Menus and settings follow the macOS language preference. The app supports
English and Japanese, with English as the fallback.

- 24-hour / 12-hour (AM/PM) display toggle
- Seconds and milliseconds display
- Independent date and weekday display using the system locale
- Analog clock display (Canvas drawing; the second hand moves smoothly)
- 7 color themes (Midnight, Paper, Ocean, Sunset, Forest, Sakura,
  Monochrome)
- 4 font sizes (Small, Medium, Large, Extra Large)
- Secondary time zones (UTC, Los Angeles, New York, London, Seoul,
  Sydney)
- Always on top for the main clock window across all desktops and
  fullscreen spaces
- Blinking colon

Settings are saved in `UserDefaults` and kept on the next launch.

## Controls

- Toolbar: time format, seconds, analog clock, theme, and size toggles
- Right-click the clock: context menu for display items, themes, etc.
- `⌘,` : open Settings
- `⌥⌘T` : toggle Always on Top

## Layout

| File | Contents |
| --- | --- |
| `Package.swift` | Swift Package definition |
| `Sources/DigitalClock/DigitalClockApp.swift` | App entry point, Always on Top handling |
| `Sources/DigitalClock/ContentView.swift` | Main digital clock display |
| `Sources/DigitalClock/AnalogClockView.swift` | Analog clock |
| `Sources/DigitalClock/SettingsView.swift` | Settings screen |
| `Sources/DigitalClock/Theme.swift` | Theme, size, and secondary time zone definitions |
| `Sources/DigitalClock/ClockFormatting.swift` | Date and time formatting |
| `Assets/AppIcon.svg` | App / About panel icon (converted to `.icns` by `build_app.sh`) |
| `build_app.sh` | Script that bundles a release build into a `.app` |

## Tests

Run `swift test` on macOS to check localized dates, menu translations,
and main window behavior.

## License

Digital Clock is licensed under the [MIT License](LICENSE).
