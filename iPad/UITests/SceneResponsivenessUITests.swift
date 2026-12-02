import XCTest
@MainActor final class SceneResponsivenessUITests:XCTestCase {
    private func launch(_ failure:Bool=false)->XCUIApplication {
        continueAfterFailure=false;XCUIDevice.shared.orientation = .landscapeLeft
        let app=XCUIApplication();app.launchArguments=["--scene-responsiveness-harness"]+(failure ? ["--scene-harness-fail"]:[]);app.launch()
        XCTAssertTrue(app.buttons["scene-tile-2"].waitForExistence(timeout:10));return app
    }
    private func wait(_ element:XCUIElement,_ key:String,_ value:String) {
        let expectation=XCTNSPredicateExpectation(predicate:NSPredicate(format:"%K == %@",key,value),object:element)
        XCTAssertEqual(XCTWaiter.wait(for:[expectation],timeout:15),.completed)
    }
    func testImmediateFeedbackAndDuplicateTaps() {
        let app=launch(),tile=app.buttons["scene-tile-2"]
        tile.tap();XCTAssertEqual(tile.value as? String,"selected");XCTAssertTrue(tile.isEnabled)
        tile.tap();tile.tap()
        XCTAssertEqual(app.staticTexts["scene-harness-state"].label,"Sent: 2; confirmed: 1")
        let shot=XCTAttachment(screenshot:app.screenshot());shot.name="Scene selected while native confirmation waits four seconds";shot.lifetime = .keepAlways;add(shot)
        wait(app.staticTexts["scene-harness-state"],"label","Sent: 2; confirmed: 2");wait(tile,"value","active")
    }
    func testRapidTapsKeepOnlyLatestIncludingReturnToOriginal() {
        let app=launch();for index in [2,3,4,1] {app.buttons["scene-tile-\(index)"].tap()}
        XCTAssertEqual(app.buttons["scene-tile-1"].value as? String,"selected")
        wait(app.staticTexts["scene-harness-state"],"label","Sent: 2,1; confirmed: 1")
        wait(app.buttons["scene-tile-1"],"value","active")
    }
    func testFailureDropsQueuedScenesAndRestoresConfirmedTile() {
        let app=launch(true);app.buttons["scene-tile-2"].tap();app.buttons["scene-tile-3"].tap()
        wait(app.staticTexts["scene-harness-error"],"label","Synthetic scene rejection")
        XCTAssertEqual(app.staticTexts["scene-harness-state"].label,"Sent: 2; confirmed: 1")
        XCTAssertEqual(app.buttons["scene-tile-1"].value as? String,"active")
    }
}
