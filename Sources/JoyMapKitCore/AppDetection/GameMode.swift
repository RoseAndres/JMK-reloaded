import Foundation

/// Settings for pausing all mapping while a game is the frontmost app, so the controller works
/// as a plain gamepad there instead of also sending keys and mouse movement.
///
/// In `config.json`:
/// ```json
/// "game_mode": {
///   "enabled": true,
///   "detect_steam_games": true,
///   "game_folders": ["/Users/Shared/Epic Games"],
///   "extra_games": ["com.example.game"],
///   "not_games": ["com.apple.Chess"]
/// }
/// ```
/// Every field is optional.
public struct GameModeConfig: Codable, Equatable {
    /// Pause mapping while a game is focused. Default true.
    public var enabled: Bool
    /// Bundle IDs always treated as games, for games that don't declare the games category.
    public var extraGames: [String]
    /// Bundle IDs never treated as games, even if they declare the games category.
    public var notGames: [String]
    /// Treat apps installed in a Steam library (`…/steamapps/common/…`) as games. Default true.
    public var detectSteamGames: Bool
    /// Folders whose apps are all games, for other launchers. `~` is expanded.
    public var gameFolders: [String]

    public init(
        enabled: Bool = true,
        extraGames: [String] = [],
        notGames: [String] = [],
        detectSteamGames: Bool = true,
        gameFolders: [String] = []
    ) {
        self.enabled = enabled
        self.extraGames = extraGames
        self.notGames = notGames
        self.detectSteamGames = detectSteamGames
        self.gameFolders = gameFolders
    }

    private enum CodingKeys: String, CodingKey {
        case enabled, extraGames, notGames, detectSteamGames, gameFolders
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? true
        extraGames = try container.decodeIfPresent([String].self, forKey: .extraGames) ?? []
        notGames = try container.decodeIfPresent([String].self, forKey: .notGames) ?? []
        detectSteamGames = try container.decodeIfPresent(Bool.self, forKey: .detectSteamGames) ?? true
        gameFolders = try container.decodeIfPresent([String].self, forKey: .gameFolders) ?? []
    }

    /// Whether mapping should pause for this app.
    public func isGame(_ app: AppIdentifier) -> Bool {
        guard enabled else { return false }
        if notGames.contains(app.bundleID) { return false }
        if extraGames.contains(app.bundleID) { return true }
        if let path = app.bundlePath {
            if detectSteamGames, GameDetector.isInSteamLibrary(path) { return true }
            if gameFolders.contains(where: { GameDetector.path(path, isInside: $0) }) { return true }
        }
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

    /// True for apps installed in a Steam library folder. Steam puts every game under
    /// `<library>/steamapps/common/`, including libraries on other drives, and many Mac ports
    /// don't declare a category or a meaningful bundle ID.
    public static func isInSteamLibrary(_ bundlePath: String) -> Bool {
        bundlePath.lowercased().contains("/steamapps/common/")
    }

    /// True if `path` is inside `folder` (after expanding `~`), not merely sharing a prefix.
    public static func path(_ path: String, isInside folder: String) -> Bool {
        let base = URL(fileURLWithPath: (folder as NSString).expandingTildeInPath).standardizedFileURL.path
        guard !base.isEmpty, base != "/" else { return false }
        let target = URL(fileURLWithPath: path).standardizedFileURL.path
        return target.hasPrefix(base.hasSuffix("/") ? base : base + "/")
    }

    /// The outermost `.app` bundle containing `executable`, such as `…/Game.app` for
    /// `…/Game.app/Contents/Resources/Game`.
    public static func appBundleURL(containing executable: URL) -> URL? {
        var url = URL(fileURLWithPath: "/")
        for component in executable.standardizedFileURL.pathComponents.dropFirst() {
            url.appendPathComponent(component)
            if component.lowercased().hasSuffix(".app") { return url }
        }
        return nil
    }

    /// The `LSApplicationCategoryType` of the app bundle at `url`, if it declares one.
    public static func category(ofAppAt url: URL?) -> String? {
        guard let url, let bundle = Bundle(url: url) else { return nil }
        return bundle.object(forInfoDictionaryKey: "LSApplicationCategoryType") as? String
    }
}

/// Tracks whether mapping is paused for a focused game.
public struct GamePauseState: Equatable {
    public enum Change: Equatable {
        case paused(AppIdentifier)
        case resumed
        case unchanged
    }

    public private(set) var pausedFor: AppIdentifier?

    public init(pausedFor: AppIdentifier? = nil) {
        self.pausedFor = pausedFor
    }

    /// Updates the state for a newly focused app.
    ///
    /// A game pauses mapping. A regular app resumes it. A background app (a menu bar app, helper
    /// or overlay, such as a window manager or a launcher's helper) leaves the state as it is, since
    /// those often take focus for a moment while a game is in front.
    public mutating func update(for app: AppIdentifier, config: GameModeConfig) -> Change {
        if config.isGame(app) {
            guard pausedFor != app else { return .unchanged }
            pausedFor = app
            return .paused(app)
        }
        guard pausedFor != nil, app.isBackgroundApp != true else { return .unchanged }
        pausedFor = nil
        return .resumed
    }
}
