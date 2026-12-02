import XCTest
import StadiumProtocol
@testable import StadiumNetwork
final class PerformanceSceneContextTests:XCTestCase {
    func testForeignConnectionSnapshotIsRejectedWithoutAnySocket()async {
        let session=StadiumSession()
        let state=DeviceSnapshot(product:.null,editBuffer:.null,preset:.object(["cid_":.int(11)]),activeSnapshot:0,origin:UUID())
        do {try await session.selectPerformanceSnapshot(1,from:state);XCTFail("Foreign context accepted")}
        catch {XCTAssertTrue(error.localizedDescription.contains("scene or connection changed"))}
    }
}
