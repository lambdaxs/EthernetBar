import Darwin
import Foundation
import SystemConfiguration
#if canImport(CEthernetLink)
import CEthernetLink
#endif

protocol NetworkInterfaceProviding: Sendable {
    func ethernetInterfaces() -> [EthernetInterface]
}

struct NetworkInterfaceProvider: NetworkInterfaceProviding {
    func ethernetInterfaces() -> [EthernetInterface] {
        let metadata = ethernetMetadata()
        guard !metadata.isEmpty else { return [] }

        var addresses: [String: (ipv4: [String], ipv6: [String])] = [:]
        var counters: [String: (received: UInt64, sent: UInt64)] = [:]
        var flags: [String: (up: Bool, running: Bool)] = [:]
        var pointer: UnsafeMutablePointer<ifaddrs>?

        guard getifaddrs(&pointer) == 0, let first = pointer else { return [] }
        defer { freeifaddrs(pointer) }

        for sequence in sequence(first: first, next: { $0.pointee.ifa_next }) {
            let entry = sequence.pointee
            let name = String(cString: entry.ifa_name)
            guard metadata[name] != nil else { continue }

            let rawFlags = Int32(entry.ifa_flags)
            flags[name] = (
                rawFlags & IFF_UP != 0,
                rawFlags & IFF_RUNNING != 0
            )

            guard let address = entry.ifa_addr else { continue }
            switch Int32(address.pointee.sa_family) {
            case AF_INET:
                if let value = numericAddress(address) {
                    addresses[name, default: ([], [])].ipv4.append(value)
                }
            case AF_INET6:
                if let value = numericAddress(address), !value.hasPrefix("fe80:") {
                    addresses[name, default: ([], [])].ipv6.append(value)
                }
            case AF_LINK:
                if let data = entry.ifa_data?.assumingMemoryBound(to: if_data.self).pointee {
                    counters[name] = (UInt64(data.ifi_ibytes), UInt64(data.ifi_obytes))
                }
            default:
                break
            }
        }

        return metadata.map { name, item in
            let address = addresses[name] ?? ([], [])
            let counter = counters[name] ?? (0, 0)
            let state = flags[name] ?? (false, false)
            let physicalLinkState = physicalLinkState(for: name)
            return EthernetInterface(
                bsdName: name,
                displayName: item.displayName,
                macAddress: item.macAddress,
                isUp: state.up,
                isRunning: state.running,
                physicalLinkState: physicalLinkState,
                ipv4Addresses: address.ipv4.sorted(),
                ipv6Addresses: address.ipv6.sorted(),
                receivedBytes: counter.received,
                sentBytes: counter.sent
            )
        }
        .sorted {
            if $0.isConnected != $1.isConnected { return $0.isConnected }
            return $0.bsdName.localizedStandardCompare($1.bsdName) == .orderedAscending
        }
    }

    private func physicalLinkState(for name: String) -> PhysicalLinkState {
        switch ethernet_physical_link_state(name) {
        case EthernetPhysicalLinkStateActive:
            .active
        case EthernetPhysicalLinkStateInactive:
            .inactive
        default:
            .unknown
        }
    }

    private func ethernetMetadata() -> [String: (displayName: String, macAddress: String?)] {
        guard let interfaces = SCNetworkInterfaceCopyAll() as? [SCNetworkInterface] else { return [:] }
        var result: [String: (String, String?)] = [:]

        for interface in interfaces {
            guard let bsdName = SCNetworkInterfaceGetBSDName(interface) as String? else { continue }
            let type = SCNetworkInterfaceGetInterfaceType(interface) as String?
            guard type == (kSCNetworkInterfaceTypeEthernet as String) else { continue }
            let localized = SCNetworkInterfaceGetLocalizedDisplayName(interface) as String?
            let displayName = localized.map { "\($0) (\(bsdName))" } ?? bsdName
            let mac = SCNetworkInterfaceGetHardwareAddressString(interface) as String?
            result[bsdName] = (displayName, mac)
        }
        return result
    }

    private func numericAddress(_ address: UnsafePointer<sockaddr>) -> String? {
        var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        let result = getnameinfo(
            address,
            socklen_t(address.pointee.sa_len),
            &host,
            socklen_t(host.count),
            nil,
            0,
            NI_NUMERICHOST
        )
        return result == 0 ? String(cString: host) : nil
    }
}
