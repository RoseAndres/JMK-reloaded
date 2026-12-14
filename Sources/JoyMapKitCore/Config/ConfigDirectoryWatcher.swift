import CoreServices
import Foundation
import Logging

/// Watches the config directory (profiles included) and calls `onChange` on the main queue when
/// the contents of any `.json` file in it change, are added, or are removed.
///
/// FSEvents coalesces bursts of writes for `latency` seconds, and a content fingerprint filters
/// out events that leave every file as it was (touches, metadata changes, identical rewrites).
public final class ConfigDirectoryWatcher {
    public let directory: URL
    private let latency: TimeInterval
    private let onChange: () -> Void
    private var stream: FSEventStreamRef?
    private var fingerprint: [String: Data]
    private let logger = Logger(label: "com.joymapkit.config-watcher")

    public init(directory: URL, latency: TimeInterval = 0.4, onChange: @escaping () -> Void) {
        self.directory = directory.standardizedFileURL
        self.latency = latency
        self.onChange = onChange
        self.fingerprint = Self.fingerprint(of: self.directory)
    }

    deinit {
        stop()
    }

    public var isRunning: Bool { stream != nil }

    /// Starts watching. Returns false if the FSEvents stream couldn't be started.
    @discardableResult
    public func start() -> Bool {
        guard stream == nil else { return true }
        fingerprint = Self.fingerprint(of: directory)

        var context = FSEventStreamContext(
            version: 0,
            info: Unmanaged.passUnretained(self).toOpaque(),
            retain: nil,
            release: nil,
            copyDescription: nil
        )
        let callback: FSEventStreamCallback = { _, info, _, _, _, _ in
            guard let info else { return }
            Unmanaged<ConfigDirectoryWatcher>.fromOpaque(info).takeUnretainedValue().handleEvents()
        }
        let flags = FSEventStreamCreateFlags(kFSEventStreamCreateFlagFileEvents | kFSEventStreamCreateFlagWatchRoot)
        guard let newStream = FSEventStreamCreate(
            nil,
            callback,
            &context,
            [directory.path] as CFArray,
            FSEventStreamEventId(kFSEventStreamEventIdSinceNow),
            latency,
            flags
        ) else {
            logger.error("Could not create a file watcher for \(directory.path)")
            return false
        }
        FSEventStreamSetDispatchQueue(newStream, DispatchQueue.main)
        guard FSEventStreamStart(newStream) else {
            FSEventStreamInvalidate(newStream)
            FSEventStreamRelease(newStream)
            logger.error("Could not start the file watcher for \(directory.path)")
            return false
        }
        stream = newStream
        return true
    }

    public func stop() {
        guard let stream else { return }
        FSEventStreamStop(stream)
        FSEventStreamInvalidate(stream)
        FSEventStreamRelease(stream)
        self.stream = nil
    }

    /// Re-reads the directory and calls `onChange` if any `.json` file differs from last time.
    func handleEvents() {
        let current = Self.fingerprint(of: directory)
        guard current != fingerprint else { return }
        fingerprint = current
        onChange()
    }

    /// The contents of every `.json` file under `directory`, keyed by relative path.
    static func fingerprint(of directory: URL) -> [String: Data] {
        let root = directory.standardizedFileURL.resolvingSymlinksInPath().path
        guard let enumerator = FileManager.default.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else { return [:] }

        var result: [String: Data] = [:]
        for case let url as URL in enumerator where url.pathExtension == "json" {
            guard let data = try? Data(contentsOf: url) else { continue }
            let path = url.standardizedFileURL.resolvingSymlinksInPath().path
            let relative = path.hasPrefix(root + "/") ? String(path.dropFirst(root.count + 1)) : url.lastPathComponent
            result[relative] = data
        }
        return result
    }
}
