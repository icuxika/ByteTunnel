import Foundation
import Combine

@MainActor
@Observable
final class MihomoProcessService: ObservableObject {
    var isRunning: Bool = false
    var logEntries: [LogEntry] = []
    
    private var process: Process?
    private var logPipe: Pipe?
    private var configPath: URL?
    
    private let maxLogEntries = 1000
    
    func setConfigPath(_ path: URL) {
        self.configPath = path
    }
    
    func start() async {
        guard !isRunning else { return }
        
        let executablePath = Bundle.main.bundleURL.appendingPathComponent("Contents/MacOS/mihomo")
        
        guard FileManager.default.fileExists(atPath: executablePath.path) else {
            addLog(level: .error, message: "mihomo 可执行文件不存在: \(executablePath.path)")
            return
        }
        
        process = Process()
        process?.executableURL = executablePath
        
        var arguments: [String] = []
        if let configPath = configPath {
            arguments.append("-f")
            arguments.append(configPath.path)
        }
        process?.arguments = arguments
        
        logPipe = Pipe()
        process?.standardOutput = logPipe
        process?.standardError = logPipe
        
        let logHandler = logPipe?.fileHandleForReading
        logHandler?.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            guard !data.isEmpty else { return }
            let output = String(data: data, encoding: .utf8) ?? ""
            Task { @MainActor [weak self] in
                self?.parseLogOutput(output)
            }
        }
        
        do {
            addLog(level: .info, message: "正在启动 mihomo...")
            try process?.run()
            isRunning = true
            addLog(level: .info, message: "mihomo 已启动")
        } catch {
            addLog(level: .error, message: "启动 mihomo 失败: \(error.localizedDescription)")
        }
    }
    
    func stop() async {
        guard isRunning, let process = process else { return }
        
        addLog(level: .info, message: "正在停止 mihomo...")
        process.terminate()
        self.process = nil
        isRunning = false
        addLog(level: .info, message: "mihomo 已停止")
    }
    
    private func parseLogOutput(_ output: String) {
        let lines = output.split(separator: "\n", omittingEmptySubsequences: true)
        for line in lines {
            let level: LogLevel
            let lowercased = line.lowercased()
            if lowercased.contains("error") || lowercased.contains("fatal") {
                level = .error
            } else if lowercased.contains("warn") {
                level = .warning
            } else if lowercased.contains("debug") {
                level = .debug
            } else {
                level = .info
            }
            addLog(level: level, message: String(line))
        }
    }
    
    private func addLog(level: LogLevel, message: String) {
        let entry = LogEntry(level: level, message: message)
        logEntries.append(entry)
        
        if logEntries.count > maxLogEntries {
            logEntries.removeFirst(logEntries.count - maxLogEntries)
        }
    }
    
    func clearLogs() {
        logEntries.removeAll()
    }
}
