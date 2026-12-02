import XCTest
@testable import StadiumProtocol
final class SceneIntentBufferTests:XCTestCase {
    func testRepeatedTapDoesNotRepeatTheSentCommand() {
        var b=SceneIntentBuffer();XCTAssertTrue(b.request(1,confirmed:0));XCTAssertEqual(b.selected,1)
        XCTAssertEqual(b.take(confirmed:0),1)
        for _ in 0..<100 {XCTAssertFalse(b.request(1,confirmed:0))}
        XCTAssertNil(b.take(confirmed:0));b.confirm(1);XCTAssertNil(b.take(confirmed:1))
    }
    func testRapidDifferentTapsKeepOnlyTheLastDestination() {
        var b=SceneIntentBuffer();b.request(1,confirmed:0);XCTAssertEqual(b.take(confirmed:0),1)
        for target in [2,3,4,5,6,7,2] {b.request(target,confirmed:0)}
        XCTAssertEqual(b.selected,2);b.confirm(1);XCTAssertEqual(b.take(confirmed:1),2)
        b.confirm(2);XCTAssertNil(b.take(confirmed:2))
    }
    func testReturnToOriginalSceneWhileAnotherIsInFlightIsNotLost() {
        var b=SceneIntentBuffer();b.request(1,confirmed:0);_ = b.take(confirmed:0)
        XCTAssertTrue(b.request(0,confirmed:0));b.confirm(1);XCTAssertEqual(b.take(confirmed:1),0)
    }
    func testTapConfirmedSceneDuringFinalRefreshUsesNewConfirmation() {
        var b=SceneIntentBuffer();b.request(1,confirmed:0);_ = b.take(confirmed:0);b.confirm(1)
        XCTAssertFalse(b.request(1,confirmed:1));XCTAssertTrue(b.request(0,confirmed:1));XCTAssertEqual(b.take(confirmed:1),0)
    }
    func testFailureDisconnectAndPresetChangeDiscardAllIntents() {
        var b=SceneIntentBuffer();b.request(1,confirmed:0);_ = b.take(confirmed:0);b.request(2,confirmed:0)
        b.clear();XCTAssertNil(b.selected);XCTAssertNil(b.inFlight);XCTAssertNil(b.take(confirmed:0))
        XCTAssertTrue(b.request(1,confirmed:0));XCTAssertEqual(b.take(confirmed:0),1)
    }
    func testInvalidOrAlreadyActiveSceneDoesNotQueue() {
        var b=SceneIntentBuffer();XCTAssertFalse(b.request(-1,confirmed:0));XCTAssertFalse(b.request(8,confirmed:0))
        XCTAssertFalse(b.request(0,confirmed:0));XCTAssertNil(b.take(confirmed:0))
    }
}
