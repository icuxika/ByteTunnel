import Foundation
import Combine
import Network

@MainActor
@Observable
final class NodesViewModel: ObservableObject {
    var appState: AppState?
    
    var nodes: [ProxyNode] = []
    var selectedNode: ProxyNode?
    var isLoading: Bool = false
    var isTestingLatency: Bool = false
    var searchText: String = ""
    var isConnected: Bool = false
    
    var filteredNodes: [ProxyNode] {
        if searchText.isEmpty {
            return nodes
        }
        return nodes.filter { node in
            node.name.localizedCaseInsensitiveContains(searchText) ||
            node.server.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    func loadNodes() async {
        guard let activeConfig = appState?.configService?.activeConfig else {
            nodes = []
            return
        }
        
        isLoading = true
        
        if isConnected {
            await loadNodesFromAPI(configPath: activeConfig.path)
        } else {
            loadNodesFromConfigFile(configPath: activeConfig.path)
        }
        
        isLoading = false
    }
    
    private func loadNodesFromAPI(configPath: URL) async {
        do {
            let apiURL = URL(string: "http://127.0.0.1:9090/proxies")!
            let (data, _) = try await URLSession.shared.data(from: apiURL)
            
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let proxies = json?["proxies"] as? [String: [String: Any]] ?? [:]
            
            var loadedNodes: [ProxyNode] = []
            
            for (name, info) in proxies {
                guard let type = info["type"] as? String,
                      let server = info["server"] as? String,
                      let port = info["port"] as? Int else { continue }
                
                var latency: Int? = nil
                if let history = info["history"] as? [[String: Any]] {
                    latency = history.last?["delay"] as? Int
                }
                
                let isSelected = (info["now"] as? String) != nil
                
                let node = ProxyNode(
                    name: name,
                    type: type,
                    server: server,
                    port: port,
                    latency: latency,
                    isSelected: isSelected
                )
                
                loadedNodes.append(node)
            }
            
            if !loadedNodes.isEmpty {
                nodes = loadedNodes
                selectedNode = loadedNodes.first { $0.isSelected }
            } else {
                loadNodesFromConfigFile(configPath: configPath)
            }
        } catch {
            print("从 API 加载节点失败: \(error)，回退到配置文件解析")
            loadNodesFromConfigFile(configPath: configPath)
        }
    }
    
    private func loadNodesFromConfigFile(configPath: URL) {
        let parsedNodes = ConfigParser.parseProxies(from: configPath)
        nodes = parsedNodes
        selectedNode = nil
        print("从配置文件加载了 \(parsedNodes.count) 个节点")
    }
    
    func selectNode(_ node: ProxyNode) async {
        guard isConnected else {
            nodes = nodes.map { n in
                var updated = n
                updated.isSelected = n.id == node.id
                return updated
            }
            selectedNode = node
            appState?.currentNodeName = node.name
            appState?.currentNodeType = node.type
            appState?.currentNodeAddress = node.displayAddress
            return
        }
        
        do {
            let apiURL = URL(string: "http://127.0.0.1:9090/proxies")!
            var request = URLRequest(url: apiURL)
            request.httpMethod = "PUT"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let body: [String: String] = ["name": node.name]
            request.httpBody = try? JSONSerialization.data(withJSONObject: body)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 {
                nodes = nodes.map { n in
                    var updated = n
                    updated.isSelected = n.id == node.id
                    return updated
                }
                selectedNode = node
                appState?.currentNodeName = node.name
                appState?.currentNodeType = node.type
                appState?.currentNodeAddress = node.displayAddress
                print("已切换到节点: \(node.name)")
            }
        } catch {
            print("切换节点失败: \(error)")
        }
    }
    
    func testLatency(for node: ProxyNode) async -> Int? {
        if isConnected {
            return await testLatencyViaAPI(for: node)
        } else {
            return await testConnectivityDirectly(for: node)
        }
    }
    
    private func testLatencyViaAPI(for node: ProxyNode) async -> Int? {
        do {
            let encodedName = node.name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? node.name
            let apiURL = URL(string: "http://127.0.0.1:9090/proxies/\(encodedName)/delay?timeout=5000&url=https://www.gstatic.com/generate_204")!
            let (data, _) = try await URLSession.shared.data(from: apiURL)
            
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let delay = json?["delay"] as? Int
            
            if let delay = delay, let index = nodes.firstIndex(where: { $0.id == node.id }) {
                nodes[index] = ProxyNode(
                    id: node.id,
                    name: node.name,
                    type: node.type,
                    server: node.server,
                    port: node.port,
                    latency: delay,
                    isSelected: node.isSelected
                )
            }
            
            return delay
        } catch {
            print("测试节点延迟失败: \(error)")
            return nil
        }
    }
    
    private func testConnectivityDirectly(for node: ProxyNode) async -> Int? {
        return await withCheckedContinuation { continuation in
            let startTime = Date()
            
            guard let port = NWEndpoint.Port(rawValue: UInt16(node.port)) else {
                continuation.resume(returning: nil)
                return
            }
            
            let connection = NWConnection(
                to: NWEndpoint.HostPort(
                    host: NWEndpoint.Host(node.server),
                    port: port
                ),
                using: .tcp
            )
            
            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    let latency = Int(Date().timeIntervalSince(startTime) * 1000)
                    connection.cancel()
                    
                    Task { @MainActor in
                        if let index = self.nodes.firstIndex(where: { $0.id == node.id }) {
                            self.nodes[index] = ProxyNode(
                                id: node.id,
                                name: node.name,
                                type: node.type,
                                server: node.server,
                                port: node.port,
                                latency: latency,
                                isSelected: node.isSelected
                            )
                        }
                    }
                    
                    continuation.resume(returning: latency)
                    
                case .failed(let error):
                    connection.cancel()
                    print("连接失败: \(error)")
                    continuation.resume(returning: nil)
                    
                case .cancelled:
                    continuation.resume(returning: nil)
                    
                default:
                    break
                }
            }
            
            connection.start(queue: .global())
            
            DispatchQueue.global().asyncAfter(deadline: .now() + 5) {
                if connection.state != .ready && connection.state != .cancelled {
                    connection.cancel()
                    continuation.resume(returning: nil)
                }
            }
        }
    }
    
    func testAllLatency() async {
        isTestingLatency = true
        
        await withTaskGroup(of: Void.self) { group in
            for node in nodes {
                group.addTask {
                    _ = await self.testLatency(for: node)
                }
            }
        }
        
        isTestingLatency = false
    }
}
