import Foundation

struct Repository: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let owner: String
    let description: String
    let cloneURL: URL
    let defaultBranch: String
    var localPath: URL?
    var lastSyncedAt: Date?

    init(id: UUID = UUID(), name: String, owner: String, description: String, cloneURL: URL, defaultBranch: String, localPath: URL? = nil, lastSyncedAt: Date? = nil) {
        self.id = id
        self.name = name
        self.owner = owner
        self.description = description
        self.cloneURL = cloneURL
        self.defaultBranch = defaultBranch
        self.localPath = localPath
        self.lastSyncedAt = lastSyncedAt
    }

    var displayName: String {
        "\(owner)/\(name)"
    }
}
