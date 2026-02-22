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
        
        bindServices()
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
    
    func startMihomo() async {
        await mihomoProcessService?.start()
        isConnected = mihomoProcessService?.isRunning ?? false
    }
    
    func stopMihomo() async {
        await mihomoProcessService?.stop()
        isConnected = mihomoProcessService?.isRunning ?? false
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
