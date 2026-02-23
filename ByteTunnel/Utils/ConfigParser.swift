import Foundation

struct ConfigParser {
    static func parseProxies(from yamlContent: String) -> [ProxyNode] {
        var nodes: [ProxyNode] = []
        
        let lines = yamlContent.split(separator: "\n")
        var inProxiesSection = false
        var currentProxy: [String: String] = [:]
        var indentLevel = 0
        
        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)
            
            if trimmedLine.isEmpty { continue }
            
            if trimmedLine.hasPrefix("#") { continue }
            
            if trimmedLine == "proxies:" {
                inProxiesSection = true
                indentLevel = countLeadingSpaces(String(line))
                continue
            }
            
            if inProxiesSection {
                let currentIndent = countLeadingSpaces(String(line))
                
                if currentIndent == indentLevel && !line.contains(": ") {
                    if trimmedLine.hasSuffix(":") && !trimmedLine.hasPrefix("-") {
                        inProxiesSection = false
                        continue
                    }
                }
                
                if currentIndent <= indentLevel && !line.hasPrefix(" ") {
                    inProxiesSection = false
                    continue
                }
                
                if line.hasPrefix("  - name:") || line.hasPrefix("  - name :") {
                    if !currentProxy.isEmpty {
                        if let node = createNode(from: currentProxy) {
                            nodes.append(node)
                        }
                    }
                    currentProxy = [:]
                    
                    let nameValue = extractValue(from: trimmedLine, key: "name")
                    currentProxy["name"] = nameValue
                } else if line.hasPrefix("    ") || line.hasPrefix("\t\t") {
                    let cleanLine = line.trimmingCharacters(in: .whitespaces)
                    if cleanLine.contains(":") {
                        let parts = cleanLine.split(separator: ":", maxSplits: 1)
                        if parts.count == 2 {
                            let key = parts[0].trimmingCharacters(in: .whitespaces)
                            let value = parts[1].trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\"", with: "")
                            currentProxy[key] = value
                        }
                    }
                }
            }
        }
        
        if !currentProxy.isEmpty {
            if let node = createNode(from: currentProxy) {
                nodes.append(node)
            }
        }
        
        return nodes.sorted { $0.name < $1.name }
    }
    
    static func parseProxies(from fileURL: URL) -> [ProxyNode] {
        do {
            let content = try String(contentsOf: fileURL, encoding: .utf8)
            return parseProxies(from: content)
        } catch {
            print("读取配置文件失败: \(error)")
            return []
        }
    }
    
    private static func countLeadingSpaces(_ line: String) -> Int {
        var count = 0
        for char in line {
            if char == " " {
                count += 1
            } else {
                break
            }
        }
        return count
    }
    
    private static func createNode(from dict: [String: String]) -> ProxyNode? {
        guard let name = dict["name"], !name.isEmpty else { return nil }
        
        let type = dict["type"] ?? "unknown"
        let server = dict["server"] ?? ""
        let port = Int(dict["port"] ?? "0") ?? 0
        
        return ProxyNode(
            name: name,
            type: type,
            server: server,
            port: port,
            latency: nil,
            isSelected: false
        )
    }
    
    private static func extractValue(from line: String, key: String) -> String {
        let pattern = "- \(key):"
        var result = line
        
        if let range = result.range(of: pattern) {
            result.removeSubrange(range)
        }
        
        return result.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\"", with: "")
    }
}
