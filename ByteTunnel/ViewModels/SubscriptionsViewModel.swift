import Foundation
import Combine

@MainActor
@Observable
final class SubscriptionsViewModel: ObservableObject {
    @ObservationIgnored var appState: AppState?
    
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
        
        isLoading = true
        
        if let configPath = await appState?.subscriptionService?.addSubscription(
            name: newSubscriptionName,
            url: newSubscriptionUrl
        ) {
            newSubscriptionName = ""
            newSubscriptionUrl = ""
            showAddSheet = false
            loadSubscriptions()
            isLoading = false
            return true
        }
        
        isLoading = false
        return false
    }
    
    func updateSubscription(_ subscription: Subscription) async -> Bool {
        isLoading = true
        let success = await appState?.subscriptionService?.refreshSubscription(subscription) != nil
        if success {
            loadSubscriptions()
        }
        isLoading = false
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
                    _ = await self.appState?.subscriptionService?.refreshSubscription(subscription)
                }
            }
        }
        
        loadSubscriptions()
        isLoading = false
    }
}
