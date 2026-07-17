import AppKit
import SwiftUI

struct ContentView: View {
    @ObservedObject var monitor: NetworkMonitor

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            details
            Divider()
            footer
        }
        .frame(width: 340)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: monitor.connectionState.symbolName)
                .font(.system(size: 24))
                .foregroundStyle(statusColor)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(monitor.connectionState.title).font(.headline)
                Text(interfaceSubtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button { monitor.refresh() } label: {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(.plain)
            .help("立即刷新")
        }
        .padding(16)
    }

    @ViewBuilder private var details: some View {
        if monitor.interfaces.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "cable.connector.slash")
                    .font(.system(size: 28)).foregroundStyle(.secondary)
                Text("没有以太网接口").font(.headline)
                Text("连接内置、USB 或雷雳以太网适配器后会自动显示。")
                    .font(.callout).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 30)
            .frame(height: 190)
        } else {
            VStack(alignment: .leading, spacing: 13) {
                if monitor.interfaces.count > 1 {
                    Picker("接口", selection: $monitor.selectedInterfaceName) {
                        ForEach(monitor.interfaces) { item in
                            Label {
                                Text("\(item.displayName) · \(item.isConnected ? "已连接" : "未连接")")
                            } icon: {
                                Image(systemName: item.isConnected ? "circle.fill" : "circle")
                            }
                            .tag(Optional(item.bsdName))
                        }
                    }
                }
                speedView
                if let item = monitor.selectedInterface {
                    infoRow("链接", item.isConnected ? "已连接" : "未连接")
                    infoRow("互联网", monitor.internetAvailable ? "可用" : "不可用")
                    infoRow("IPv4", item.ipv4Addresses.first ?? "—", copyable: item.ipv4Addresses.first)
                    infoRow("IPv6", item.ipv6Addresses.first ?? "—", copyable: item.ipv6Addresses.first)
                    infoRow("MAC", item.macAddress ?? "—", copyable: item.macAddress)
                }
            }
            .padding(16)
        }
    }

    private var speedView: some View {
        HStack(spacing: 10) {
            speedCard(symbol: "arrow.down", title: "下载", value: monitor.downloadBytesPerSecond, color: .blue)
            speedCard(symbol: "arrow.up", title: "上传", value: monitor.uploadBytesPerSecond, color: .orange)
        }
    }

    private func speedCard(symbol: String, title: String, value: Double, color: Color) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                Text(Self.speedFormatter.string(fromByteCount: Int64(value)) + "/s")
                    .font(.system(.body, design: .monospaced)).fontWeight(.medium)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
    }

    private func infoRow(_ label: String, _ value: String, copyable: String? = nil) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).foregroundStyle(.secondary).frame(width: 58, alignment: .leading)
            Text(value).lineLimit(1).truncationMode(.middle).textSelection(.enabled)
            Spacer(minLength: 4)
            if let copyable {
                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(copyable, forType: .string)
                } label: { Image(systemName: "doc.on.doc") }
                .buttonStyle(.plain).foregroundStyle(.secondary).help("复制")
            }
        }
        .font(.callout)
    }

    private var footer: some View {
        VStack(spacing: 0) {
            Toggle("登录时启动", isOn: Binding(
                get: { monitor.launchAtLogin },
                set: { monitor.setLaunchAtLogin($0) }
            ))
            .toggleStyle(.switch)
            .padding(.horizontal, 16).padding(.vertical, 10)
            if let error = monitor.launchAtLoginError {
                Text(error).font(.caption).foregroundStyle(.red)
                    .padding(.horizontal, 16).padding(.bottom, 8)
            }
            Divider()
            HStack {
                Text("EthernetBar").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("退出") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q")
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
        }
    }

    private var interfaceSubtitle: String {
        guard !monitor.interfaces.isEmpty else { return "等待以太网设备" }
        if monitor.interfaces.count == 1 {
            return monitor.selectedInterface?.displayName ?? "以太网接口"
        }
        return "\(monitor.connectedInterfaceCount) / \(monitor.interfaces.count) 个接口已连接"
    }

    private var statusColor: Color {
        switch monitor.connectionState {
        case .connected: .green
        case .disconnected: .orange
        case .unavailable: .secondary
        }
    }

    private static let speedFormatter: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .binary
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.includesUnit = true
        formatter.isAdaptive = true
        return formatter
    }()
}
