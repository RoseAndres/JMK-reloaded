import CoreGraphics
import Foundation

/// Counts consecutive clicks, so simulated clicks carry the click count macOS uses to recognize
/// double, triple and quadruple clicks.
///
/// macOS doesn't infer multi-clicks from timing: each mouse event says which click in a series it
/// is (`kCGMouseEventClickState`). A press continues the series when it uses the same button as the
/// previous press, comes within the double-click interval of it, and the cursor has stayed within
/// `maxDistance` points. Otherwise it starts a new series at 1. A release carries its press's count.
struct ClickCounter {
    var maxDistance: CGFloat = 5

    private var lastPress: (button: CGMouseButton, time: TimeInterval, position: CGPoint, count: Int)?
    private var pressCounts: [CGMouseButton: Int] = [:]

    /// Returns the click count for a press or release.
    /// - Parameters:
    ///   - time: When the event happens, in seconds on a monotonic clock.
    ///   - interval: The longest gap between presses that still counts as one series, normally
    ///     `NSEvent.doubleClickInterval`.
    mutating func count(
        button: CGMouseButton,
        down: Bool,
        at position: CGPoint,
        time: TimeInterval,
        interval: TimeInterval
    ) -> Int {
        guard down else {
            return pressCounts.removeValue(forKey: button) ?? 1
        }
        var count = 1
        if let last = lastPress,
           last.button == button,
           time - last.time <= interval,
           hypot(position.x - last.position.x, position.y - last.position.y) <= maxDistance {
            count = last.count + 1
        }
        lastPress = (button, time, position, count)
        pressCounts[button] = count
        return count
    }
}
