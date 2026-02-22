import Foundation
import Combine

@MainActor
@Observable
final class LogsViewModel: ObservableObject {
    var appState: AppState?
    
    var logEntries: [LogEntry] = []
    var searchText: String = ""
    var selectedLevel: LogLevel?
    var autoScroll: Bool = true
    
    var filteredEntries: [LogEntry] {
        var filtered = logEntries
        
        if let level = selectedLevel {
            filtered = filtered.filter { $0.level == level }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { entry in
                entry.message.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered
    }
    
    func loadLogs() {
        logEntries = appState?.mihomoProcessService?.logEntries ?? []
    }
    
    func clearLogs() {
        appState?.mihomoProcessService?.clearLogs()
        logEntries = []
    }
    
    func exportLogs() -> URL? {
        let content = logEntries.map { entry in
            "[\(entry.timestampDisplay)] [\(entry.level.rawValue)] \(entry.message)"
        }.joined(separator: "\n")
        
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("bytetunnel_logs_\(Date().timeIntervalSince1970).txt")
        
        do {
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("导出日志失败: \(error)")
            return nil
        }
    }
    
    func setLevelFilter(_ level: LogLevel?) {
        selectedLevel = level
    }
}
