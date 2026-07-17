import Combine
import Foundation
import Network
import ServiceManagement

@MainActor
final class NetworkMonitor: ObservableObject {
    @Published private(set) var interfaces: [EthernetInterface] = []
    @Published var selectedInterfaceName: String? {
        didSet {
            UserDefaults.standard.set(selectedInterfaceName, forKey: Self.selectedKey)
            updateRates()
        }
    }
    @Published private(set) var downloadBytesPerSecond: Double = 0
    @Published private(set) var uploadBytesPerSecond: Double = 0
    @Published private(set) var internetAvailable = false
    @Published private(set) var launchAtLogin = false
    @Published var launchAtLoginError: String?

    private static let selectedKey = "selectedInterfaceName"
    private let provider: any NetworkInterfaceProviding
    private let pathMonitor = NWPathMonitor(requiredInterfaceType: .wiredEthernet)
    private let monitorQueue = DispatchQueue(label: "EthernetBar.PathMonitor")
    private var timer: Timer?
    private var previousCounters: [String: (received: UInt64, sent: UInt64, date: Date)] = [:]

    init(provider: any NetworkInterfaceProviding = NetworkInterfaceProvider()) {
        self.provider = provider
        selectedInterfaceName = UserDefaults.standard.string(forKey: Self.selectedKey)
        launchAtLogin = SMAppService.mainApp.status == .enabled
        start()
    }

    deinit {
        timer?.invalidate()
        pathMonitor.cancel()
    }

    var selectedInterface: EthernetInterface? {
        if let selectedInterfaceName,
           let selected = interfaces.first(where: { $0.bsdName == selectedInterfaceName }) {
            return selected
        }
        return interfaces.first(where: \.isConnected) ?? interfaces.first
    }

    var connectionState: ConnectionState {
        ConnectionState.aggregate(interfaces)
    }

    var connectedInterfaceCount: Int {
        interfaces.filter(\.isConnected).count
    }

    func refresh() {
        let newInterfaces = provider.ethernetInterfaces()
        interfaces = newInterfaces
        if selectedInterfaceName == nil || !newInterfaces.contains(where: { $0.bsdName == selectedInterfaceName }) {
            selectedInterfaceName = newInterfaces.first(where: \.isConnected)?.bsdName ?? newInterfaces.first?.bsdName
        }
        updateRates()
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            launchAtLogin = enabled
            launchAtLoginError = nil
        } catch {
            launchAtLogin = SMAppService.mainApp.status == .enabled
            launchAtLoginError = error.localizedDescription
        }
    }

    private func start() {
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in self?.refresh() }
        }
        pathMonitor.pathUpdateHandler = { [weak self] path in
            let available = path.status == .satisfied
            Task { @MainActor [weak self] in self?.internetAvailable = available }
        }
        pathMonitor.start(queue: monitorQueue)
    }

    private func updateRates() {
        let now = Date()
        defer {
            previousCounters = Dictionary(uniqueKeysWithValues: interfaces.map {
                ($0.bsdName, ($0.receivedBytes, $0.sentBytes, now))
            })
        }
        guard let current = selectedInterface,
              let previous = previousCounters[current.bsdName] else {
            downloadBytesPerSecond = 0
            uploadBytesPerSecond = 0
            return
        }
        let interval = now.timeIntervalSince(previous.date)
        guard interval > 0, current.receivedBytes >= previous.received, current.sentBytes >= previous.sent else {
            downloadBytesPerSecond = 0
            uploadBytesPerSecond = 0
            return
        }
        downloadBytesPerSecond = Double(current.receivedBytes - previous.received) / interval
        uploadBytesPerSecond = Double(current.sentBytes - previous.sent) / interval
    }
}
