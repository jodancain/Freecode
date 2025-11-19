import Foundation

@MainActor
final class RepositoryDetailViewModel: ObservableObject {
    @Published var repository: Repository
    @Published var editorText: String = ""
    @Published var isPerformingGitAction = false
    @Published var error: GitServiceError?

    private let gitService: GitService
    private let fileManager = FileManager.default

    init(repository: Repository, gitService: GitService) {
        self.repository = repository
        self.gitService = gitService
        loadInitialContent()
    }

    func stageAllChanges() async {
        guard let path = repository.localPath else {
            error = .repositoryNotCloned
            return
        }

        await performGitAction { try await gitService.stageAll(at: path) }
    }

    func commit(message: String) async {
        guard let path = repository.localPath else {
            error = .repositoryNotCloned
            return
        }

        await performGitAction { try await gitService.commit(message: message, at: path) }
    }

    func push() async {
        guard let path = repository.localPath else {
            error = .repositoryNotCloned
            return
        }

        await performGitAction { try await gitService.push(at: path) }
    }

    func pull() async {
        guard let path = repository.localPath else {
            error = .repositoryNotCloned
            return
        }

        await performGitAction { try await gitService.pull(at: path) }
    }

    private func performGitAction(_ action: @escaping () async throws -> Void) async {
        isPerformingGitAction = true
        do {
            try await action()
            repository.lastSyncedAt = Date()
        } catch {
            self.error = error as? GitServiceError ?? .commandFailed(error.localizedDescription)
        }
        isPerformingGitAction = false
    }

    private func loadInitialContent() {
        guard let localPath = repository.localPath else { return }
        let readme = localPath.appending(path: "README.md")
        if let data = try? Data(contentsOf: readme), let text = String(data: data, encoding: .utf8) {
            editorText = text
        }
    }

    func saveEditorContent() {
        guard let localPath = repository.localPath else { return }
        let readme = localPath.appending(path: "README.md")
        do {
            try editorText.data(using: .utf8)?.write(to: readme)
        } catch {
            self.error = .commandFailed("Failed to save file")
        }
    }
}
