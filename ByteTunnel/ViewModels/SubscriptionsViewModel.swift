import Foundation
import Combine

@MainActor
@Observable
final class SubscriptionsViewModel: ObservableObject {
    var appState: AppState?
    
    var subscriptions: [Subscription] = []
    var isLoading: Bool = false
    var showAddSheet: Bool = false
    var editingSubscription: Subscription?
    
    var newSubscriptionName: String = ""
    var newSubscriptionUrl: String = ""
    
    func loadSubscriptions() {
        subscriptions = appState?.subscriptionService?.subscriptions ?? []
    }
    
    func addSubscription() async -> Bool {
        guard !newSubscriptionName.isEmpty, !newSubscriptionUrl.isEmpty else {
            return false
        }
        
        let success = await appState?.subscriptionService?.addSubscription(
            name: newSubscriptionName,
            url: newSubscriptionUrl
        ) ?? false
        
        if success {
            newSubscriptionName = ""
            newSubscriptionUrl = ""
            showAddSheet = false
            loadSubscriptions()
        }
        
        return success
    }
    
    func updateSubscription(_ subscription: Subscription) async -> Bool {
        let success = await appState?.subscriptionService?.refreshSubscription(subscription) ?? false
        if success {
            loadSubscriptions()
        }
        return success
    }
    
    func deleteSubscription(_ subscription: Subscription) async {
        await appState?.subscriptionService?.deleteSubscription(subscription)
        loadSubscriptions()
    }
    
    func updateAllSubscriptions() async {
        isLoading = true
        
        await withTaskGroup(of: Void.self) { group in
            for subscription in subscriptions {
                group.addTask {
                    _ = await self.updateSubscription(subscription)
                }
            }
        }
        
        isLoading = false
    }
}
