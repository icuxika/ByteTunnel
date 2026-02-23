import Foundation

struct ConfigParser {
    static func parseProxies(from yamlContent: String) -> [ProxyNode] {
        var nodes: [ProxyNode] = []
        
        let lines = yamlContent.split(separator: "\n")
        var inProxiesSection = false
        var currentProxy: [String: String] = [:]
        
        for i in 0..<lines.count {
            let line = String(lines[i])
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)
            
            if trimmedLine.isEmpty { continue }
            if trimmedLine.hasPrefix("#") { continue }
            
            if trimmedLine == "proxies:" {
                inProxiesSection = true
                continue
            }
            
            if inProxiesSection {
                if trimmedLine.hasPrefix("- name:") || trimmedLine.hasPrefix("- name :") {
                    if !currentProxy.isEmpty {
                        if let node = createNode(from: currentProxy) {
                            nodes.append(node)
                        }
                    }
                    currentProxy = [:]
                    
                    let nameValue = extractValue(from: trimmedLine, key: "name")
                    currentProxy["name"] = decodeUnicodeEscapes(nameValue)
                } else if trimmedLine.hasPrefix("type:") {
                    let value = extractSimpleValue(from: trimmedLine, key: "type")
                    currentProxy["type"] = value
                } else if trimmedLine.hasPrefix("server:") {
                    let value = extractSimpleValue(from: trimmedLine, key: "server")
                    currentProxy["server"] = value
                } else if trimmedLine.hasPrefix("port:") {
                    let value = extractSimpleValue(from: trimmedLine, key: "port")
                    currentProxy["port"] = value
                } else if !line.hasPrefix(" ") && !line.hasPrefix("\t") && !trimmedLine.hasPrefix("-") {
                    if !currentProxy.isEmpty {
                        if let node = createNode(from: currentProxy) {
                            nodes.append(node)
                        }
                        currentProxy = [:]
                    }
                    inProxiesSection = false
                }
            }
        }
        
        if !currentProxy.isEmpty {
            if let node = createNode(from: currentProxy) {
                nodes.append(node)
            }
        }
        
        print("解析到 \(nodes.count) 个节点")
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
    
    private static func decodeUnicodeEscapes(_ string: String) -> String {
        var result = string
        
        let pattern = "\\\\U([0-9A-Fa-f]{1,8})"
        
        while let range = result.range(of: pattern, options: .regularExpression) {
            let escapeSequence = String(result[range])
            let hexCode = escapeSequence
                .replacingOccurrences(of: "\\U", with: "")
            
            if let codePoint = UInt32(hexCode, radix: 16),
               let scalar = UnicodeScalar(codePoint) {
                result.replaceSubrange(range, with: String(scalar))
            } else {
                break
            }
        }
        
        result = result.replacingOccurrences(of: "\\u{", with: "\\U", options: .regularExpression)
        
        let lowerPattern = "\\\\u([0-9A-Fa-f]{4})"
        while let range = result.range(of: lowerPattern, options: .regularExpression) {
            let escapeSequence = String(result[range])
            let hexCode = escapeSequence
                .replacingOccurrences(of: "\\u", with: "")
            
            if let codePoint = UInt32(hexCode, radix: 16),
               let scalar = UnicodeScalar(codePoint) {
                result.replaceSubrange(range, with: String(scalar))
            } else {
                break
            }
        }
        
        return result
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
        var result = line
        
        if let range = result.range(of: "- \(key):") {
            result.removeSubrange(range)
        } else if let range = result.range(of: "-\(key):") {
            result.removeSubrange(range)
        }
        
        return result.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\"", with: "")
    }
    
    private static func extractSimpleValue(from line: String, key: String) -> String {
        var result = line
        
        if let range = result.range(of: "\(key):") {
            result.removeSubrange(range)
        }
        
        return result.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\"", with: "")
    }
}
