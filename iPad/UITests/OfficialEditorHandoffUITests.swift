import XCTest

/// Physical Mac-helper handoff only; the host opens/closes the official editor.
@MainActor final class OfficialEditorHandoffUITests:XCTestCase {
    func testNoticeAndOKReconnect() throws {
        guard let helper=ProcessInfo.processInfo.environment["STADIUM_TEST_HELPER_NAME"],!helper.isEmpty else{throw XCTSkip("Explicit physical helper required")}
        continueAfterFailure=false
        let app=XCUIApplication();app.launchArguments=["--verify-official-handoff"]
        app.launchEnvironment["STADIUM_HANDOFF_HELPER_NAME"]=helper
        app.launch();let connection=app.descendants(matching:.any).matching(identifier:"Full PedalBridge connection").firstMatch
        XCTAssertTrue(connection.waitForExistence(timeout:75));print("STADIUM_HANDOFF_READY")
        let alert=app.alerts["StadiumPad"]
        XCTAssertTrue(alert.waitForExistence(timeout:120))
        XCTAssertTrue(alert.buttons["OK"].exists);print("STADIUM_HANDOFF_NOTICE_CONFIRMED")
        // The test host closes Helix Stadium after observing the notice marker.
        Thread.sleep(forTimeInterval:20)
        alert.buttons["OK"].tap();XCTAssertTrue(connection.waitForExistence(timeout:60))
        XCTAssertFalse(alert.exists);print("STADIUM_HANDOFF_RECONNECTED")
        let picture=XCTAttachment(screenshot:app.screenshot());picture.name="Fresh connection after OK"
        picture.lifetime = .keepAlways;add(picture)
    }
}
