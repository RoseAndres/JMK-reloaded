import Foundation

/// Identifies a running application by its bundle ID and display name.
public struct AppIdentifier: Equatable, Codable, CustomStringConvertible {
    public let bundleID: String
    public let displayName: String
    /// The app's declared `LSApplicationCategoryType`, such as `public.app-category.games`.
    public let category: String?
    /// Where the app bundle is installed, such as `/Applications/Safari.app`.
    public let bundlePath: String?
    /// True for apps without a Dock icon (menu bar apps, helpers, overlays), whose brief
    /// activations shouldn't end a game pause.
    public let isBackgroundApp: Bool?

    public init(
        bundleID: String,
        displayName: String,
        category: String? = nil,
        bundlePath: String? = nil,
        isBackgroundApp: Bool? = nil
    ) {
        self.bundleID = bundleID
        self.displayName = displayName
        self.category = category
        self.bundlePath = bundlePath
        self.isBackgroundApp = isBackgroundApp
    }

    public var description: String { "\(displayName) (\(bundleID))" }
}
