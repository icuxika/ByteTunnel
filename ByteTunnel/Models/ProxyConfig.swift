import Foundation

struct ProxyConfig: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var path: URL
    var isActive: Bool
    var isFromSubscription: Bool
    var fileSize: Int64?
    var modifiedAt: Date?
    
    init(id: UUID = UUID(), name: String, path: URL, isActive: Bool = false, isFromSubscription: Bool = false, fileSize: Int64? = nil, modifiedAt: Date? = nil) {
        self.id = id
        self.name = name
        self.path = path
        self.isActive = isActive
        self.isFromSubscription = isFromSubscription
        self.fileSize = fileSize
        self.modifiedAt = modifiedAt
    }
    
    var fileSizeDisplay: String {
        guard let size = fileSize else { return "-" }
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: size)
    }
    
    var modifiedAtDisplay: String {
        guard let date = modifiedAt else { return "-" }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, path, isActive, isFromSubscription, fileSize, modifiedAt
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        path = try container.decode(URL.self, forKey: .path)
        isActive = try container.decode(Bool.self, forKey: .isActive)
        isFromSubscription = try container.decodeIfPresent(Bool.self, forKey: .isFromSubscription) ?? false
        fileSize = try container.decodeIfPresent(Int64.self, forKey: .fileSize)
        modifiedAt = try container.decodeIfPresent(Date.self, forKey: .modifiedAt)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(path, forKey: .path)
        try container.encode(isActive, forKey: .isActive)
        try container.encode(isFromSubscription, forKey: .isFromSubscription)
        try container.encodeIfPresent(fileSize, forKey: .fileSize)
        try container.encodeIfPresent(modifiedAt, forKey: .modifiedAt)
    }
}
