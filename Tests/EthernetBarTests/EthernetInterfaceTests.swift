import XCTest
@testable import EthernetBar

final class EthernetInterfaceTests: XCTestCase {
    func testConnectionUsesPhysicalLinkState() {
        let connected = makeInterface(up: true, running: true, link: .active)
        let down = makeInterface(up: true, running: true, link: .inactive)
        XCTAssertTrue(connected.isConnected)
        XCTAssertFalse(down.isConnected)
    }

    func testRunningInterfaceWithoutPhysicalLinkIsDisconnected() {
        let interface = makeInterface(up: true, running: true, link: .inactive)
        XCTAssertFalse(interface.isConnected)
    }

    func testUnknownPhysicalLinkFallsBackToAssignedAddress() {
        let interface = makeInterface(up: true, running: true, link: .unknown, ipv4: ["192.0.2.1"])
        XCTAssertTrue(interface.isConnected)
    }

    func testAggregateIsConnectedWhenAnyInterfaceIsConnected() {
        let interfaces = [
            makeInterface(name: "en0", up: false, running: false, link: .inactive),
            makeInterface(name: "en7", up: true, running: true, link: .active)
        ]
        XCTAssertEqual(ConnectionState.aggregate(interfaces), .connected)
    }

    func testAggregateIsDisconnectedWhenAllInterfacesAreDisconnected() {
        let interfaces = [
            makeInterface(name: "en0", up: false, running: false, link: .inactive),
            makeInterface(name: "en7", up: true, running: false, link: .inactive)
        ]
        XCTAssertEqual(ConnectionState.aggregate(interfaces), .disconnected)
    }

    func testAggregateIsUnavailableWithoutInterfaces() {
        XCTAssertEqual(ConnectionState.aggregate([]), .unavailable)
    }

    private func makeInterface(
        name: String = "en0",
        up: Bool,
        running: Bool,
        link: PhysicalLinkState,
        ipv4: [String] = []
    ) -> EthernetInterface {
        EthernetInterface(
            bsdName: name, displayName: "Ethernet (\(name))", macAddress: nil,
            isUp: up, isRunning: running, physicalLinkState: link,
            ipv4Addresses: ipv4, ipv6Addresses: [],
            receivedBytes: 0, sentBytes: 0
        )
    }
}
