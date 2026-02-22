import Foundation
import Combine

@MainActor
@Observable
final class MainViewModel: ObservableObject {
    var appState: AppState?
    
    var isConnected: Bool {
        appState?.isConnected ?? false
    }
    
    var isSystemProxyEnabled: Bool {
        appState?.isSystemProxyEnabled ?? false
    }
    
    var isTunModeEnabled: Bool {
        appState?.isTunModeEnabled ?? false
    }
    
    var currentConfigName: String {
        appState?.currentConfigName ?? "未选择配置"
    }
    
    var currentNodeName: String {
        appState?.currentNodeName ?? "未选择节点"
    }
    
    var currentNodeType: String {
        appState?.currentNodeType ?? ""
    }
    
    var currentNodeAddress: String {
        appState?.currentNodeAddress ?? ""
    }
    
    var statusText: String {
        isConnected ? "已连接" : "未连接"
    }
    
    var statusColor: String {
        isConnected ? "green" : "red"
    }
    
    func toggleConnection() async {
        guard let appState = appState else { return }
        
        if isConnected {
            await appState.stopMihomo()
        } else {
            await appState.startMihomo()
        }
    }
    
    func toggleSystemProxy() async {
        await appState?.toggleSystemProxy()
    }
    
    func toggleTunMode() async {
        await appState?.toggleTunMode()
    }
}
