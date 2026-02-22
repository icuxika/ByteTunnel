import SwiftUI

struct SubscriptionsView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = SubscriptionsViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                
                Button(action: {
                    Task {
                        await viewModel.updateAllSubscriptions()
                    }
                }) {
                    Label("全部更新", systemImage: "arrow.clockwise")
                }
                .disabled(viewModel.subscriptions.isEmpty)
                
                Button(action: {
                    viewModel.showAddSheet = true
                }) {
                    Label("添加订阅", systemImage: "plus")
                }
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))
            
            if viewModel.isLoading {
                ProgressView("加载中...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.subscriptions.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "link.slash")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("暂无订阅")
                        .font(.headline)
                    Button("添加订阅") {
                        viewModel.showAddSheet = true
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(viewModel.subscriptions) { subscription in
                    SubscriptionRowView(
                        subscription: subscription,
                        onUpdate: { sub in
                            Task {
                                _ = await viewModel.updateSubscription(sub)
                            }
                        },
                        onDelete: { sub in
                            Task {
                                await viewModel.deleteSubscription(sub)
                            }
                        }
                    )
                }
            }
        }
        .navigationTitle("订阅")
        .sheet(isPresented: $viewModel.showAddSheet) {
            AddSubscriptionSheet(viewModel: viewModel)
        }
        .onAppear {
            viewModel.appState = appState
            viewModel.loadSubscriptions()
        }
    }
}

struct SubscriptionRowView: View {
    let subscription: Subscription
    let onUpdate: (Subscription) -> Void
    let onDelete: (Subscription) -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "link")
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(subscription.name)
                    .fontWeight(.medium)
                
                Text(subscription.url)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                Text("最后更新: \(subscription.lastUpdateDisplay)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Button(action: { onUpdate(subscription) }) {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.borderless)
                
                Button(action: { onDelete(subscription) }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddSubscriptionSheet: View {
    @ObservedObject var viewModel: SubscriptionsViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("添加订阅")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("订阅名称")
                TextField("输入订阅名称", text: $viewModel.newSubscriptionName)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 300)
                
                Text("订阅链接")
                TextField("输入订阅链接", text: $viewModel.newSubscriptionUrl)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 300)
            }
            
            HStack {
                Button("取消") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Button("添加") {
                    Task {
                        let success = await viewModel.addSubscription()
                        if success {
                            dismiss()
                        }
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(viewModel.newSubscriptionName.isEmpty || viewModel.newSubscriptionUrl.isEmpty)
            }
        }
        .padding()
        .frame(width: 400)
    }
}

#Preview {
    SubscriptionsView()
        .environmentObject(AppState())
}
