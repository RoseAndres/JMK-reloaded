import XCTest
@testable import JoyMapKitCore

final class ConfigDirectoryWatcherTests: XCTestCase {
    private var root: URL!
    private var profiles: URL { root.appendingPathComponent("profiles") }

    override func setUpWithError() throws {
        try super.setUpWithError()
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("joymapkit-watcher-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: profiles, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: root)
        try super.tearDownWithError()
    }

    private func write(_ text: String, to name: String) throws {
        try Data(text.utf8).write(to: profiles.appendingPathComponent(name))
    }

    // MARK: - Fingerprint

    func testFingerprintCoversJSONFilesInSubfolders() throws {
        try write("{}", to: "a.json")
        try write("notes", to: "readme.txt")
        try write("{}", to: ".hidden.json")
        try Data("{}".utf8).write(to: root.appendingPathComponent("config.json"))
        XCTAssertEqual(Set(ConfigDirectoryWatcher.fingerprint(of: root).keys), ["profiles/a.json", "config.json"])
    }

    // MARK: - Change detection

    func testReportsContentChangesOnly() throws {
        try write(#"{"v":1}"#, to: "a.json")
        var changes = 0
        let watcher = ConfigDirectoryWatcher(directory: root) { changes += 1 }

        watcher.handleEvents()
        XCTAssertEqual(changes, 0, "nothing changed yet")

        try write(#"{"v":1}"#, to: "a.json")
        watcher.handleEvents()
        XCTAssertEqual(changes, 0, "an identical rewrite is ignored")

        try write(#"{"v":2}"#, to: "a.json")
        watcher.handleEvents()
        XCTAssertEqual(changes, 1, "an edit is reported")

        try write("{}", to: "b.json")
        watcher.handleEvents()
        XCTAssertEqual(changes, 2, "a new profile is reported")

        try FileManager.default.removeItem(at: profiles.appendingPathComponent("b.json"))
        watcher.handleEvents()
        XCTAssertEqual(changes, 3, "a deleted profile is reported")
    }

    func testFileSystemEventsTriggerAReload() throws {
        try write(#"{"v":1}"#, to: "a.json")
        let changed = expectation(description: "change reported")
        changed.assertForOverFulfill = false
        let watcher = ConfigDirectoryWatcher(directory: root, latency: 0.1) { changed.fulfill() }
        XCTAssertTrue(watcher.start())
        defer { watcher.stop() }

        // In-place write, as editors and scripts that don't save atomically do.
        let handle = try FileHandle(forWritingTo: profiles.appendingPathComponent("a.json"))
        try handle.truncate(atOffset: 0)
        try handle.write(contentsOf: Data(#"{"v":2}"#.utf8))
        try handle.close()

        wait(for: [changed], timeout: 5)
    }

    func testStopEndsReporting() throws {
        let changed = expectation(description: "no change reported after stop")
        changed.isInverted = true
        let watcher = ConfigDirectoryWatcher(directory: root, latency: 0.1) { changed.fulfill() }
        XCTAssertTrue(watcher.start())
        watcher.stop()
        XCTAssertFalse(watcher.isRunning)
        try write("{}", to: "a.json")
        wait(for: [changed], timeout: 1)
    }

    // MARK: - Unreadable profiles

    func testUnreadableProfilesListsOnlyBrokenFiles() throws {
        let store = ProfileStore(configDirectory: root)
        try store.save(Profile(name: "good"))
        try write(#"{"name": "half-edited", "bindings": ["#, to: "broken.json")
        let failures = store.unreadableProfiles()
        XCTAssertEqual(Array(failures.keys), ["broken.json"])
    }
}
