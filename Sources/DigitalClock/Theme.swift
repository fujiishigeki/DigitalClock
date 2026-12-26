import SwiftUI

/// Color theme for the digital clock.
struct ClockTheme: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let background: Color
    let primary: Color
    let secondary: Color
    let accent: Color

    static let all: [ClockTheme] = [
        ClockTheme(
            id: "midnight",
            name: "Midnight",
            background: Color(red: 0.05, green: 0.06, blue: 0.10),
            primary: Color(white: 0.95),
            secondary: Color(white: 0.62),
            accent: Color(red: 0.35, green: 0.75, blue: 1.0)
        ),
        ClockTheme(
            id: "paper",
            name: "Paper",
            background: Color(red: 0.97, green: 0.96, blue: 0.93),
            primary: Color(red: 0.12, green: 0.12, blue: 0.14),
            secondary: Color(red: 0.45, green: 0.45, blue: 0.48),
            accent: Color(red: 0.85, green: 0.35, blue: 0.20)
        ),
        ClockTheme(
            id: "ocean",
            name: "Ocean",
            background: Color(red: 0.03, green: 0.18, blue: 0.26),
            primary: Color(white: 0.96),
            secondary: Color(red: 0.62, green: 0.82, blue: 0.92),
            accent: Color(red: 0.25, green: 0.85, blue: 0.80)
        ),
        ClockTheme(
            id: "sunset",
            name: "Sunset",
            background: Color(red: 0.24, green: 0.10, blue: 0.16),
            primary: Color(white: 0.97),
            secondary: Color(red: 0.92, green: 0.72, blue: 0.62),
            accent: Color(red: 1.0, green: 0.62, blue: 0.28)
        ),
        ClockTheme(
            id: "forest",
            name: "Forest",
            background: Color(red: 0.07, green: 0.16, blue: 0.10),
            primary: Color(white: 0.96),
            secondary: Color(red: 0.70, green: 0.84, blue: 0.70),
            accent: Color(red: 0.55, green: 0.90, blue: 0.45)
        ),
        ClockTheme(
            id: "sakura",
            name: "Sakura",
            background: Color(red: 0.16, green: 0.07, blue: 0.11),
            primary: Color(white: 0.97),
            secondary: Color(red: 0.92, green: 0.72, blue: 0.80),
            accent: Color(red: 1.0, green: 0.55, blue: 0.70)
        ),
        ClockTheme(
            id: "mono",
            name: "Monochrome",
            background: Color(white: 0.08),
            primary: Color(white: 0.96),
            secondary: Color(white: 0.60),
            accent: Color(white: 0.96)
        )
    ]

    static func theme(id: String) -> ClockTheme {
        all.first { $0.id == id } ?? all[0]
    }
}

/// Font size presets.
enum ClockSize: String, CaseIterable, Identifiable, Sendable {
    case compact = "compact"
    case standard = "standard"
    case large = "large"
    case huge = "huge"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .compact: "Small"
        case .standard: "Medium"
        case .large: "Large"
        case .huge: "Extra Large"
        }
    }

    var fontSize: CGFloat {
        switch self {
        case .compact: 56
        case .standard: 88
        case .large: 132
        case .huge: 188
        }
    }

    var analogSize: CGFloat {
        switch self {
        case .compact: 96
        case .standard: 128
        case .large: 160
        case .huge: 200
        }
    }
}

/// Time zones shown as secondary clocks.
enum SecondaryZone: String, CaseIterable, Identifiable, Sendable {
    case none = "none"
    case utc = "UTC"
    case losAngeles = "America/Los_Angeles"
    case newYork = "America/New_York"
    case london = "Europe/London"
    case seoul = "Asia/Seoul"
    case sydney = "Australia/Sydney"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .none: "None"
        case .utc: "UTC"
        case .losAngeles: "Los Angeles"
        case .newYork: "New York"
        case .london: "London"
        case .seoul: "Seoul"
        case .sydney: "Sydney"
        }
    }

    var timeZone: TimeZone? {
        TimeZone(identifier: rawValue)
    }
}
