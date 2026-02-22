# Checklist

## 阶段一：项目基础架构搭建
- [ ] Item.swift 模板文件已删除
- [ ] 项目目录结构已创建（Models、Views、ViewModels、Services、Utils）
- [ ] ByteTunnelApp.swift 已移除 SwiftData 相关代码
- [ ] 基础 AppModel 和 AppState 已创建

## 阶段二：数据模型定义
- [ ] ProxyNode 模型已创建，包含节点名称、地址、类型、延迟等字段
- [ ] Subscription 模型已创建，包含订阅名称、URL、更新时间等字段
- [ ] ProxyConfig 模型已创建，包含配置名称、路径、是否激活等字段
- [ ] LogEntry 模型已创建，包含时间戳、级别、消息等字段

## 阶段三：服务层实现
- [ ] MihomoProcessService 可启动/停止 mihomo 进程
- [ ] MihomoProcessService 可监控进程状态
- [ ] MihomoProcessService 可重定向进程输出到日志
- [ ] ConfigService 可加载配置文件
- [ ] ConfigService 可热更新配置（通过 REST API）
- [ ] ConfigService 支持多配置文件管理
- [ ] SubscriptionService 可添加/编辑/删除订阅
- [ ] SubscriptionService 可更新订阅（远程获取）
- [ ] SystemProxyService 可设置/移除系统代理
- [ ] SystemProxyService 可检测代理状态
- [ ] TunService 可开启/关闭 TUN 模式
- [ ] LaunchAtLoginService 可设置开机自启动

## 阶段四：ViewModel 层实现
- [ ] MainViewModel 可管理连接状态
- [ ] NodesViewModel 可加载和切换节点
- [ ] SubscriptionsViewModel 可管理订阅列表
- [ ] ConfigsViewModel 可管理配置文件
- [ ] LogsViewModel 可收集和过滤日志
- [ ] SettingsViewModel 可管理应用设置

## 阶段五：视图层实现
- [ ] 主窗口界面可正常显示状态和快速操作
- [ ] 节点列表界面可显示节点并支持切换
- [ ] 订阅管理界面可管理订阅链接
- [ ] 配置管理界面可管理配置文件
- [ ] 日志查看界面可显示实时日志
- [ ] 设置界面可配置各项设置
- [ ] 系统托盘显示图标和快捷菜单

## 阶段六：权限与配置
- [ ] App Sandbox 权限配置正确
- [ ] Network 权限配置正确
- [ ] 应用可正常签名运行

## 阶段七：集成测试
- [ ] 所有功能模块可正常协同工作
- [ ] 应用可正常启动和退出
- [ ] 内存使用正常，无泄漏
