import XCTest

/// Board C0 by hand: the real 2 s hold on the clock. Journeys start after it (`clockHoldCompleted`).
@MainActor
final class LockUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func home() -> (XCUIApplication, clock: XCUIElement, pencil: XCUIElement) {
        let app = TestApp.launch(family: "sample")
        // The pencil (board G0) is on the kids' home by day and night; its picture names it.
        let pencil = app.buttons["pencil"]
        XCTAssertTrue(pencil.waitForExistence(timeout: 20), "the kids' home")
        // The clock face: its hub shows the weekday at the centre (Tuesday, `TestApp.now`).
        return (app, app.staticTexts["Tuesday"], pencil)
    }

    func testAShortPressOnTheClockDoesNothing() {
        let (_, clock, pencil) = home()
        clock.press(forDuration: 0.5)
        sleep(3)
        XCTAssertTrue(pencil.exists, "still on the home")
    }

    /// Face ID is skipped (`-fpSkipFaceID`), so the hold alone opens Our day.
    func testHoldingTheClockTwoSecondsOpensOurDay() {
        let (app, clock, pencil) = home()
        clock.press(forDuration: 2.5)
        let gone = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: pencil)
        wait(for: [gone], timeout: 10)
        XCTAssertTrue(app.staticTexts["Our day"].exists)
        XCTAssertTrue(app.buttons["Settings"].exists)
    }
}
