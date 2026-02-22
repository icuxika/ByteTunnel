import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedSidebarItem: SidebarItem = .overview
    
    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selectedSidebarItem)
        } detail: {
            switch selectedSidebarItem {
            case .overview:
                OverviewView()
            case .nodes:
                NodesView()
            case .subscriptions:
                SubscriptionsView()
            case .configs:
                ConfigsView()
            case .logs:
                LogsView()
            }
        }
        .frame(minWidth: 800, minHeight: 500)
    }
}

enum SidebarItem: String, CaseIterable, Identifiable {
    case overview = "概览"
    case nodes = "节点"
    case subscriptions = "订阅"
    case configs = "配置"
    case logs = "日志"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .overview: return "house"
        case .nodes: return "network"
        case .subscriptions: return "link"
        case .configs: return "doc.text"
        case .logs: return "list.bullet.rectangle"
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
