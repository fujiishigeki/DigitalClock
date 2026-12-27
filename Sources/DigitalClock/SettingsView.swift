import SwiftUI

struct SettingsView: View {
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

    var body: some View {
        Form {
            Section(Localization.text("Display")) {
                Picker(Localization.text("Time Format"), selection: $hour24) {
                    Text(Localization.text("24-hour")).tag(true)
                    Text(Localization.text("12-hour (AM/PM)")).tag(false)
                }
                Toggle(Localization.text("Show Seconds"), isOn: $showSeconds)
                Toggle(
                    Localization.text("Show Milliseconds"),
                    isOn: $showMilliseconds
                )
                Toggle(Localization.text("Show Date"), isOn: $showDate)
                Toggle(Localization.text("Show Weekday"), isOn: $showWeekday)
                Toggle(
                    Localization.text("Show Analog Clock"),
                    isOn: $showAnalog
                )
                Toggle(Localization.text("Blink Colon"), isOn: $blinkColon)
            }

            Section(Localization.text("Appearance")) {
                Picker(Localization.text("Theme"), selection: $themeID) {
                    ForEach(ClockTheme.all) { t in
                        Text(Localization.text(t.name)).tag(t.id)
                    }
                }
                Picker(
                    Localization.text("Font Size"),
                    selection: $clockSizeRaw
                ) {
                    ForEach(ClockSize.allCases) { s in
                        Text(Localization.text(s.label)).tag(s.rawValue)
                    }
                }
                Picker(
                    Localization.text("Secondary Time Zone"),
                    selection: $secondaryZoneRaw
                ) {
                    ForEach(SecondaryZone.allCases) { z in
                        Text(Localization.text(z.label)).tag(z.rawValue)
                    }
                }
            }

            Section(Localization.text("Window")) {
                Toggle(Localization.text("Always on Top"), isOn: $alwaysOnTop)
                Text(Localization.text(
                    "When on, the clock stays in front of other windows."
                ))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 420, height: 480)
    }
}
