import Foundation
import Combine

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
                    .onChange(of: searchText) { _, newValue in
                        viewModel.searchText = newValue
                    }
                
                Spacer()
                
                Button(action: {
                    Task {
                        await viewModel.loadNodes()
                    }
                }) {
                    Label("刷新", systemImage: "arrow.clockwise")
                }
                
                if appState.isConnected {
                    Button(action: {
                        Task {
                            await viewModel.testAllLatency()
                        }
                    }) {
                        if viewModel.isTestingLatency {
                            ProgressView()
                                .frame(width: 16, height: 16)
                        } else {
                            Label("测试延迟", systemImage: "speedometer")
                        }
                    }
                    .disabled(viewModel.isTestingLatency)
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
                    Text("请先添加订阅或导入配置文件")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(viewModel.filteredNodes) { node in
                    NodeRowView(
                        node: node,
                        isConnected: appState.isConnected,
                        isTesting: viewModel.isTestingLatency,
                        onSelect: { selectedNode in
                            Task {
                                await viewModel.selectNode(selectedNode)
                            }
                        },
                        onTestLatency: { selectedNode in
                            Task {
                                _ = await viewModel.testLatency(for: selectedNode)
                            }
                        }
                    )
                    .tag(node)
                }
            }
        }
        .navigationTitle("节点")
        .onAppear {
            viewModel.appState = appState
            viewModel.isConnected = appState.isConnected
            Task {
                await viewModel.loadNodes()
            }
        }
        .onChange(of: appState.isConnected) { _, newValue in
            viewModel.isConnected = newValue
            Task {
                await viewModel.loadNodes()
            }
        }
        .onChange(of: appState.currentConfigName) { _, newValue in
            if !newValue.isEmpty {
                viewModel.nodes = []
                Task {
                    await viewModel.loadNodes()
                }
            }
        }
    }
}

struct NodeRowView: View {
    let node: ProxyNode
    let isConnected: Bool
    let isTesting: Bool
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
                if let latency = node.latency {
                    HStack(spacing: 2) {
                        Image(systemName: latencyIcon(for: latency))
                            .foregroundColor(latencyColor(for: latency))
                        Text("\(latency)ms")
                            .font(.caption)
                            .foregroundColor(latencyColor(for: latency))
                    }
                    .frame(width: 60, alignment: .trailing)
                } else if isTesting {
                    ProgressView()
                        .frame(width: 12, height: 12)
                        .frame(width: 60, alignment: .trailing)
                } else {
                    Text("-")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(width: 60, alignment: .trailing)
                }
                
                if isConnected {
                    Button(action: { onTestLatency(node) }) {
                        if isTesting {
                            ProgressView()
                                .frame(width: 12, height: 12)
                        } else {
                            Image(systemName: "speedometer")
                        }
                    }
                    .buttonStyle(.borderless)
                    .disabled(isTesting)
                }
                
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
    
    private func latencyColor(for latency: Int) -> Color {
        if latency < 100 { return .green }
        if latency < 300 { return .orange }
        return .red
    }
    
    private func latencyIcon(for latency: Int) -> String {
        if latency < 100 { return "bolt.fill" }
        if latency < 300 { return "antenna.radiowaves.left.and.right" }
        return "antenna.radiowaves.left.and.right"
    }
}

#Preview {
    NodesView()
        .environmentObject(AppState())
}
