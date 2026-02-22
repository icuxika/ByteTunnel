import Foundation
import Combine

@MainActor
@Observable
final class SystemProxyService: ObservableObject {
    var isEnabled: Bool = false
    
    private var httpPort: Int = 7890
    private var socksPort: Int = 7891
    
    func setPorts(http: Int, socks: Int) {
        self.httpPort = http
        self.socksPort = socks
    }
    
    func enable() async {
        let networkServices = await getNetworkServices()
        
        for service in networkServices {
            await setProxy(for: service, httpPort: httpPort, socksPort: socksPort, enabled: true)
        }
        
        isEnabled = true
    }
    
    func disable() async {
        let networkServices = await getNetworkServices()
        
        for service in networkServices {
            await setProxy(for: service, httpPort: httpPort, socksPort: socksPort, enabled: false)
        }
        
        isEnabled = false
    }
    
    func toggle() async {
        if isEnabled {
            await disable()
        } else {
            await enable()
        }
    }
    
    private func getNetworkServices() async -> [String] {
        let task = Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/sbin/networksetup")
            process.arguments = ["-listallnetworkservices"]
            
            let pipe = Pipe()
            process.standardOutput = pipe
            
            do {
                try process.run()
                process.waitUntilExit()
                
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8) ?? ""
                
                var services = output.split(separator: "\n").map(String.init)
                if !services.isEmpty {
                    services.removeFirst()
                }
                return services.filter { !$0.contains("*") }
            } catch {
                print("获取网络服务列表失败: \(error)")
                return []
            }
        }
        
        return await task.value
    }
    
    private func setProxy(for service: String, httpPort: Int, socksPort: Int, enabled: Bool) async {
        let task = Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/sbin/networksetup")
            
            if enabled {
                process.arguments = ["-setwebproxy", service, "127.0.0.1", "\(httpPort)"]
            } else {
                process.arguments = ["-setwebproxystate", service, "off"]
            }
            
            do {
                try process.run()
                process.waitUntilExit()
            } catch {
                print("设置 HTTP 代理失败 (\(service)): \(error)")
            }
            
            let process2 = Process()
            process2.executableURL = URL(fileURLWithPath: "/usr/sbin/networksetup")
            
            if enabled {
                process2.arguments = ["-setsecurewebproxy", service, "127.0.0.1", "\(httpPort)"]
            } else {
                process2.arguments = ["-setsecurewebproxystate", service, "off"]
            }
            
            do {
                try process2.run()
                process2.waitUntilExit()
            } catch {
                print("设置 HTTPS 代理失败 (\(service)): \(error)")
            }
            
            let process3 = Process()
            process3.executableURL = URL(fileURLWithPath: "/usr/sbin/networksetup")
            
            if enabled {
                process3.arguments = ["-setsocksfirewallproxy", service, "127.0.0.1", "\(socksPort)"]
            } else {
                process3.arguments = ["-setsocksfirewallproxystate", service, "off"]
            }
            
            do {
                try process3.run()
                process3.waitUntilExit()
            } catch {
                print("设置 SOCKS 代理失败 (\(service)): \(error)")
            }
        }
        
        await task.value
    }
    
    func checkProxyStatus() async {
        let services = await getNetworkServices()
        guard let firstService = services.first else {
            isEnabled = false
            return
        }
        
        let task = Task.detached(priority: .userInitiated) {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/sbin/networksetup")
            process.arguments = ["-getwebproxy", firstService]
            
            let pipe = Pipe()
            process.standardOutput = pipe
            
            do {
                try process.run()
                process.waitUntilExit()
                
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8) ?? ""
                return output.contains("Enabled: Yes")
            } catch {
                return false
            }
        }
        
        isEnabled = await task.value
    }
}
