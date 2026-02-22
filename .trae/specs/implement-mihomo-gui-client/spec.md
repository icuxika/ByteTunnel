# ByteTunnel 跨平台桌面代理客户端 Spec

## Why
用户需要一个图形化的代理客户端来管理 mihomo 核心，实现便捷的订阅管理、节点切换、系统代理控制等功能，提升代理使用体验。

## What Changes
- 创建完整的应用架构（MVVM 模式）
- 实现主窗口与系统托盘界面
- 实现 mihomo 进程管理模块（启动/停止）
- 实现配置文件管理模块（加载/热更新/多配置支持）
- 实现订阅链接管理模块
- 实现节点列表与切换功能
- 实现系统代理控制模块
- 实现日志查看模块
- 实现 TUN 模式控制
- 实现开机自启动功能
- **BREAKING** 移除模板代码（Item.swift 等）

## Impact
- Affected specs: 核心功能模块、用户界面、系统权限
- Affected code: ByteTunnelApp.swift, ContentView.swift, Item.swift（将被移除）

## ADDED Requirements

### Requirement: 应用架构
系统 SHALL 采用 MVVM 架构模式组织代码，确保可维护性和可测试性。

#### Scenario: 项目结构
- **WHEN** 开发者查看项目结构
- **THEN** 应看到清晰的目录结构：Models、Views、ViewModels、Services、Utils 等

### Requirement: 主窗口界面
系统 SHALL 提供主窗口界面，展示代理状态和核心控制功能。

#### Scenario: 主窗口显示
- **WHEN** 用户启动应用
- **THEN** 显示主窗口，包含状态指示器、快速操作按钮、当前节点信息

### Requirement: 系统托盘
系统 SHALL 提供系统托盘图标，支持快速访问常用功能。

#### Scenario: 托盘图标
- **WHEN** 应用运行时
- **THEN** 在系统托盘显示图标，点击显示快捷菜单

### Requirement: Mihomo 进程管理
系统 SHALL 提供启动和停止 mihomo 核心进程的功能。

#### Scenario: 启动 mihomo
- **WHEN** 用户点击启动按钮
- **THEN** 系统启动 mihomo 进程并更新状态指示

#### Scenario: 停止 mihomo
- **WHEN** 用户点击停止按钮
- **THEN** 系统停止 mihomo 进程并更新状态指示

### Requirement: 配置文件管理
系统 SHALL 支持加载、热更新和多配置文件管理。

#### Scenario: 加载配置
- **WHEN** 用户选择配置文件
- **THEN** 系统加载配置并应用到 mihomo

#### Scenario: 热更新配置
- **WHEN** 用户修改配置后点击重载
- **THEN** 系统热更新配置无需重启 mihomo

#### Scenario: 多配置支持
- **WHEN** 用户管理多个配置文件
- **THEN** 系统保存配置列表并支持快速切换

### Requirement: 订阅链接管理
系统 SHALL 支持添加、编辑、删除和更新订阅链接。

#### Scenario: 添加订阅
- **WHEN** 用户输入订阅链接并保存
- **THEN** 系统保存订阅信息并自动获取节点列表

#### Scenario: 更新订阅
- **WHEN** 用户点击更新订阅
- **THEN** 系统从订阅链接获取最新配置

### Requirement: 节点切换
系统 SHALL 支持查看节点列表并切换当前使用的节点。

#### Scenario: 查看节点列表
- **WHEN** 用户打开节点列表
- **THEN** 显示所有可用节点及其状态

#### Scenario: 切换节点
- **WHEN** 用户选择一个节点
- **THEN** 系统切换到该节点并更新配置

### Requirement: 系统代理控制
系统 SHALL 支持开启和关闭系统代理。

#### Scenario: 开启系统代理
- **WHEN** 用户开启系统代理开关
- **THEN** 系统配置 HTTP/SOCKS 代理设置

#### Scenario: 关闭系统代理
- **WHEN** 用户关闭系统代理开关
- **THEN** 系统移除代理设置

### Requirement: 日志查看
系统 SHALL 提供日志查看功能。

#### Scenario: 查看日志
- **WHEN** 用户打开日志面板
- **THEN** 显示 mihomo 运行日志，支持实时滚动

### Requirement: TUN 模式支持
系统 SHALL 支持 TUN 模式的开启和关闭。

#### Scenario: 开启 TUN 模式
- **WHEN** 用户开启 TUN 模式
- **THEN** 系统请求权限并配置 TUN 接口

#### Scenario: 关闭 TUN 模式
- **WHEN** 用户关闭 TUN 模式
- **THEN** 系统移除 TUN 接口配置

### Requirement: 开机自启动
系统 SHALL 支持设置开机自启动。

#### Scenario: 启用自启动
- **WHEN** 用户启用开机自启动
- **THEN** 系统注册登录项

#### Scenario: 禁用自启动
- **WHEN** 用户禁用开机自启动
- **THEN** 系统移除登录项

## MODIFIED Requirements
无

## REMOVED Requirements

### Requirement: 模板代码
**Reason**: 项目模板生成的示例代码（Item.swift 等）不适用于代理客户端
**Migration**: 删除 Item.swift，替换为实际业务模型
