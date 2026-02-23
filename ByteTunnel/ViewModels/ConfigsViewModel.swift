import Foundation
import Combine

@MainActor
@Observable
final class ConfigsViewModel: ObservableObject {
    var appState: AppState?
    
    var configs: [ProxyConfig] = []
    var activeConfig: ProxyConfig?
    var isLoading: Bool = false
    var showImportSheet: Bool = false
    var importUrl: String = ""
    
    func loadConfigs() {
        configs = appState?.configService?.configs ?? []
        activeConfig = appState?.configService?.activeConfig
    }
    
    func importConfig(from url: URL) async -> Bool {
        isLoading = true
        let config = await appState?.configService?.importConfig(from: url)
        if config != nil {
            loadConfigs()
            isLoading = false
            return true
        }
        isLoading = false
        return false
    }
    
    func importConfigFromUrl() async -> Bool {
        guard let url = URL(string: importUrl) else { return false }
        
        isLoading = true
        let config = await appState?.configService?.importConfig(from: url)
        if config != nil {
            importUrl = ""
            showImportSheet = false
            loadConfigs()
            isLoading = false
            return true
        }
        isLoading = false
        return false
    }
    
    func activateConfig(_ config: ProxyConfig) async {
        await appState?.configService?.activateConfig(config)
        loadConfigs()
        appState?.currentConfigName = config.name
    }
    
    func deleteConfig(_ config: ProxyConfig) async {
        await appState?.configService?.deleteConfig(config)
        loadConfigs()
    }
    
    func reloadConfig() async {
        await appState?.configService?.reloadConfig()
    }
}
