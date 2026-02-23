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
    var showEditorSheet: Bool = false
    var importUrl: String = ""
    var editingConfig: ProxyConfig?
    var configContent: String = ""
    var isSaving: Bool = false
    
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
    
    func openEditor(for config: ProxyConfig) {
        editingConfig = config
        loadConfigContent()
        showEditorSheet = true
    }
    
    func loadConfigContent() {
        guard let config = editingConfig else { return }
        
        do {
            configContent = try String(contentsOf: config.path, encoding: .utf8)
        } catch {
            print("加载配置文件失败: \(error)")
            configContent = ""
        }
    }
    
    func saveConfigContent() async -> Bool {
        guard let config = editingConfig else { return false }
        
        isSaving = true
        
        do {
            try configContent.write(to: config.path, atomically: true, encoding: .utf8)
            
            if appState?.configService?.activeConfig?.id == config.id {
                await reloadConfig()
            }
            
            isSaving = false
            return true
        } catch {
            print("保存配置文件失败: \(error)")
            isSaving = false
            return false
        }
    }
    
    func closeEditor() {
        showEditorSheet = false
        editingConfig = nil
        configContent = ""
    }
}
