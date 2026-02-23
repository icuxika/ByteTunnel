import Foundation
import Combine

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
                
                let latency = info["history"] as? [[String: Any]]
                let lastDelay = latency?.last?["delay"] as? Int
                
                let isSelected = (info["now"] as? String) != nil
                
                let node = ProxyNode(
                    name: name,
                    type: type,
                    server: server,
                    port: port,
                    latency: lastDelay,
                    isSelected: isSelected
                )
                
                loadedNodes.append(node)
            }
            
            if !loadedNodes.isEmpty {
                nodes = loadedNodes.sorted { $0.name < $1.name }
                selectedNode = nodes.first { $0.isSelected }
                print("从 API 加载了 \(loadedNodes.count) 个节点")
            } else {
                print("API 返回空节点列表，回退到配置文件解析")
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
            let apiURL = URL(string: "http://127.0.0.1:9090/proxies/GLOBAL")!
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
        guard isConnected else {
            print("mihomo 未运行，无法测试延迟")
            return nil
        }
        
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
    
    func testAllLatency() async {
        guard isConnected else {
            print("mihomo 未运行，无法测试延迟")
            return
        }
        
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
