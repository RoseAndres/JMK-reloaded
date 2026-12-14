import Foundation

/// Identifies a running application by its bundle ID and display name.
public struct AppIdentifier: Equatable, Codable, CustomStringConvertible {
    public let bundleID: String
    public let displayName: String
    /// The app's declared `LSApplicationCategoryType`, such as `public.app-category.games`.
    public let category: String?

    public init(bundleID: String, displayName: String, category: String? = nil) {
        self.bundleID = bundleID
        self.displayName = displayName
        self.category = category
    }

    public var description: String { "\(displayName) (\(bundleID))" }
}
