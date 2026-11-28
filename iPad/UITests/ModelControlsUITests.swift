import XCTest

/// Actual UIKit gestures against local values, without any pedal connection.
@MainActor final class ModelControlsUITests:XCTestCase {
    func testRotaryDragAndThickSlider() {
        continueAfterFailure=false
        XCUIDevice.shared.orientation = .landscapeLeft
        let app=XCUIApplication();app.launchArguments=["--model-controls-harness"];app.launch()
        let dial=app.descendants(matching:.any).matching(identifier:"model-dial-Gain").firstMatch
        XCTAssertTrue(dial.waitForExistence(timeout:10))
        let initial=app.staticTexts["model-control-submitted"].label
        dial.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.5)).press(forDuration:0.1,thenDragTo:dial.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:-0.5)))
        let afterKnob=app.staticTexts["model-control-submitted"].label
        XCTAssertGreaterThan(submitted(afterKnob),submitted(initial))
        keepScreenshot(app,"Rotary drag increased the local parameter")
        app.buttons["Sliders"].tap()
        let slider=app.descendants(matching:.any).matching(identifier:"model-slider-Gain").firstMatch
        XCTAssertTrue(slider.waitForExistence(timeout:3));XCTAssertGreaterThanOrEqual(slider.frame.height,44)
        let before=app.staticTexts["model-control-submitted"].label
        slider.coordinate(withNormalizedOffset:CGVector(dx:0.8,dy:0.5)).press(forDuration:0.1,thenDragTo:slider.coordinate(withNormalizedOffset:CGVector(dx:0.2,dy:0.5)))
        let afterSlider=app.staticTexts["model-control-submitted"].label
        XCTAssertLessThan(submitted(afterSlider),submitted(before))
        XCTAssertGreaterThanOrEqual(submitted(afterSlider),0)
        XCTAssertLessThanOrEqual(submitted(afterSlider),10)
        keepScreenshot(app,"Bar slider drag decreased the local parameter")
        app.buttons["Knobs"].tap();XCTAssertTrue(dial.isHittable)
    }
    private func submitted(_ label:String)->Double {
        let value=Double(label.replacingOccurrences(of:"Submitted: ",with:""))
        XCTAssertNotNil(value);return value ?? .nan
    }
    private func keepScreenshot(_ app:XCUIApplication,_ name:String){
        let picture=XCTAttachment(screenshot:app.screenshot());picture.name=name
        picture.lifetime = .keepAlways;add(picture)
    }
}
