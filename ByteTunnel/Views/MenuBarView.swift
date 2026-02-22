import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                Button(action: {
                    Task {
                        if appState.isConnected {
                            await appState.stopMihomo()
                        } else {
                            await appState.startMihomo()
                        }
                    }
                }) {
                    HStack {
                        Image(systemName: appState.isConnected ? "stop.fill" : "play.fill")
                        Text(appState.isConnected ? "停止" : "启动")
                    }
                }
                
                Divider()
                
                Button(action: {
                    Task {
                        await appState.toggleSystemProxy()
                    }
                }) {
                    HStack {
                        Image(systemName: appState.isSystemProxyEnabled ? "checkmark" : "circle")
                        Text("系统代理")
                    }
                }
                
                Button(action: {
                    Task {
                        await appState.toggleTunMode()
                    }
                }) {
                    HStack {
                        Image(systemName: appState.isTunModeEnabled ? "checkmark" : "circle")
                        Text("TUN 模式")
                    }
                }
                
                Divider()
                
                Button(action: {
                    appState.toggleLaunchAtLogin()
                }) {
                    HStack {
                        Image(systemName: appState.isLaunchAtLoginEnabled ? "checkmark" : "circle")
                        Text("开机自启动")
                    }
                }
            }
            
            Divider()
            
            Button(action: {
                NSApplication.shared.activate(ignoringOtherApps: true)
                if let window = NSApplication.shared.windows.first {
                    window.makeKeyAndOrderFront(nil)
                }
            }) {
                Text("显示主窗口")
            }
            
            Divider()
            
            Button(action: {
                NSApplication.shared.terminate(nil)
            }) {
                Text("退出")
            }
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
    }
}

#Preview {
    MenuBarView()
        .environmentObject(AppState())
}
