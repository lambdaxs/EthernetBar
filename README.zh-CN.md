<div align="center">
  <img src="Resources/AppIcon-1024.png" width="128" height="128" alt="EthernetBar 应用图标">
  <h1>EthernetBar</h1>
  <p><strong>简洁、原生的 macOS 菜单栏有线网络状态工具。</strong></p>

  [![macOS 13+](https://img.shields.io/badge/macOS-13%2B-111111?logo=apple)](https://www.apple.com.cn/macos/)
  [![Swift 5.10](https://img.shields.io/badge/Swift-5.10-F05138?logo=swift&logoColor=white)](https://www.swift.org/)
  [![License: MIT](https://img.shields.io/badge/License-MIT-2ea44f.svg)](LICENSE)
  ![无遥测](https://img.shields.io/badge/遥测-无-blue)

  [English](README.md) · **简体中文** · [Français](README.fr.md)
</div>

macOS 菜单栏原生提供 Wi-Fi 状态，却没有直观展示有线 LAN 的物理链接情况。EthernetBar 用一个克制的图标补上这个缺口：无需打开系统设置，即可确认网线是否连接；点击图标还能查看实时网速和接口信息。

## 状态一览

| 已连接 | 已断开 |               链接详情               |
|:---:|:---:|:--------------------------------:|
| ![以太网已连接菜单栏图标](Images/normal.png) | ![以太网已断开菜单栏图标](Images/abort.png) | ![以太网链接详情](Images/detail_zh.png) |
| `<···>` — 至少一个物理链路已建立 | `<·/·>` — 检测到网卡，但所有链路均断开 |             展示链接详情信息             |

## 功能特性

- 准确识别内置、USB 和雷雳以太网适配器的物理链接状态
- 已连接、已断开、无设备使用轮廓不同的单色菜单栏图标
- 多网卡自动汇总：任意一个网卡连接即显示已连接
- 逐网卡显示链接状态，并支持手动切换查看
- 实时上传和下载速度
- 展示 IPv4、IPv6、MAC 地址并支持一键复制
- 独立显示有线网络的互联网可用性
- 支持登录时启动
- 支持在应用内即时切换简体中文、英文、法文、俄文、日文和韩文
- 原生 SwiftUI/AppKit 实现，无第三方运行时依赖
- 无账号、无广告、无分析遥测，不保存历史流量

## 安装与使用

### 安装本地构建版本

1. 下载并打开最新 DMG，或执行 `./scripts/build-dmg.sh` 在本地生成。
2. 将 `EthernetBar.app` 拖到 DMG 中的“Applications”快捷方式上。
3. 启动 EthernetBar。它只驻留在菜单栏，不会显示 Dock 图标。
4. 如果 macOS 阻止打开本地未公证版本，请前往 **系统设置 → 隐私与安全性**，选择 **仍要打开**。

### 判断状态

- `<···>`：至少一个以太网接口存在有效物理链路。
- `<·/·>`：存在以太网设备，但所有物理链路均断开。
- `?`：当前没有检测到以太网接口。

点击菜单栏图标即可选择网卡，查看链接状态、实时网速和地址信息；需要开机自动运行时，在面板中开启“登录时启动”。

> EthernetBar 会区分“网线物理链接”和“互联网可用性”。网线已连接，并不一定表示上游网络或互联网可以访问。

## 实现原理

EthernetBar 不会简单地将 `IFF_UP` 或 `IFF_RUNNING` 当作网线已连接，因为 macOS 中即使物理链路断开，这两个标志也可能一直存在。

1. 通过 `SystemConfiguration` 枚举以太网类型接口，读取显示名称和硬件地址。
2. 通过 `getifaddrs` 读取接口标志、IP 地址及收发字节计数。
3. 使用一个轻量 C 桥接层调用 `SIOCGIFMEDIA`；只有同时具备 `IFM_AVALID + IFM_ACTIVE` 才确认物理链路已建立。
4. 每秒采样收发字节计数，以差值计算当前上传和下载速度。
5. 使用 `NWPathMonitor` 单独判断有线路径的互联网可用性。
6. 汇总全部以太网接口，只要任意接口的物理链路有效，菜单栏即显示已连接。

```text
SystemConfiguration ── 接口元数据 ─────┐
getifaddrs ── 地址与流量计数 ──────────┼─> NetworkMonitor ─> SwiftUI 面板
SIOCGIFMEDIA ── 物理链路状态 ──────────┤                  └> 菜单栏图标
NWPathMonitor ── 互联网可用性 ─────────┘
```

所有处理均在本机完成。EthernetBar 不读取数据包内容、不连接后端服务，也不保存流量历史。

## 从源码构建

环境要求：

- macOS 13 Ventura 或更高版本
- Xcode 15 或更高版本及命令行工具
- Swift 5.10 或更高版本
- 仅在重新生成应用图标时需要 Python 3 和 Pillow

```bash
git clone git@github.com:lambdaxs/EthernetBar.git
cd EthernetBar
./scripts/build-app.sh
open dist/EthernetBar.app
```

生成同时支持 Apple Silicon 和 Intel 的拖拽安装 DMG：

```bash
./scripts/build-dmg.sh
```

脚本会生成同时支持 Apple Silicon 和 Intel Mac 的 Universal 2 应用、打包图标，并执行本地 ad-hoc 签名。若希望用户无障碍安装，请使用 Apple Developer ID 证书签名并完成公证。

开发时可直接用 Xcode 打开 `Package.swift`。状态逻辑测试可通过以下命令运行：

```bash
swift test
```

## 项目结构

```text
Sources/EthernetBar/    SwiftUI 界面、监控逻辑与接口模型
Sources/CEthernetLink/  查询物理链路的 SIOCGIFMEDIA C 桥接层
Tests/                  链路状态和汇总状态测试
Resources/              应用图标与 Info.plist
Images/                 README 使用的真实菜单栏截图
scripts/                应用打包与图标处理脚本
```

## 参与贡献

欢迎提交 Issue 和 Pull Request。请保持改动聚焦，延续纯本地的隐私设计；若修改链路检测逻辑，请尽量使用真实以太网硬件验证。

## 开源许可

EthernetBar 基于 [MIT License](LICENSE) 开源。
