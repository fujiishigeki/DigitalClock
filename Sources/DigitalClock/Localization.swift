import Foundation

enum Localization {
    // The app embeds the tables directly. SwiftPM uses a resource bundle.
    static let bundle: Bundle = Bundle.main.bundleURL.pathExtension == "app"
        ? .main : .module

    static func text(_ key: String) -> String {
        bundle.localizedString(forKey: key, value: nil, table: nil)
    }
}
