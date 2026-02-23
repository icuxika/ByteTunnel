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
                        onEdit: { c in
                            viewModel.openEditor(for: c)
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
        .sheet(isPresented: $viewModel.showEditorSheet) {
            ConfigEditorSheet(viewModel: viewModel)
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
    let onEdit: (ProxyConfig) -> Void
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
                    
                    if config.isFromSubscription {
                        Text("订阅")
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.orange.opacity(0.2))
                            .cornerRadius(4)
                    } else {
                        Text("本地")
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.purple.opacity(0.2))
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
                Button(action: { onEdit(config) }) {
                    Image(systemName: "pencil")
                }
                .buttonStyle(.borderless)
                .help("编辑配置")
                
                Button(action: { onActivate(config) }) {
                    Image(systemName: "checkmark")
                }
                .buttonStyle(.borderless)
                .disabled(isActive)
                .help("激活配置")
                
                Button(action: { onDelete(config) }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(.borderless)
                .disabled(isActive)
                .help("删除配置")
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

struct ConfigEditorSheet: View {
    @ObservedObject var viewModel: ConfigsViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("编辑配置: \(viewModel.editingConfig?.name ?? "")")
                        .font(.headline)
                    
                    if let config = viewModel.editingConfig, config.isFromSubscription {
                        Text("此配置来自订阅，更新订阅后修改会被覆盖")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
                
                Spacer()
                
                if viewModel.isSaving {
                    ProgressView()
                        .scaleEffect(0.5)
                }
                
                Button("取消") {
                    viewModel.closeEditor()
                }
                .keyboardShortcut(.cancelAction)
                
                Button("保存") {
                    Task {
                        let success = await viewModel.saveConfigContent()
                        if success {
                            viewModel.closeEditor()
                        }
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(viewModel.isSaving)
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))
            
            Divider()
            
            TextEditor(text: $viewModel.configContent)
                .font(.system(.body, design: .monospaced))
                .padding(8)
                .background(Color(NSColor.textBackgroundColor))
        }
        .frame(width: 700, height: 500)
    }
}

#Preview {
    ConfigsView()
        .environmentObject(AppState())
}
