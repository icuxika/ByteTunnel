import SwiftUI

struct NodesView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = NodesViewModel()
    @State private var searchText = ""
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TextField("搜索节点...", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)
                
                Spacer()
                
                Button(action: {
                    Task {
                        await viewModel.loadNodes()
                    }
                }) {
                    Label("刷新", systemImage: "arrow.clockwise")
                }
                
                Button(action: {
                    Task {
                        await viewModel.testAllLatency()
                    }
                }) {
                    Label("测试延迟", systemImage: "speedometer")
                }
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))
            
            if viewModel.isLoading {
                ProgressView("加载中...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.filteredNodes.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "network.slash")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("暂无节点")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(viewModel.filteredNodes) { node in
                    NodeRowView(node: node, onSelect: { selectedNode in
                        Task {
                            await viewModel.selectNode(selectedNode)
                        }
                    }, onTestLatency: { selectedNode in
                        Task {
                            _ = await viewModel.testLatency(for: selectedNode)
                        }
                    })
                    .tag(node)
                }
            }
        }
        .navigationTitle("节点")
        .onAppear {
            viewModel.appState = appState
            Task {
                await viewModel.loadNodes()
            }
        }
        .onChange(of: searchText) { _, newValue in
            viewModel.searchText = newValue
        }
    }
}

struct NodeRowView: View {
    let node: ProxyNode
    let onSelect: (ProxyNode) -> Void
    let onTestLatency: (ProxyNode) -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: node.isSelected ? "checkmark.circle.fill" : "circle")
                .foregroundColor(node.isSelected ? .green : .gray)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(node.name)
                        .fontWeight(.medium)
                    
                    Text(node.type.uppercased())
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(4)
                }
                
                Text(node.displayAddress)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Text(node.latencyDisplay)
                    .font(.caption)
                    .foregroundColor(latencyColor(for: node.latency))
                    .frame(width: 50, alignment: .trailing)
                
                Button(action: { onTestLatency(node) }) {
                    Image(systemName: "speedometer")
                }
                .buttonStyle(.borderless)
                
                Button(action: { onSelect(node) }) {
                    Image(systemName: "checkmark")
                }
                .buttonStyle(.borderless)
                .disabled(node.isSelected)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            onSelect(node)
        }
    }
    
    private func latencyColor(for latency: Int?) -> Color {
        guard let latency = latency else { return .secondary }
        if latency < 100 { return .green }
        if latency < 300 { return .orange }
        return .red
    }
}

#Preview {
    NodesView()
        .environmentObject(AppState())
}
