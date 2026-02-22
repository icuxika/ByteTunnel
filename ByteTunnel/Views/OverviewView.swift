import SwiftUI

struct OverviewView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                StatusHeaderView()
                    .environmentObject(appState)
                
                QuickActionsView()
                    .environmentObject(appState)
                
                CurrentInfoView()
                    .environmentObject(appState)
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("概览")
    }
}

struct StatusHeaderView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: appState.isConnected ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 48))
                .foregroundColor(appState.isConnected ? .green : .red)
            
            Text(appState.isConnected ? "已连接" : "未连接")
                .font(.title)
                .fontWeight(.semibold)
            
            if !appState.currentNodeName.isEmpty {
                Text("当前节点: \(appState.currentNodeName)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }
}

struct QuickActionsView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("快速操作")
                .font(.headline)
            
            HStack(spacing: 16) {
                QuickActionButton(
                    title: appState.isConnected ? "停止" : "启动",
                    icon: appState.isConnected ? "stop.fill" : "play.fill",
                    color: appState.isConnected ? .red : .green
                ) {
                    Task {
                        if appState.isConnected {
                            await appState.stopMihomo()
                        } else {
                            await appState.startMihomo()
                        }
                    }
                }
                
                QuickActionButton(
                    title: "系统代理",
                    icon: appState.isSystemProxyEnabled ? "checkmark.circle.fill" : "circle",
                    color: appState.isSystemProxyEnabled ? .green : .gray
                ) {
                    Task {
                        await appState.toggleSystemProxy()
                    }
                }
                
                QuickActionButton(
                    title: "TUN 模式",
                    icon: appState.isTunModeEnabled ? "checkmark.circle.fill" : "circle",
                    color: appState.isTunModeEnabled ? .green : .gray
                ) {
                    Task {
                        await appState.toggleTunMode()
                    }
                }
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

struct CurrentInfoView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("当前信息")
                .font(.headline)
            
            VStack(spacing: 8) {
                InfoRow(label: "配置文件", value: appState.currentConfigName.isEmpty ? "未选择" : appState.currentConfigName)
                InfoRow(label: "当前节点", value: appState.currentNodeName.isEmpty ? "未选择" : appState.currentNodeName)
                InfoRow(label: "节点类型", value: appState.currentNodeType.isEmpty ? "-" : appState.currentNodeType)
                InfoRow(label: "节点地址", value: appState.currentNodeAddress.isEmpty ? "-" : appState.currentNodeAddress)
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(12)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .leading)
            Text(value)
                .fontWeight(.medium)
            Spacer()
        }
    }
}

#Preview {
    OverviewView()
        .environmentObject(AppState())
}
