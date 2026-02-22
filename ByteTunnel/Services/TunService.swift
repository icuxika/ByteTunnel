import Foundation
import Combine

@MainActor
@Observable
final class TunService: ObservableObject {
    var isEnabled: Bool = false
    
    func enable() async {
        do {
            let apiURL = URL(string: "http://127.0.0.1:9090/configs")!
            var request = URLRequest(url: apiURL)
            request.httpMethod = "PATCH"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let body: [String: Any] = ["tun": ["enable": true]]
            request.httpBody = try? JSONSerialization.data(withJSONObject: body)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 {
                isEnabled = true
                print("TUN 模式已启用")
            }
        } catch {
            print("启用 TUN 模式失败: \(error)")
        }
    }
    
    func disable() async {
        do {
            let apiURL = URL(string: "http://127.0.0.1:9090/configs")!
            var request = URLRequest(url: apiURL)
            request.httpMethod = "PATCH"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let body: [String: Any] = ["tun": ["enable": false]]
            request.httpBody = try? JSONSerialization.data(withJSONObject: body)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 {
                isEnabled = false
                print("TUN 模式已禁用")
            }
        } catch {
            print("禁用 TUN 模式失败: \(error)")
        }
    }
    
    func toggle() async {
        if isEnabled {
            await disable()
        } else {
            await enable()
        }
    }
}
