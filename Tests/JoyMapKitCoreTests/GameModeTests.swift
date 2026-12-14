import XCTest
@testable import JoyMapKitCore

final class GameModeTests: XCTestCase {
    private func app(_ bundleID: String, category: String?) -> AppIdentifier {
        AppIdentifier(bundleID: bundleID, displayName: bundleID, category: category)
    }

    // MARK: - Category detection

    func testGameCategoriesAreDetected() {
        for category in [
            "public.app-category.games",
            "public.app-category.action-games",
            "public.app-category.role-playing-games",
            "public.app-category.puzzle-games",
            "PUBLIC.APP-CATEGORY.CARD-GAMES",
        ] {
            XCTAssertTrue(GameDetector.isGameCategory(category), category)
        }
    }

    func testOtherCategoriesAreNotGames() {
        for category in [nil, "", "public.app-category.developer-tools", "public.app-category.entertainment",
                         "public.app-category.music", "com.example.mini-games"] {
            XCTAssertFalse(GameDetector.isGameCategory(category), String(describing: category))
        }
    }

    func testReadsCategoryFromAnAppBundle() throws {
        let bundle = FileManager.default.temporaryDirectory.appendingPathComponent("GameMode-\(UUID().uuidString).app")
        let contents = bundle.appendingPathComponent("Contents")
        try FileManager.default.createDirectory(at: contents, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: bundle) }
        let plist: [String: Any] = [
            "CFBundleIdentifier": "com.example.game",
            "LSApplicationCategoryType": "public.app-category.racing-games",
        ]
        try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
            .write(to: contents.appendingPathComponent("Info.plist"))
        XCTAssertEqual(GameDetector.category(ofAppAt: bundle), "public.app-category.racing-games")
        XCTAssertNil(GameDetector.category(ofAppAt: nil))
    }

    // MARK: - Config rules

    func testConfigRules() {
        let config = GameModeConfig(extraGames: ["com.example.port"], notGames: ["com.apple.Chess"])
        XCTAssertTrue(config.isGame(app("com.example.rpg", category: "public.app-category.role-playing-games")))
        XCTAssertTrue(config.isGame(app("com.example.port", category: nil)), "extra_games without a category")
        XCTAssertFalse(config.isGame(app("com.apple.Chess", category: "public.app-category.board-games")), "not_games wins")
        XCTAssertFalse(config.isGame(app("com.apple.Safari", category: "public.app-category.productivity")))
    }

    func testDisabledNeverPauses() {
        let config = GameModeConfig(enabled: false, extraGames: ["com.example.port"])
        XCTAssertFalse(config.isGame(app("com.example.port", category: "public.app-category.games")))
    }

    // MARK: - Install location

    private func app(_ bundleID: String, at path: String, category: String? = nil) -> AppIdentifier {
        AppIdentifier(bundleID: bundleID, displayName: bundleID, category: category, bundlePath: path)
    }

    func testSteamGamesAreDetectedByLocation() {
        let config = GameModeConfig()
        // A real port with no category and a bare bundle ID.
        XCTAssertTrue(config.isGame(app("Carrion",
            at: "/Users/me/Library/Application Support/Steam/steamapps/common/Carrion/Carrion.app")))
        XCTAssertTrue(config.isGame(app("com.example.game",
            at: "/Volumes/Games/SteamLibrary/steamapps/common/Some Game/Game.app")), "library on another drive")
        XCTAssertFalse(config.isGame(app("com.valvesoftware.steam", at: "/Applications/Steam.app")),
                       "the Steam client itself isn't a game")
    }

    func testSteamDetectionCanBeTurnedOffAndOverridden() {
        let path = "/Users/me/Library/Application Support/Steam/steamapps/common/Tool/Tool.app"
        XCTAssertFalse(GameModeConfig(detectSteamGames: false).isGame(app("com.example.tool", at: path)))
        XCTAssertFalse(GameModeConfig(notGames: ["com.example.tool"]).isGame(app("com.example.tool", at: path)))
    }

    func testGameFolders() {
        let config = GameModeConfig(gameFolders: ["/Users/Shared/Epic Games", "~/Games/"])
        let home = NSHomeDirectory()
        XCTAssertTrue(config.isGame(app("a", at: "/Users/Shared/Epic Games/Fortnite/Fortnite.app")))
        XCTAssertTrue(config.isGame(app("b", at: home + "/Games/GOG/Game.app")), "~ is expanded")
        XCTAssertFalse(config.isGame(app("c", at: "/Users/Shared/Epic Games Launcher.app")), "prefix of a name isn't inside")
        XCTAssertFalse(GameModeConfig(gameFolders: ["/"]).isGame(app("d", at: "/Applications/Safari.app")),
                       "the root folder is ignored")
    }

    // MARK: - Bundle from executable

    func testFindsTheAppBundleFromAnExecutableOutsideContentsMacOS() {
        // Carrion's executable is in Contents/Resources, so macOS reports no bundle for it.
        let exe = URL(fileURLWithPath: "/Users/me/Library/Application Support/Steam/steamapps/common/Carrion/Carrion.app/Contents/Resources/Carrion")
        XCTAssertEqual(GameDetector.appBundleURL(containing: exe)?.path,
                       "/Users/me/Library/Application Support/Steam/steamapps/common/Carrion/Carrion.app")
        XCTAssertNil(GameDetector.appBundleURL(containing: URL(fileURLWithPath: "/usr/local/bin/tool")))
    }

    // MARK: - Pause state

    private let carrion = AppIdentifier(
        bundleID: "Carrion", displayName: "Carrion",
        bundlePath: "/Users/me/Library/Application Support/Steam/steamapps/common/Carrion/Carrion.app",
        isBackgroundApp: false)
    private let omniWM = AppIdentifier(bundleID: "com.barut.OmniWM", displayName: "OmniWM",
                                       bundlePath: "/Applications/OmniWM.app", isBackgroundApp: true)
    private let steamHelper = AppIdentifier(
        bundleID: "com.valvesoftware.steam.helper", displayName: "Steam Helper",
        bundlePath: "/Users/me/Library/Application Support/Steam/Steam.AppBundle/Steam/Contents/Frameworks/Steam Helper.app",
        isBackgroundApp: true)
    private let claude = AppIdentifier(bundleID: "com.anthropic.claudefordesktop", displayName: "Claude",
                                       bundlePath: "/Applications/Claude.app", isBackgroundApp: false)

    func testBackgroundAppsDontEndTheGamePause() {
        var state = GamePauseState()
        let config = GameModeConfig()
        XCTAssertEqual(state.update(for: carrion, config: config), .paused(carrion))
        // Focus blips recorded while playing Carrion.
        XCTAssertEqual(state.update(for: omniWM, config: config), .unchanged)
        XCTAssertEqual(state.update(for: steamHelper, config: config), .unchanged)
        XCTAssertEqual(state.update(for: carrion, config: config), .unchanged, "back in the game")
        XCTAssertEqual(state.pausedFor, carrion)
        XCTAssertEqual(state.update(for: claude, config: config), .resumed, "a regular app ends the pause")
        XCTAssertNil(state.pausedFor)
    }

    func testBackgroundAppsDontPauseOrResumeOnTheirOwn() {
        var state = GamePauseState()
        XCTAssertEqual(state.update(for: omniWM, config: GameModeConfig()), .unchanged)
        XCTAssertNil(state.pausedFor)
    }

    func testSwitchingBetweenGamesStaysPaused() {
        var state = GamePauseState()
        let chess = AppIdentifier(bundleID: "com.apple.Chess", displayName: "Chess",
                                  category: "public.app-category.board-games", isBackgroundApp: false)
        _ = state.update(for: carrion, config: GameModeConfig())
        XCTAssertEqual(state.update(for: chess, config: GameModeConfig()), .paused(chess))
    }

    // MARK: - Config files

    private func decodeConfig(_ json: String) throws -> GlobalConfig {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(GlobalConfig.self, from: Data(json.utf8))
    }

    func testGameModeIsOnByDefault() throws {
        XCTAssertEqual(GlobalConfig().gameMode, GameModeConfig(enabled: true))
        let olderConfig = """
        {"version": 1, "general": {"log_level": "info", "launch_at_login": false,
          "show_notifications_on_profile_switch": true, "show_notifications_on_controller_connect": true},
         "input": {"chord_window_ms": 50, "background_monitoring": true, "poll_rate_hz": 120},
         "mouse": {"global_sensitivity": 1.0, "max_speed": 1500, "acceleration_enabled": true, "natural_scrolling": false},
         "profiles": {"default_profile": "default"}}
        """
        XCTAssertEqual(try decodeConfig(olderConfig).gameMode, GameModeConfig())
    }

    func testConfigWithOnlyGameModeLoads() throws {
        let config = try decodeConfig(#"{"game_mode": {"extra_games": ["com.example.port"], "not_games": ["com.apple.Chess"]}}"#)
        XCTAssertTrue(config.gameMode.detectSteamGames, "Steam detection is on unless turned off")
        let steamOff = try decodeConfig(#"{"game_mode": {"detect_steam_games": false, "game_folders": ["~/Games"]}}"#)
        XCTAssertFalse(steamOff.gameMode.detectSteamGames)
        XCTAssertEqual(steamOff.gameMode.gameFolders, ["~/Games"])
        XCTAssertEqual(config.gameMode, GameModeConfig(enabled: true, extraGames: ["com.example.port"], notGames: ["com.apple.Chess"]))
        XCTAssertEqual(config.profiles.defaultProfile, "default", "missing sections use defaults")
        XCTAssertEqual(config.input.pollRateHz, 120)
    }

    func testGameModeRoundTripsThroughConfigManager() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("GameModeConfig-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let manager = ConfigManager(configDirectory: dir)
        var config = GlobalConfig()
        config.gameMode = GameModeConfig(enabled: false, extraGames: ["a"], notGames: ["b"])
        try manager.save(config)
        let text = try String(contentsOf: manager.configFileURL, encoding: .utf8)
        XCTAssertTrue(text.contains("\"game_mode\""), text)
        XCTAssertTrue(text.contains("\"extra_games\""), text)
        XCTAssertEqual(try manager.load(), config)
    }

    func testAppIdentifierWithoutCategoryStillDecodes() throws {
        let decoded = try JSONDecoder().decode(AppIdentifier.self, from: Data(#"{"bundleID":"x","displayName":"X"}"#.utf8))
        XCTAssertNil(decoded.category)
    }
}
