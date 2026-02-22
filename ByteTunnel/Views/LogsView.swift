import SwiftUI

struct LogsView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = LogsViewModel()
    @State private var searchText = ""
    @State private var selectedLevel: LogLevel?
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TextField("搜索日志...", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)
                
                Picker("日志级别", selection: $selectedLevel) {
                    Text("全部").tag(nil as LogLevel?)
                    ForEach(LogLevel.allCases, id: \.self) { level in
                        Text(level.displayName).tag(level as LogLevel?)
                    }
                }
                .frame(width: 100)
                
                Spacer()
                
                Button(action: {
                    if let url = viewModel.exportLogs() {
                        NSWorkspace.shared.open(url)
                    }
                }) {
                    Label("导出", systemImage: "square.and.arrow.up")
                }
                
                Button(action: {
                    viewModel.clearLogs()
                }) {
                    Label("清空", systemImage: "trash")
                }
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))
            
            if viewModel.filteredEntries.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("暂无日志")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    List(viewModel.filteredEntries) { entry in
                        LogEntryRowView(entry: entry)
                            .id(entry.id)
                    }
                    .onChange(of: viewModel.filteredEntries.count) { _, _ in
                        if viewModel.autoScroll, let lastId = viewModel.filteredEntries.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("日志")
        .onAppear {
            viewModel.appState = appState
            viewModel.loadLogs()
        }
        .onChange(of: searchText) { _, newValue in
            viewModel.searchText = newValue
        }
        .onChange(of: selectedLevel) { _, newValue in
            viewModel.setLevelFilter(newValue)
        }
    }
}

struct LogEntryRowView: View {
    let entry: LogEntry
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(entry.timestampDisplay)
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(.secondary)
                .frame(width: 60, alignment: .leading)
            
            Text(entry.level.displayName)
                .font(.system(.caption2, design: .monospaced))
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .background(levelColor(for: entry.level).opacity(0.2))
                .foregroundColor(levelColor(for: entry.level))
                .cornerRadius(4)
                .frame(width: 60, alignment: .leading)
            
            Text(entry.message)
                .font(.system(.caption, design: .monospaced))
                .textSelection(.enabled)
        }
        .padding(.vertical, 2)
    }
    
    private func levelColor(for level: LogLevel) -> Color {
        switch level {
        case .info: return .blue
        case .warning: return .orange
        case .error: return .red
        case .debug: return .gray
        }
    }
}

#Preview {
    LogsView()
        .environmentObject(AppState())
}
