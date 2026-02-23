import Foundation
import Combine

@MainActor
@Observable
final class AppState: ObservableObject {
    var isConnected: Bool = false
    var isSystemProxyEnabled: Bool = false
    var isTunModeEnabled: Bool = false
    var isLaunchAtLoginEnabled: Bool = false
    var currentConfigName: String = ""
    var currentNodeName: String = ""
    var currentNodeType: String = ""
    var currentNodeAddress: String = ""
    
    var mihomoProcessService: MihomoProcessService?
    var configService: ConfigService?
    var subscriptionService: SubscriptionService?
    var systemProxyService: SystemProxyService?
    var tunService: TunService?
    var launchAtLoginService: LaunchAtLoginService?
    
    init() {
        setupServices()
    }
    
    private func setupServices() {
        mihomoProcessService = MihomoProcessService()
        configService = ConfigService()
        subscriptionService = SubscriptionService()
        systemProxyService = SystemProxyService()
        tunService = TunService()
        launchAtLoginService = LaunchAtLoginService()
        
        setupCallbacks()
        bindServices()
    }
    
    private func setupCallbacks() {
        subscriptionService?.onConfigImported = { [weak self] configPath in
            Task { [weak self] in
                await self?.handleConfigImported(configPath)
            }
        }
        
        configService?.onConfigActivated = { [weak self] config in
            Task { [weak self] in
                await self?.handleConfigActivated(config)
            }
        }
    }
    
    private func bindServices() {
        Task {
            if let service = mihomoProcessService {
                isConnected = service.isRunning
            }
            if let service = systemProxyService {
                isSystemProxyEnabled = service.isEnabled
            }
            if let service = tunService {
                isTunModeEnabled = service.isEnabled
            }
            if let service = launchAtLoginService {
                isLaunchAtLoginEnabled = service.isEnabled
            }
        }
    }
    
    private func handleConfigImported(_ configPath: URL) async {
        if let config = await configService?.registerSubscriptionConfig(at: configPath, activate: true) {
            currentConfigName = config.name
            print("订阅配置已注册并激活: \(config.name)")
        }
    }
    
    private func handleConfigActivated(_ config: ProxyConfig) async {
        currentConfigName = config.name
        mihomoProcessService?.setConfigPath(config.path)
        
        if isConnected {
            await mihomoProcessService?.stop()
            try? await Task.sleep(nanoseconds: 500_000_000)
            await mihomoProcessService?.start()
            isConnected = mihomoProcessService?.isRunning ?? false
        }
    }
    
    func startMihomo() async {
        if let activeConfig = configService?.activeConfig {
            mihomoProcessService?.setConfigPath(activeConfig.path)
            currentConfigName = activeConfig.name
        }
        
        await mihomoProcessService?.start()
        isConnected = mihomoProcessService?.isRunning ?? false
    }
    
    func stopMihomo() async {
        await mihomoProcessService?.stop()
        isConnected = mihomoProcessService?.isRunning ?? false
    }
    
    func restartMihomo() async {
        await stopMihomo()
        try? await Task.sleep(nanoseconds: 500_000_000)
        await startMihomo()
    }
    
    func toggleSystemProxy() async {
        await systemProxyService?.toggle()
        isSystemProxyEnabled = systemProxyService?.isEnabled ?? false
    }
    
    func toggleTunMode() async {
        await tunService?.toggle()
        isTunModeEnabled = tunService?.isEnabled ?? false
    }
    
    func toggleLaunchAtLogin() {
        launchAtLoginService?.toggle()
        isLaunchAtLoginEnabled = launchAtLoginService?.isEnabled ?? false
    }
}
