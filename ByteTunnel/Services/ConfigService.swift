import Foundation
import Combine

@MainActor
@Observable
final class ConfigService: ObservableObject {
    var configs: [ProxyConfig] = []
    var activeConfig: ProxyConfig?
    
    private let configsDirectory: URL
    private let configsFileName = "configs.json"
    
    var onConfigActivated: ((ProxyConfig) -> Void)?
    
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
    
    func registerSubscriptionConfig(at path: URL, activate: Bool = false) async -> ProxyConfig? {
        guard FileManager.default.fileExists(atPath: path.path) else {
            print("配置文件不存在: \(path.path)")
            return nil
        }
        
        do {
            let attrs = try FileManager.default.attributesOfItem(atPath: path.path)
            let fileName = path.lastPathComponent
            
            var config = ProxyConfig(
                name: fileName,
                path: path,
                isActive: false,
                isFromSubscription: true,
                fileSize: attrs[.size] as? Int64,
                modifiedAt: attrs[.modificationDate] as? Date
            )
            
            let shouldActivate = activate || configs.isEmpty
            if shouldActivate {
                config.isActive = true
                configs = configs.map { c in
                    var updated = c
                    updated.isActive = false
                    return updated
                }
                activeConfig = config
            }
            
            if let existingIndex = configs.firstIndex(where: { $0.path == path }) {
                config.id = configs[existingIndex].id
                configs[existingIndex] = config
            } else {
                configs.append(config)
            }
            
            await saveConfigs()
            
            if shouldActivate {
                onConfigActivated?(config)
            }
            
            print("订阅配置已注册: \(path.path)")
            return config
        } catch {
            print("注册配置失败: \(error)")
            return nil
        }
    }
    
    func importConfig(from url: URL, activate: Bool = false) async -> ProxyConfig? {
        do {
            let fileName = url.lastPathComponent.isEmpty ? "config.yaml" : url.lastPathComponent
            var destPath = configsDirectory.appendingPathComponent(fileName)
            
            if url.isFileURL {
                if url.path == destPath.path {
                    return await registerStandaloneConfig(at: url, activate: activate)
                }
                
                if FileManager.default.fileExists(atPath: destPath.path) {
                    var counter = 1
                    let baseName = fileName.replacingOccurrences(of: ".yaml", with: "").replacingOccurrences(of: ".yml", with: "")
                    while FileManager.default.fileExists(atPath: destPath.path) {
                        let newName = "\(baseName)_\(counter).yaml"
                        destPath = configsDirectory.appendingPathComponent(newName)
                        counter += 1
                    }
                }
                try FileManager.default.copyItem(at: url, to: destPath)
            } else {
                var request = URLRequest(url: url)
                request.timeoutInterval = 30
                let (data, response) = try await URLSession.shared.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    print("下载配置失败: 无效响应")
                    return nil
                }
                
                if FileManager.default.fileExists(atPath: destPath.path) {
                    var counter = 1
                    let baseName = fileName.replacingOccurrences(of: ".yaml", with: "").replacingOccurrences(of: ".yml", with: "")
                    while FileManager.default.fileExists(atPath: destPath.path) {
                        let newName = "\(baseName)_\(counter).yaml"
                        destPath = configsDirectory.appendingPathComponent(newName)
                        counter += 1
                    }
                }
                try data.write(to: destPath)
            }
            
            return await registerStandaloneConfig(at: destPath, activate: activate)
        } catch {
            print("导入配置失败: \(error)")
            return nil
        }
    }
    
    func registerStandaloneConfig(at path: URL, activate: Bool = false) async -> ProxyConfig? {
        guard FileManager.default.fileExists(atPath: path.path) else {
            print("配置文件不存在: \(path.path)")
            return nil
        }
        
        do {
            let attrs = try FileManager.default.attributesOfItem(atPath: path.path)
            let fileName = path.lastPathComponent
            
            var config = ProxyConfig(
                name: fileName,
                path: path,
                isActive: false,
                isFromSubscription: false,
                fileSize: attrs[.size] as? Int64,
                modifiedAt: attrs[.modificationDate] as? Date
            )
            
            let shouldActivate = activate || configs.isEmpty
            if shouldActivate {
                config.isActive = true
                configs = configs.map { c in
                    var updated = c
                    updated.isActive = false
                    return updated
                }
                activeConfig = config
            }
            
            if let existingIndex = configs.firstIndex(where: { $0.path == path }) {
                config.id = configs[existingIndex].id
                configs[existingIndex] = config
            } else {
                configs.append(config)
            }
            
            await saveConfigs()
            
            if shouldActivate {
                onConfigActivated?(config)
            }
            
            print("独立配置已注册: \(path.path)")
            return config
        } catch {
            print("注册配置失败: \(error)")
            return nil
        }
    }
    
    func activateConfig(_ config: ProxyConfig) async {
        configs = configs.map { c in
            var updated = c
            updated.isActive = c.id == config.id
            return updated
        }
        activeConfig = configs.first { $0.id == config.id }
        await saveConfigs()
        onConfigActivated?(config)
        print("已激活配置: \(config.name)")
    }
    
    func deleteConfig(_ config: ProxyConfig) async {
        do {
            try FileManager.default.removeItem(at: config.path)
        } catch {
            print("删除配置文件失败: \(error)")
        }
        
        let wasActive = config.isActive
        configs.removeAll { $0.id == config.id }
        
        if wasActive {
            activeConfig = nil
            if let firstConfig = configs.first {
                await activateConfig(firstConfig)
            }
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
