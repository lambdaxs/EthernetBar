import Foundation

enum PhysicalLinkState: Equatable, Sendable {
    case active
    case inactive
    case unknown
}

struct EthernetInterface: Identifiable, Equatable, Sendable {
    let bsdName: String
    let displayName: String
    let macAddress: String?
    let isUp: Bool
    let isRunning: Bool
    let physicalLinkState: PhysicalLinkState
    let ipv4Addresses: [String]
    let ipv6Addresses: [String]
    let receivedBytes: UInt64
    let sentBytes: UInt64

    var id: String { bsdName }
    var isConnected: Bool {
        switch physicalLinkState {
        case .active:
            true
        case .inactive:
            false
        case .unknown:
            // Some USB Ethernet drivers do not implement SIOCGIFMEDIA. In that
            // case, a configured address is safer than treating RUNNING as link.
            isUp && hasAddress
        }
    }
    var hasAddress: Bool { !ipv4Addresses.isEmpty || !ipv6Addresses.isEmpty }
}

enum ConnectionState: Equatable {
    case connected
    case disconnected
    case unavailable

    var title: String {
        switch self {
        case .connected: "已连接"
        case .disconnected: "未连接"
        case .unavailable: "未检测到以太网设备"
        }
    }

    var symbolName: String {
        switch self {
        case .connected: "network"
        case .disconnected: "network.slash"
        case .unavailable: "questionmark.circle"
        }
    }

    static func aggregate(_ interfaces: [EthernetInterface]) -> ConnectionState {
        guard !interfaces.isEmpty else { return .unavailable }
        return interfaces.contains(where: \.isConnected) ? .connected : .disconnected
    }
}
