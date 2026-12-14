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
