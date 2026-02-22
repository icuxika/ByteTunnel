import Foundation

struct ProxyNode: Identifiable, Hashable {
    let id: UUID
    var name: String
    var type: String
    var server: String
    var port: Int
    var latency: Int?
    var isSelected: Bool
    
    init(id: UUID = UUID(), name: String, type: String, server: String, port: Int, latency: Int? = nil, isSelected: Bool = false) {
        self.id = id
        self.name = name
        self.type = type
        self.server = server
        self.port = port
        self.latency = latency
        self.isSelected = isSelected
    }
    
    var displayAddress: String {
        "\(server):\(port)"
    }
    
    var latencyDisplay: String {
        guard let latency = latency else { return "-" }
        return "\(latency)ms"
    }
}
