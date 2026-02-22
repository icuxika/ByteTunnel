import SwiftUI
import UniformTypeIdentifiers

struct ConfigsView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = ConfigsViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                
                Button(action: {
                    Task {
                        await viewModel.reloadConfig()
                    }
                }) {
                    Label("重载配置", systemImage: "arrow.clockwise")
                }
                .disabled(viewModel.activeConfig == nil)
                
                Button(action: {
                    viewModel.showImportSheet = true
                }) {
                    Label("导入配置", systemImage: "plus")
                }
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))
            
            if viewModel.isLoading {
                ProgressView("加载中...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.configs.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "doc.slash")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("暂无配置")
                        .font(.headline)
                    Button("导入配置") {
                        viewModel.showImportSheet = true
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(viewModel.configs) { config in
                    ConfigRowView(
                        config: config,
                        isActive: config.id == viewModel.activeConfig?.id,
                        onActivate: { c in
                            Task {
                                await viewModel.activateConfig(c)
                            }
                        },
                        onDelete: { c in
                            Task {
                                await viewModel.deleteConfig(c)
                            }
                        }
                    )
                }
            }
        }
        .navigationTitle("配置")
        .sheet(isPresented: $viewModel.showImportSheet) {
            ImportConfigSheet(viewModel: viewModel)
        }
        .onAppear {
            viewModel.appState = appState
            viewModel.loadConfigs()
        }
    }
}

struct ConfigRowView: View {
    let config: ProxyConfig
    let isActive: Bool
    let onActivate: (ProxyConfig) -> Void
    let onDelete: (ProxyConfig) -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isActive ? "checkmark.circle.fill" : "doc.text")
                .foregroundColor(isActive ? .green : .blue)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(config.name)
                        .fontWeight(.medium)
                    
                    if isActive {
                        Text("当前")
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.2))
                            .cornerRadius(4)
                    }
                }
                
                Text(config.path.path)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                HStack(spacing: 16) {
                    Text("大小: \(config.fileSizeDisplay)")
                    Text("修改: \(config.modifiedAtDisplay)")
                }
                .font(.caption2)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Button(action: { onActivate(config) }) {
                    Image(systemName: "checkmark")
                }
                .buttonStyle(.borderless)
                .disabled(isActive)
                
                Button(action: { onDelete(config) }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(.borderless)
                .disabled(isActive)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ImportConfigSheet: View {
    @ObservedObject var viewModel: ConfigsViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showFilePicker = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("导入配置")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("从文件导入")
                Button("选择文件") {
                    showFilePicker = true
                }
                .fileImporter(
                    isPresented: $showFilePicker,
                    allowedContentTypes: [UTType(filenameExtension: "yaml")!, UTType(filenameExtension: "yml")!],
                    allowsMultipleSelection: false
                ) { result in
                    switch result {
                    case .success(let urls):
                        if let url = urls.first {
                            Task {
                                let success = await viewModel.importConfig(from: url)
                                if success {
                                    dismiss()
                                }
                            }
                        }
                    case .failure(let error):
                        print("导入文件失败: \(error)")
                    }
                }
                
                Divider()
                
                Text("从 URL 导入")
                TextField("输入配置文件 URL", text: $viewModel.importUrl)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 300)
            }
            
            HStack {
                Button("取消") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Button("导入") {
                    Task {
                        let success = await viewModel.importConfigFromUrl()
                        if success {
                            dismiss()
                        }
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(viewModel.importUrl.isEmpty)
            }
        }
        .padding()
        .frame(width: 400)
    }
}

#Preview {
    ConfigsView()
        .environmentObject(AppState())
}
