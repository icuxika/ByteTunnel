# Tasks

## 阶段一：项目基础架构搭建
- [x] Task 1: 清理模板代码并建立项目架构
  - [x] SubTask 1.1: 删除 Item.swift 模板文件
  - [x] SubTask 1.2: 创建项目目录结构（Models、Views、ViewModels、Services、Utils）
  - [x] SubTask 1.3: 更新 ByteTunnelApp.swift 移除 SwiftData 相关代码
  - [x] SubTask 1.4: 创建基础 AppModel 和 AppState

## 阶段二：数据模型定义
- [x] Task 2: 创建核心数据模型
  - [x] SubTask 2.1: 创建 ProxyNode 模型（节点信息）
  - [x] SubTask 2.2: 创建 Subscription 模型（订阅信息）
  - [x] SubTask 2.3: 创建 ProxyConfig 模型（配置文件信息）
  - [x] SubTask 2.4: 创建 LogEntry 模型（日志条目）

## 阶段三：服务层实现
- [x] Task 3: 实现 MihomoProcessService（进程管理服务）
  - [x] SubTask 3.1: 创建进程启动/停止逻辑
  - [x] SubTask 3.2: 实现进程状态监控
  - [x] SubTask 3.3: 实现进程输出重定向到日志

- [x] Task 4: 实现 ConfigService（配置管理服务）
  - [x] SubTask 4.1: 实现配置文件加载
  - [x] SubTask 4.2: 实现配置热更新（REST API 调用）
  - [x] SubTask 4.3: 实现多配置文件管理
  - [x] SubTask 4.4: 实现配置文件持久化存储

- [x] Task 5: 实现 SubscriptionService（订阅管理服务）
  - [x] SubTask 5.1: 实现订阅链接添加/编辑/删除
  - [x] SubTask 5.2: 实现订阅更新（远程获取）
  - [x] SubTask 5.3: 实现订阅数据持久化

- [x] Task 6: 实现 SystemProxyService（系统代理服务）
  - [x] SubTask 6.1: 实现系统代理设置（macOS networksetup）
  - [x] SubTask 6.2: 实现代理状态检测
  - [x] SubTask 6.3: 实现代理开关切换

- [x] Task 7: 实现 TunService（TUN 模式服务）
  - [x] SubTask 7.1: 实现 TUN 模式配置
  - [x] SubTask 7.2: 实现权限请求处理
  - [x] SubTask 7.3: 实现 TUN 模式开关

- [x] Task 8: 实现 LaunchAtLoginService（开机自启动服务）
  - [x] SubTask 8.1: 实现登录项注册/注销
  - [x] SubTask 8.2: 实现自启动状态管理

## 阶段四：ViewModel 层实现
- [x] Task 9: 创建 MainViewModel（主窗口视图模型）
  - [x] SubTask 9.1: 实现连接状态管理
  - [x] SubTask 9.2: 实现快速操作命令绑定
  - [x] SubTask 9.3: 实现当前节点信息展示

- [x] Task 10: 创建 NodesViewModel（节点管理视图模型）
  - [x] SubTask 10.1: 实现节点列表加载
  - [x] SubTask 10.2: 实现节点选择与切换
  - [x] SubTask 10.3: 实现节点延迟测试

- [x] Task 11: 创建 SubscriptionsViewModel（订阅管理视图模型）
  - [x] SubTask 11.1: 实现订阅列表管理
  - [x] SubTask 11.2: 实现订阅添加/编辑/删除
  - [x] SubTask 11.3: 实现订阅更新操作

- [x] Task 12: 创建 ConfigsViewModel（配置管理视图模型）
  - [x] SubTask 12.1: 实现配置文件列表管理
  - [x] SubTask 12.2: 实现配置切换
  - [x] SubTask 12.3: 实现配置导入/导出

- [x] Task 13: 创建 LogsViewModel（日志视图模型）
  - [x] SubTask 13.1: 实现日志收集
  - [x] SubTask 13.2: 实现日志过滤
  - [x] SubTask 13.3: 实现日志导出

- [x] Task 14: 创建 SettingsViewModel（设置视图模型）
  - [x] SubTask 14.1: 实现开机自启动设置
  - [x] SubTask 14.2: 实现 TUN 模式设置
  - [x] SubTask 14.3: 实现其他偏好设置

## 阶段五：视图层实现
- [x] Task 15: 实现主窗口界面
  - [x] SubTask 15.1: 创建 MainWindow 视图
  - [x] SubTask 15.2: 创建 SidebarView（侧边栏导航）
  - [x] SubTask 15.3: 创建 StatusHeaderView（状态头部）
  - [x] SubTask 15.4: 创建 QuickActionsView（快速操作）

- [x] Task 16: 实现节点列表界面
  - [x] SubTask 16.1: 创建 NodesView 视图
  - [x] SubTask 16.2: 创建 NodeRowView（节点行）
  - [x] SubTask 16.3: 创建 NodeDetailView（节点详情）

- [x] Task 17: 实现订阅管理界面
  - [x] SubTask 17.1: 创建 SubscriptionsView 视图
  - [x] SubTask 17.2: 创建 SubscriptionRowView（订阅行）
  - [x] SubTask 17.3: 创建 AddSubscriptionSheet（添加订阅弹窗）

- [x] Task 18: 实现配置管理界面
  - [x] SubTask 18.1: 创建 ConfigsView 视图
  - [x] SubTask 18.2: 创建 ConfigRowView（配置行）
  - [x] SubTask 18.3: 创建 ImportConfigSheet（导入配置弹窗）

- [x] Task 19: 实现日志查看界面
  - [x] SubTask 19.1: 创建 LogsView 视图
  - [x] SubTask 19.2: 实现日志滚动列表
  - [x] SubTask 19.3: 实现日志过滤控件

- [x] Task 20: 实现设置界面
  - [x] SubTask 20.1: 创建 SettingsView 视图
  - [x] SubTask 20.2: 创建 GeneralSettingsView（通用设置）
  - [x] SubTask 20.3: 创建 NetworkSettingsView（网络设置）

- [x] Task 21: 实现系统托盘
  - [x] SubTask 21.1: 创建 MenuBarExtra 托盘图标
  - [x] SubTask 21.2: 实现托盘菜单（快速切换节点）
  - [x] SubTask 21.3: 实现托盘状态指示

## 阶段六：权限与配置
- [x] Task 22: 配置应用权限
  - [x] SubTask 22.1: 配置 App Sandbox 权限
  - [x] SubTask 22.2: 配置 Network Client/Server 权限
  - [x] SubTask 22.3: 配置 Hardened Runtime 权限

## 阶段七：集成测试与优化
- [x] Task 23: 功能集成与测试
  - [x] SubTask 23.1: 验证所有功能模块集成
  - [x] SubTask 23.2: 修复发现的问题
  - [x] SubTask 23.3: 性能优化

# Task Dependencies
- [Task 2] depends on [Task 1]
- [Task 3-8] can run in parallel, depend on [Task 2]
- [Task 9-14] can run in parallel, depend on [Task 3-8]
- [Task 15-21] can run in parallel, depend on [Task 9-14]
- [Task 22] depends on [Task 15-21]
- [Task 23] depends on [Task 22]
