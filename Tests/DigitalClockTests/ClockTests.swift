import SwiftUI
import AppKit
import Testing
@testable import DigitalClock

@Test func localizedDate() {
    let date = Date(timeIntervalSince1970: 43200)
    for id in ["ja_JP", "en_US"] {
        let locale = Locale(identifier: id)
        func label(_ day: Bool, _ weekday: Bool) -> String {
            ClockFormatting.dateString(
                for: date, showDate: day, showWeekday: weekday, locale: locale
            )
        }
        let weekday = label(false, true)
        #expect(weekday == date.formatted(
            Date.FormatStyle(locale: locale).weekday(.wide)
        ))
        #expect(label(true, false).contains("1970"))
        #expect(!label(true, false).contains(weekday))
        #expect(label(true, true).components(separatedBy: weekday).count == 2)
        #expect(label(false, false).isEmpty)
        if id == "ja_JP" {
            #expect(weekday.contains("曜日"))
        }
    }
}

@MainActor
@Test func onlyClockFloats() {
    _ = NSApplication.shared
    let clock = NSWindow()
    let settings = NSWindow()
    let probe = ClockWindowLevel.WindowProbe()
    probe.floating = true
    clock.contentView = probe
    #expect(clock.level == .floating)
    #expect(clock.collectionBehavior.contains(.canJoinAllSpaces))
    #expect(settings.level == .normal)
    probe.floating = false
    #expect(clock.level == .normal)
    #expect(!clock.collectionBehavior.contains(.canJoinAllSpaces))
}

@Test func menuTranslations() throws {
    func table(_ language: String) throws -> [String: String] {
        let url = try #require(Localization.bundle.url(
            forResource: "Localizable",
            withExtension: "strings",
            subdirectory: nil,
            localization: language
        ))
        return try PropertyListDecoder().decode(
            [String: String].self, from: Data(contentsOf: url)
        )
    }

    let english = try table("en")
    let japanese = try table("ja")
    #expect(english.keys == japanese.keys)
    #expect(english["Settings…"] == "Settings…")
    #expect(japanese["Settings…"] == "設定…")
    #expect(japanese["Always on Top"] == "常に手前に表示")
    for key in ClockTheme.all.map(\.name)
        + ClockSize.allCases.map(\.label)
        + SecondaryZone.allCases.map(\.label) {
        #expect(japanese[key] != nil)
    }
}

@MainActor
@Test func millisecondsFitWindow() throws {
    for size in ClockSize.allCases {
        for hour24 in [true, false] {
            let row = ClockTimeRow(
                date: Date(timeIntervalSince1970: 45296.789),
                hour24: hour24,
                showSeconds: true,
                showMilliseconds: true,
                blinkColon: false,
                fontSize: size.fontSize,
                theme: ClockTheme.all[0]
            )
            let renderer = ImageRenderer(content: row)
            for width: CGFloat in [420 - 64, 560 - 64] {
                renderer.proposedSize = ProposedViewSize(
                    width: width, height: nil
                )
                let image = try #require(renderer.cgImage)
                #expect(image.width <= Int(width))
            }
        }
    }
}
