import Foundation
import ServiceManagement
import Combine

@MainActor
@Observable
final class LaunchAtLoginService: ObservableObject {
    var isEnabled: Bool = false
    
    init() {
        checkStatus()
    }
    
    func checkStatus() {
        if #available(macOS 13.0, *) {
            isEnabled = SMAppService.mainApp.status == .enabled
        } else {
            isEnabled = SMLoginItemSetEnabled("com.icuxika.ByteTunnel" as CFString, true)
        }
    }
    
    func enable() {
        if #available(macOS 13.0, *) {
            do {
                try SMAppService.mainApp.register()
                isEnabled = true
                print("开机自启动已启用")
            } catch {
                print("启用开机自启动失败: \(error)")
            }
        } else {
            let success = SMLoginItemSetEnabled("com.icuxika.ByteTunnel" as CFString, true)
            isEnabled = success
        }
    }
    
    func disable() {
        if #available(macOS 13.0, *) {
            do {
                try SMAppService.mainApp.unregister()
                isEnabled = false
                print("开机自启动已禁用")
            } catch {
                print("禁用开机自启动失败: \(error)")
            }
        } else {
            let success = SMLoginItemSetEnabled("com.icuxika.ByteTunnel" as CFString, false)
            isEnabled = !success
        }
    }
    
    func toggle() {
        if isEnabled {
            disable()
        } else {
            enable()
        }
    }
}
