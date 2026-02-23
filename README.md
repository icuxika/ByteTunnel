# ByteTunnel

<div align="center">

![Platform](https://img.shields.io/badge/Platform-macOS%2013.0%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![License](https://img.shields.io/badge/License-MIT-green)

**一款现代化的 macOS mihomo 代理客户端**

[功能特性](#功能特性) • [安装](#安装) • [使用指南](#使用指南) • [构建](#构建) • [未来规划](#未来规划)

</div>

---

## 简介

ByteTunnel 是一款基于 [mihomo](https://github.com/MetaCubeX/mihomo) 内核的 macOS 原生代理客户端，采用 SwiftUI 开发，提供简洁优雅的用户界面和完整的代理管理功能。

## 功能特性

### 核心功能

| 功能 | 描述 |
|------|------|
| 🚀 **代理控制** | 一键启动/停止 mihomo 内核 |
| 🌐 **系统代理** | 快速切换系统代理设置 |
| 📡 **节点管理** | 查看节点列表、切换节点、测试延迟 |
| 📋 **订阅管理** | 添加/更新/删除订阅链接 |
| 📁 **配置管理** | 导入/编辑/切换配置文件 |
| 📝 **日志查看** | 实时查看 mihomo 运行日志 |

### 高级功能

| 功能 | 描述 |
|------|------|
| 🔄 **热重载** | 修改配置后无需重启即可生效 |
| ⚡ **延迟测试** | 支持 TCP 直连测试，无需启动内核 |
| 🏷️ **配置分类** | 区分订阅配置和本地配置 |
| 🔐 **开机自启** | 支持 macOS 原生开机自启动 |
| 🎨 **原生界面** | 完全遵循 macOS 设计规范 |

## 界面预览

```
┌─────────────────────────────────────────────────────────────────┐
│  ByteTunnel                                    🔴 🟢 ⚙️        │
├─────────────────────────────────────────────────────────────────┤
│  概览  │  节点  │  订阅  │  配置  │  日志  │  设置              │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│   ┌─────────────────┐    ┌─────────────────┐                   │
│   │   代理状态       │    │   系统代理       │                   │
│   │   ● 已连接       │    │   ● 已启用       │                   │
│   │   [停止]        │    │   [关闭]        │                   │
│   └─────────────────┘    └─────────────────┘                   │
│                                                                 │
│   当前节点: 🇭🇰 香港节点 01                                      │
│   类型: trojan | 地址: hk.example.com:443                       │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

## 安装

### 系统要求

- macOS 13.0 (Ventura) 或更高版本
- Apple Silicon 或 Intel 处理器

### 下载安装

1. 从 [Releases](https://github.com/your-repo/ByteTunnel/releases) 页面下载最新版本
2. 解压 `ByteTunnel.zip`
3. 将 `ByteTunnel.app` 拖入应用程序文件夹
4. 首次运行需在「系统偏好设置 → 安全性与隐私」中允许运行

## 使用指南

### 快速开始

1. **添加订阅**
   - 进入「订阅」页面
   - 点击「添加订阅」按钮
   - 输入订阅名称和订阅链接
   - 点击「添加」完成导入

2. **启动代理**
   - 点击主界面的「启动」按钮
   - mihomo 内核开始运行
   - 系统代理自动配置

3. **选择节点**
   - 进入「节点」页面
   - 点击节点或「测试延迟」按钮
   - 选择延迟最低的节点

### 配置管理

#### 订阅配置 vs 本地配置

| 类型 | 标签 | 说明 |
|------|------|------|
| 订阅配置 | 🟠 订阅 | 来自订阅链接，更新订阅会被覆盖 |
| 本地配置 | 🟣 本地 | 手动导入，不受订阅影响 |

#### 编辑配置

1. 进入「配置」页面
2. 点击配置右侧的「编辑」按钮
3. 在编辑器中修改 YAML 内容
4. 点击「保存」

> ⚠️ 订阅配置编辑后会显示警告，更新订阅时修改会被覆盖

### 延迟测试

- **mihomo 运行时**：通过 REST API 测试真实代理延迟
- **mihomo 未运行时**：通过 TCP 直连测试服务器连通性

## 构建

### 环境要求

- Xcode 15.0+
- Swift 5.9+
- macOS 14.0+ SDK

### 构建步骤

```bash
# 克隆仓库
git clone https://github.com/your-repo/ByteTunnel.git
cd ByteTunnel

# 构建 Debug 版本
xcodebuild -scheme ByteTunnel -configuration Debug build

# 构建 Release 版本
xcodebuild -scheme ByteTunnel -configuration Release build

# 创建归档
xcodebuild -scheme ByteTunnel -configuration Release archive \
    -archivePath ./build/ByteTunnel.xcarchive
```

### 项目结构

```
ByteTunnel/
├── ByteTunnel/
│   ├── Models/              # 数据模型
│   │   ├── AppState.swift
│   │   ├── ProxyConfig.swift
│   │   ├── ProxyNode.swift
│   │   └── Subscription.swift
│   ├── Views/               # 视图层
│   │   ├── ContentView.swift
│   │   ├── NodesView.swift
│   │   ├── SubscriptionsView.swift
│   │   ├── ConfigsView.swift
│   │   └── ...
│   ├── ViewModels/          # 视图模型
│   │   ├── NodesViewModel.swift
│   │   └── ...
│   ├── Services/            # 服务层
│   │   ├── MihomoProcessService.swift
│   │   ├── ConfigService.swift
│   │   ├── SubscriptionService.swift
│   │   ├── SystemProxyService.swift
│   │   └── ...
│   ├── Utils/               # 工具类
│   │   └── ConfigParser.swift
│   └── Resources/           # 资源文件
│       └── mihomo           # mihomo 内核
├── Scripts/
│   └── download-mihomo.sh   # mihomo 下载脚本
└── ByteTunnel.xcodeproj/
```

## 技术栈

- **UI 框架**: SwiftUI
- **架构模式**: MVVM
- **异步处理**: Swift Concurrency (async/await)
- **网络请求**: URLSession
- **进程管理**: Process
- **系统代理**: networksetup
- **开机自启**: SMAppService

## 未来规划

### v1.1 - 增强功能

- [ ] **规则模式切换**
  - 全局模式
  - 规则模式
  - 直连模式

- [ ] **代理组支持**
  - 显示代理组列表
  - 代理组节点切换

- [ ] **连接统计**
  - 实时流量显示
  - 连接数统计

### v1.2 - 用户体验

- [ ] **菜单栏优化**
  - 快速切换节点
  - 显示当前状态
  - 流量统计

- [ ] **深色模式适配**
  - 完整深色主题支持
  - 自定义主题颜色

- [ ] **多语言支持**
  - 英文界面
  - 繁体中文

### v1.3 - 高级功能

- [ ] **TUN 模式**
  - 全局透明代理
  - 自动路由规则

- [ ] **脚本支持**
  - 自定义规则脚本
  - JavaScript 插件

- [ ] **配置同步**
  - iCloud 同步
  - 导入/导出配置

### v2.0 - 跨平台

- [ ] **iOS 版本**
  - 支持 iOS 17+
  - 与 macOS 版同步

- [ ] **Windows 版本**
  - 支持 Windows 10/11
  - 统一代码库

## 常见问题

<details>
<summary><b>为什么启动后浏览器无法访问？</b></summary>

请确保：
1. mihomo 已成功启动（状态显示为"已连接"）
2. 系统代理已启用
3. 选择的节点可用（可点击测试延迟验证）
</details>

<details>
<summary><b>如何更新 mihomo 内核？</b></summary>

运行项目根目录下的脚本：
```bash
./Scripts/download-mihomo.sh
```
然后重新构建项目。
</details>

<details>
<summary><b>配置文件保存在哪里？</b></summary>

配置文件存储在：
```
~/Library/Application Support/ByteTunnel/
├── configs/           # 配置文件目录
│   ├── *.yaml        # 订阅/导入的配置
│   └── configs.json  # 配置元数据
├── subscriptions.json # 订阅列表
└── logs/             # 日志文件
```
</details>

## 贡献指南

欢迎提交 Issue 和 Pull Request！

1. Fork 本仓库
2. 创建功能分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m 'Add amazing feature'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 创建 Pull Request

## 许可证

本项目基于 [MIT License](LICENSE) 开源。

## 致谢

- [mihomo](https://github.com/MetaCubeX/mihomo) - 强大的代理内核
- [Clash Verge](https://github.com/clash-verge-rev/clash-verge-rev) - 设计灵感参考

---

<div align="center">

**如果这个项目对你有帮助，请给一个 ⭐️ Star！**

</div>
