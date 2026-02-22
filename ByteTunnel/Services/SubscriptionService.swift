import Foundation
import Combine

@MainActor
@Observable
final class SubscriptionService: ObservableObject {
    var subscriptions: [Subscription] = []
    
    private let subscriptionsFile: URL
    
    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("ByteTunnel", isDirectory: true)
        subscriptionsFile = appSupport.appendingPathComponent("subscriptions.json")
        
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
    
    func addSubscription(name: String, url: String) async -> Bool {
        var subscription = Subscription(name: name, url: url)
        
        let success = await updateSubscription(&subscription)
        if success {
            subscriptions.append(subscription)
            await saveSubscriptions()
        }
        return success
    }
    
    func updateSubscription(_ subscription: inout Subscription) async -> Bool {
        guard let url = URL(string: subscription.url) else {
            print("无效的订阅 URL")
            return false
        }
        
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 30
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                print("订阅更新失败: 无效响应")
                return false
            }
            
            let configsDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
                .appendingPathComponent("ByteTunnel", isDirectory: true)
                .appendingPathComponent("configs", isDirectory: true)
            
            try FileManager.default.createDirectory(at: configsDir, withIntermediateDirectories: true)
            
            let fileName = "\(subscription.name.replacingOccurrences(of: " ", with: "_")).yaml"
            let configPath = configsDir.appendingPathComponent(fileName)
            try data.write(to: configPath)
            
            subscription.updatedAt = Date()
            return true
        } catch {
            print("更新订阅失败: \(error)")
            return false
        }
    }
    
    func deleteSubscription(_ subscription: Subscription) async {
        subscriptions.removeAll { $0.id == subscription.id }
        await saveSubscriptions()
    }
    
    func refreshSubscription(_ subscription: Subscription) async -> Bool {
        guard let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) else {
            return false
        }
        
        var updated = subscription
        let success = await updateSubscription(&updated)
        if success {
            subscriptions[index] = updated
            await saveSubscriptions()
        }
        return success
    }
}
