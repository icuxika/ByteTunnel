import Foundation
import Combine

@MainActor
@Observable
final class ConfigService: ObservableObject {
    var configs: [ProxyConfig] = []
    var activeConfig: ProxyConfig?
    
    private let configsDirectory: URL
    private let configsFileName = "configs.json"
    
    init() {
        configsDirectory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("ByteTunnel", isDirectory: true)
            .appendingPathComponent("configs", isDirectory: true)
        
        Task {
            await loadConfigs()
        }
    }
    
    func loadConfigs() async {
        do {
            try FileManager.default.createDirectory(at: configsDirectory, withIntermediateDirectories: true)
        } catch {
            print("创建配置目录失败: \(error)")
        }
        
        let configFile = configsDirectory.appendingPathComponent(configsFileName)
        guard FileManager.default.fileExists(atPath: configFile.path) else {
            return
        }
        
        do {
            let data = try Data(contentsOf: configFile)
            configs = try JSONDecoder().decode([ProxyConfig].self, from: data)
            activeConfig = configs.first { $0.isActive }
        } catch {
            print("加载配置列表失败: \(error)")
        }
    }
    
    func saveConfigs() async {
        let configFile = configsDirectory.appendingPathComponent(configsFileName)
        do {
            let data = try JSONEncoder().encode(configs)
            try data.write(to: configFile)
        } catch {
            print("保存配置列表失败: \(error)")
        }
    }
    
    func importConfig(from url: URL) async -> Bool {
        do {
            let fileName = url.lastPathComponent
            let destPath = configsDirectory.appendingPathComponent(fileName)
            
            if url.isFileURL {
                try FileManager.default.copyItem(at: url, to: destPath)
            } else {
                let data = try Data(contentsOf: url)
                try data.write(to: destPath)
            }
            
            let attrs = try FileManager.default.attributesOfItem(atPath: destPath.path)
            let config = ProxyConfig(
                name: fileName,
                path: destPath,
                isActive: false,
                fileSize: attrs[.size] as? Int64,
                modifiedAt: attrs[.modificationDate] as? Date
            )
            
            configs.append(config)
            await saveConfigs()
            return true
        } catch {
            print("导入配置失败: \(error)")
            return false
        }
    }
    
    func activateConfig(_ config: ProxyConfig) async {
        configs = configs.map { c in
            var updated = c
            updated.isActive = c.id == config.id
            return updated
        }
        activeConfig = config
        await saveConfigs()
    }
    
    func deleteConfig(_ config: ProxyConfig) async {
        do {
            try FileManager.default.removeItem(at: config.path)
        } catch {
            print("删除配置文件失败: \(error)")
        }
        
        configs.removeAll { $0.id == config.id }
        if activeConfig?.id == config.id {
            activeConfig = nil
        }
        await saveConfigs()
    }
    
    func reloadConfig() async {
        guard let activeConfig = activeConfig else { return }
        
        let apiURL = URL(string: "http://127.0.0.1:9090/configs")!
        var request = URLRequest(url: apiURL)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: String] = ["path": activeConfig.path.path]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 {
                print("配置热更新成功")
            }
        } catch {
            print("配置热更新失败: \(error)")
        }
    }
}
