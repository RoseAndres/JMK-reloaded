import XCTest
@testable import JoyMapKitCore

final class WhileHeldDelayTests: XCTestCase {
    private var engine: MappingEngine!
    private var dispatcher: MockActionDispatcher!
    private let controller = ControllerHandle(vendorName: "Test", controllerType: .generic)
    private let upArrow = ActionConfig.keyPress(.init(keyCode: 126))

    override func setUp() {
        super.setUp()
        dispatcher = MockActionDispatcher()
        engine = MappingEngine(actionDispatcher: dispatcher)
    }

    override func tearDown() {
        engine.releaseAllHeldKeys()
        super.tearDown()
    }

    private func bind(_ hold: HoldBehavior) {
        engine.setProfile(Profile(name: "test", bindings: [
            BindingConfig(input: .single("Direction Pad Up"), action: upArrow, holdBehavior: hold),
        ]))
    }

    private func input(_ value: Float) {
        engine.handleInput(elementName: "Direction Pad Up", value: value, from: controller)
    }

    private func runLoop(ms: Double) { RunLoop.current.run(until: Date().addingTimeInterval(ms / 1000)) }

    private func count(pressed: Bool) -> Int {
        dispatcher.dispatchedActions.filter { $0.action == upArrow && $0.pressed == pressed }.count
    }

    func testDelayHoldsOffTheFirstRepeat() {
        // The delay is far longer than the first wait, so a slow machine can't overrun it.
        bind(.whileHeld(repeatIntervalMs: 20, repeatDelayMs: 500))
        input(1)
        runLoop(ms: 50)
        XCTAssertEqual(count(pressed: true), 1, "no repeats before the delay")
        runLoop(ms: 700)
        XCTAssertGreaterThanOrEqual(count(pressed: true), 4, "repeats every interval after the delay")
        input(0)
        let presses = count(pressed: true)
        runLoop(ms: 60)
        XCTAssertEqual(count(pressed: true), presses, "repeating stops on release")
        XCTAssertEqual(count(pressed: true), count(pressed: false), "every press is released")
    }

    func testTapShorterThanTheDelayFiresOnce() {
        bind(.whileHeld(repeatIntervalMs: 20, repeatDelayMs: 80))
        // Release before the run loop runs, so no timer can fire while the button is down,
        // however slow the machine is. Then give any leftover timer time to misfire.
        input(1)
        input(0)
        runLoop(ms: 200)
        XCTAssertEqual(count(pressed: true), 1)
        XCTAssertEqual(count(pressed: false), 1)
    }

    func testWithoutDelayTheFirstRepeatComesAfterOneInterval() {
        bind(.whileHeld(repeatIntervalMs: 20))
        input(1)
        runLoop(ms: 70)
        XCTAssertGreaterThanOrEqual(count(pressed: true), 2, "unchanged behavior without repeatDelayMs")
        input(0)
    }

    func testReleaseAllCancelsThePendingDelay() {
        bind(.whileHeld(repeatIntervalMs: 20, repeatDelayMs: 40))
        input(1)
        engine.releaseAllHeldKeys()
        runLoop(ms: 120)
        XCTAssertEqual(count(pressed: true), 1)
    }

    func testRepeatDelayCoding() throws {
        let withDelay = HoldBehavior.whileHeld(repeatIntervalMs: 50, repeatDelayMs: 300)
        XCTAssertEqual(try JSONDecoder().decode(HoldBehavior.self, from: JSONEncoder().encode(withDelay)), withDelay)

        let legacy = try JSONDecoder().decode(HoldBehavior.self, from: Data(#"{"type":"whileHeld","repeatIntervalMs":150}"#.utf8))
        XCTAssertEqual(legacy, .whileHeld(repeatIntervalMs: 150, repeatDelayMs: nil))

        let encoded = String(decoding: try JSONEncoder().encode(HoldBehavior.whileHeld(repeatIntervalMs: 150)), as: UTF8.self)
        XCTAssertFalse(encoded.contains("repeatDelayMs"), "no delay key is written when it isn't set")
    }
}
