import XCTest
@testable import StadiumProtocol
final class ConnectionHelpTests:XCTestCase {
    func testLocalNetworkDenialDoesNotBlameThePedal() {
        let message=StadiumConnectionHelp.message(for:.wifi,localNetworkBlocked:true)
        XCTAssertTrue(message.contains("Privacy & Security → Local Network"))
        XCTAssertTrue(message.contains("not listed"))
        XCTAssertFalse(message.contains("restart Stadium"))
        XCTAssertEqual(ProtocolError.localNetworkDenied.errorDescription,"Local network access is blocked by the operating system.")
    }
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
