import SwiftUI
import AppKit

struct ContentView: View {
    @AppStorage("hour24") private var hour24: Bool = true
    @AppStorage("showSeconds") private var showSeconds: Bool = true
    @AppStorage("showMilliseconds") private var showMilliseconds: Bool = false
    @AppStorage("showDate") private var showDate: Bool = true
    @AppStorage("showWeekday") private var showWeekday: Bool = true
    @AppStorage("showAnalog") private var showAnalog: Bool = false
    @AppStorage("blinkColon") private var blinkColon: Bool = false
    @AppStorage("themeID") private var themeID: String = "midnight"
    @AppStorage("clockSize")
    private var clockSizeRaw: String = ClockSize.standard.rawValue
    @AppStorage("secondaryZone")
    private var secondaryZoneRaw: String = SecondaryZone.none.rawValue
    @AppStorage("alwaysOnTop") private var alwaysOnTop: Bool = false

    private var theme: ClockTheme { ClockTheme.theme(id: themeID) }
    private var clockSize: ClockSize {
        ClockSize(rawValue: clockSizeRaw) ?? .standard
    }
    private var secondaryZone: SecondaryZone {
        SecondaryZone(rawValue: secondaryZoneRaw) ?? .none
    }

    var body: some View {
        let interval: TimeInterval = showMilliseconds ? 0.01 : 0.1
        TimelineView(.periodic(from: Date(), by: interval)) { context in
            clockBody(now: context.date)
        }
        .background(theme.background)
        .background(ClockWindowLevel(floating: alwaysOnTop))
        .preferredColorScheme(themeID == "paper" ? .light : .dark)
    }

    @ViewBuilder
    private func clockBody(now: Date) -> some View {
        VStack(spacing: 14) {
            if showAnalog {
                AnalogClockView(
                    date: now, theme: theme, size: clockSize.analogSize
                )
            }

            ClockTimeRow(
                date: now,
                hour24: hour24,
                showSeconds: showSeconds,
                showMilliseconds: showMilliseconds,
                blinkColon: blinkColon,
                fontSize: clockSize.fontSize,
                theme: theme
            )

            if showDate || showWeekday {
                Text(ClockFormatting.dateString(
                    for: now,
                    showDate: showDate,
                    showWeekday: showWeekday
                ))
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(theme.secondary)
            }

            if let tz = secondaryZone.timeZone {
                HStack(spacing: 8) {
                    Text(Localization.text(secondaryZone.label))
                        .font(.system(
                            size: 15, weight: .semibold, design: .rounded
                        ))
                        .foregroundStyle(theme.accent)
                    Text(ClockFormatting.hhmm(for: now, timeZone: tz))
                        .font(.system(
                            size: 20, weight: .bold, design: .rounded
                        ))
                        .monospacedDigit()
                        .foregroundStyle(theme.primary)
                }
            }
        }
        .padding(32)
        .frame(minWidth: 420)
        .background(theme.background)
        .contextMenu {
            Button(Localization.text(
                hour24 ? "Switch to 12-hour" : "Switch to 24-hour"
            )) {
                hour24.toggle()
            }
            Divider()
            Toggle(Localization.text("Show Seconds"), isOn: $showSeconds)
            Toggle(
                Localization.text("Show Milliseconds"),
                isOn: $showMilliseconds
            )
            Toggle(Localization.text("Show Date"), isOn: $showDate)
            Toggle(Localization.text("Show Weekday"), isOn: $showWeekday)
            Toggle(Localization.text("Show Analog Clock"), isOn: $showAnalog)
            Toggle(Localization.text("Blink Colon"), isOn: $blinkColon)
            Divider()
            Toggle(Localization.text("Always on Top"), isOn: $alwaysOnTop)
        }
        .toolbar {
            ToolbarItemGroup {
                Picker(Localization.text("Time Format"), selection: $hour24) {
                    Text(Localization.text("24-hour")).tag(true)
                    Text(Localization.text("12-hour")).tag(false)
                }
                .pickerStyle(.segmented)

                Toggle(Localization.text("Seconds"), isOn: $showSeconds)
                    .toggleStyle(.button)

                Toggle(Localization.text("Analog"), isOn: $showAnalog)
                    .toggleStyle(.button)

                Picker(Localization.text("Theme"), selection: $themeID) {
                    ForEach(ClockTheme.all) { t in
                        Text(Localization.text(t.name)).tag(t.id)
                    }
                }

                Picker(Localization.text("Size"), selection: $clockSizeRaw) {
                    ForEach(ClockSize.allCases) { s in
                        Text(Localization.text(s.label)).tag(s.rawValue)
                    }
                }
                .pickerStyle(.segmented)

                Button(Localization.text("Settings…")) {
                    NSApp.sendAction(
                        Selector(("showSettingsWindow:")), to: nil, from: nil
                    )
                }
                .keyboardShortcut(",")
            }
        }
    }
}

struct ClockTimeRow: View {
    let date: Date
    let hour24: Bool
    let showSeconds: Bool
    let showMilliseconds: Bool
    let blinkColon: Bool
    let fontSize: CGFloat
    let theme: ClockTheme

    var body: some View {
        // Scale the whole line together so no individual field truncates.
        Text(time)
            .font(.system(size: fontSize, weight: .bold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(theme.primary)
            .lineLimit(1)
            .minimumScaleFactor(0.2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var time: AttributedString {
        let parts = ClockFormatting.timeParts(for: date, hour24: hour24)
        var result = AttributedString()
        if let ampm = parts.ampm {
            result = AttributedString(ampm + " ")
            result.font = .system(
                size: fontSize * 0.28, weight: .semibold, design: .rounded
            )
            result.foregroundColor = theme.secondary
        }

        var colon = AttributedString(":")
        if blinkColon && (Int(parts.second) ?? 0) % 2 != 0 {
            colon.foregroundColor = theme.primary.opacity(0.15)
        }
        result += AttributedString(parts.hour)
        result += colon
        result += AttributedString(parts.minute)
        if showSeconds {
            result += colon
            result += AttributedString(parts.second)
        }
        if showMilliseconds {
            let value = ClockFormatting.milliseconds(for: date)
            var fraction = AttributedString(String(format: ".%03d", value))
            fraction.font = .system(
                size: fontSize * 0.45, weight: .bold, design: .rounded
            ).monospacedDigit()
            fraction.foregroundColor = theme.accent
            result += fraction
        }
        return result
    }
}
