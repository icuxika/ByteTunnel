import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = SettingsViewModel()
    
    var body: some View {
        TabView {
            GeneralSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("通用", systemImage: "gear")
                }
            
            NetworkSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("网络", systemImage: "network")
                }
        }
        .frame(width: 450, height: 300)
        .onAppear {
            viewModel.appState = appState
        }
    }
}

struct GeneralSettingsView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Form {
            Section("启动") {
                Toggle("开机自启动", isOn: Binding(
                    get: { appState.isLaunchAtLoginEnabled },
                    set: { _ in appState.toggleLaunchAtLogin() }
                ))
            }
            
            Section("代理") {
                Toggle("TUN 模式", isOn: Binding(
                    get: { appState.isTunModeEnabled },
                    set: { _ in
                        Task {
                            await appState.toggleTunMode()
                        }
                    }
                ))
                
                Text("TUN 模式需要管理员权限")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

struct NetworkSettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var httpPort: String = "7890"
    @State private var socksPort: String = "7891"
    @State private var mixedPort: String = "7892"
    @State private var externalController: String = "127.0.0.1:9090"
    
    var body: some View {
        Form {
            Section("端口设置") {
                HStack {
                    Text("HTTP 端口")
                    Spacer()
                    TextField("", text: $httpPort)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                        .multilineTextAlignment(.trailing)
                }
                
                HStack {
                    Text("SOCKS 端口")
                    Spacer()
                    TextField("", text: $socksPort)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                        .multilineTextAlignment(.trailing)
                }
                
                HStack {
                    Text("混合端口")
                    Spacer()
                    TextField("", text: $mixedPort)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                        .multilineTextAlignment(.trailing)
                }
            }
            
            Section("控制接口") {
                HStack {
                    Text("外部控制器")
                    Spacer()
                    TextField("", text: $externalController)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 150)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}
