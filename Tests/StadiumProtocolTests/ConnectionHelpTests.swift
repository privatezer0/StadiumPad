import XCTest
@testable import StadiumProtocol
final class ConnectionHelpTests:XCTestCase {
    func testRecoveryMatchesTransportAndDoesNotAssertAnotherEditor() {
        for route in StadiumConnectionRoute.allCases {
            let message=StadiumConnectionHelp.message(for:route)
            XCTAssertTrue(message.contains("Tap OK to reconnect"))
            XCTAssertTrue(message.contains("Interrupted changes will not be sent again"))
            XCTAssertTrue(message.contains("If another editor"))
            XCTAssertFalse(message.contains("Close Helix Stadium, then"))
        }
        XCTAssertTrue(StadiumConnectionHelp.message(for:.usb).contains("USB data cable"))
        XCTAssertTrue(StadiumConnectionHelp.message(for:.wifi).contains("Remote Access"))
        XCTAssertTrue(StadiumConnectionHelp.message(for:.bridge).contains("Bluetooth"))
        XCTAssertTrue(StadiumConnectionHelp.message(for:.hybrid).contains("restart Stadium"))
    }
}
