import XCTest
import Network
import StadiumProtocol
@testable import StadiumNetwork
final class ConnectionFailureTests:XCTestCase {
    func testDNSPolicyDenialWithoutAPathExplainsPrivacy() {
        let error=WireSocket.connectionFailure(.dns(-65570),pathDenied:false)
        guard let value=error as? ProtocolError,case .localNetworkDenied=value else{return XCTFail("Expected a privacy diagnosis")}
    }
    func testExplicitDeniedPathOverridesGenericError() {
        let error=WireSocket.connectionFailure(.posix(.EHOSTUNREACH),pathDenied:true)
        guard let value=error as? ProtocolError,case .localNetworkDenied=value else{return XCTFail("Expected a privacy diagnosis")}
    }
    func testOrdinaryOfflineAndDNSFailuresDoNotBlamePrivacy() {
        for error:NWError in [.posix(.ECONNREFUSED),.posix(.EHOSTUNREACH),.dns(-65554)] {
            XCTAssertEqual(WireSocket.connectionFailure(error,pathDenied:false) as? NWError,error)
        }
    }
}
