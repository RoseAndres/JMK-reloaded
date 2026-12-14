import Foundation

/// Settings for pausing all mapping while a game is the frontmost app, so the controller works
/// as a plain gamepad there instead of also sending keys and mouse movement.
///
/// In `config.json`:
/// ```json
/// "game_mode": { "enabled": true, "extra_games": ["com.example.game"], "not_games": ["com.apple.Chess"] }
/// ```
/// Every field is optional.
public struct GameModeConfig: Codable, Equatable {
    /// Pause mapping while a game is focused. Default true.
    public var enabled: Bool
    /// Bundle IDs always treated as games, for games that don't declare the games category.
    public var extraGames: [String]
    /// Bundle IDs never treated as games, even if they declare the games category.
    public var notGames: [String]

    public init(enabled: Bool = true, extraGames: [String] = [], notGames: [String] = []) {
        self.enabled = enabled
        self.extraGames = extraGames
        self.notGames = notGames
    }

    private enum CodingKeys: String, CodingKey {
        case enabled, extraGames, notGames
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? true
        extraGames = try container.decodeIfPresent([String].self, forKey: .extraGames) ?? []
        notGames = try container.decodeIfPresent([String].self, forKey: .notGames) ?? []
    }

    /// Whether mapping should pause for this app.
    public func isGame(_ app: AppIdentifier) -> Bool {
        guard enabled else { return false }
        if notGames.contains(app.bundleID) { return false }
        if extraGames.contains(app.bundleID) { return true }
        return GameDetector.isGameCategory(app.category)
    }
}

/// Reads the App Store category apps declare in their Info.plist (`LSApplicationCategoryType`).
public enum GameDetector {
    /// True for `public.app-category.games` and its subcategories, such as
    /// `public.app-category.action-games` or `public.app-category.puzzle-games`.
    public static func isGameCategory(_ category: String?) -> Bool {
        guard let category = category?.lowercased(), category.hasPrefix("public.app-category.") else { return false }
        return category == "public.app-category.games" || category.hasSuffix("-games")
    }

    /// The `LSApplicationCategoryType` of the app bundle at `url`, if it declares one.
    public static func category(ofAppAt url: URL?) -> String? {
        guard let url, let bundle = Bundle(url: url) else { return nil }
        return bundle.object(forInfoDictionaryKey: "LSApplicationCategoryType") as? String
    }
}
