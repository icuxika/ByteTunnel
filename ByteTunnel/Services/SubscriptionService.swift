import Foundation
import Combine

@MainActor
@Observable
final class SubscriptionService: ObservableObject {
    var subscriptions: [Subscription] = []
    
    private let subscriptionsFile: URL
    private let configsDirectory: URL
    
    var onConfigImported: ((URL) -> Void)?
    
    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("ByteTunnel", isDirectory: true)
        subscriptionsFile = appSupport.appendingPathComponent("subscriptions.json")
        configsDirectory = appSupport.appendingPathComponent("configs", isDirectory: true)
        
        Task {
            await loadSubscriptions()
        }
    }
    
    func loadSubscriptions() async {
        guard FileManager.default.fileExists(atPath: subscriptionsFile.path) else {
            return
        }
        
        do {
            let data = try Data(contentsOf: subscriptionsFile)
            subscriptions = try JSONDecoder().decode([Subscription].self, from: data)
        } catch {
            print("加载订阅列表失败: \(error)")
        }
    }
    
    func saveSubscriptions() async {
        do {
            let data = try JSONEncoder().encode(subscriptions)
            try data.write(to: subscriptionsFile)
        } catch {
            print("保存订阅列表失败: \(error)")
        }
    }
    
    func addSubscription(name: String, url: String) async -> URL? {
        var subscription = Subscription(name: name, url: url)
        
        guard let configPath = await updateSubscription(&subscription) else {
            return nil
        }
        
        subscriptions.append(subscription)
        await saveSubscriptions()
        
        onConfigImported?(configPath)
        
        return configPath
    }
    
    func updateSubscription(_ subscription: inout Subscription) async -> URL? {
        guard let url = URL(string: subscription.url) else {
            print("无效的订阅 URL")
            return nil
        }
        
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 30
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                print("订阅更新失败: 无效响应")
                return nil
            }
            
            try FileManager.default.createDirectory(at: configsDirectory, withIntermediateDirectories: true)
            
            let fileName = "\(subscription.name.replacingOccurrences(of: " ", with: "_")).yaml"
            let configPath = configsDirectory.appendingPathComponent(fileName)
            try data.write(to: configPath)
            
            subscription.updatedAt = Date()
            
            print("订阅配置已保存到: \(configPath.path)")
            return configPath
        } catch {
            print("更新订阅失败: \(error)")
            return nil
        }
    }
    
    func deleteSubscription(_ subscription: Subscription) async {
        let fileName = "\(subscription.name.replacingOccurrences(of: " ", with: "_")).yaml"
        let configPath = configsDirectory.appendingPathComponent(fileName)
        
        try? FileManager.default.removeItem(at: configPath)
        
        subscriptions.removeAll { $0.id == subscription.id }
        await saveSubscriptions()
    }
    
    func refreshSubscription(_ subscription: Subscription) async -> URL? {
        guard let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) else {
            return nil
        }
        
        var updated = subscription
        guard let configPath = await updateSubscription(&updated) else {
            return nil
        }
        
        subscriptions[index] = updated
        await saveSubscriptions()
        
        onConfigImported?(configPath)
        
        return configPath
    }
}
