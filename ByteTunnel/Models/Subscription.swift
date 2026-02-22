import Foundation

struct Subscription: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var url: String
    var updatedAt: Date?
    var autoUpdate: Bool
    var updateInterval: Int
    
    init(id: UUID = UUID(), name: String, url: String, updatedAt: Date? = nil, autoUpdate: Bool = false, updateInterval: Int = 24) {
        self.id = id
        self.name = name
        self.url = url
        self.updatedAt = updatedAt
        self.autoUpdate = autoUpdate
        self.updateInterval = updateInterval
    }
    
    var lastUpdateDisplay: String {
        guard let updatedAt = updatedAt else { return "从未更新" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: updatedAt, relativeTo: Date())
    }
}
