import Foundation
import Combine

@MainActor
@Observable
final class SettingsViewModel: ObservableObject {
    var appState: AppState?
    
    var isLaunchAtLoginEnabled: Bool {
        get { appState?.isLaunchAtLoginEnabled ?? false }
        set { }
    }
    
    var isTunModeEnabled: Bool {
        get { appState?.isTunModeEnabled ?? false }
        set { }
    }
    
    var httpPort: String = "7890"
    var socksPort: String = "7891"
    var mixedPort: String = "7892"
    var externalController: String = "127.0.0.1:9090"
    
    func toggleLaunchAtLogin() {
        appState?.toggleLaunchAtLogin()
    }
    
    func toggleTunMode() async {
        await appState?.toggleTunMode()
    }
    
    func applyNetworkSettings() async {
        if let http = Int(httpPort), let socks = Int(socksPort) {
            appState?.systemProxyService?.setPorts(http: http, socks: socks)
        }
    }
}
