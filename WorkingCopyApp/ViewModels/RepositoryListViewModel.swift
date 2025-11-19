import Foundation

@MainActor
final class RepositoryListViewModel: ObservableObject {
    @Published var repositories: [Repository] = []
    @Published var isLoading = false
    @Published var error: GitServiceError?
    @Published var searchText = ""

    private let gitHubService: GitHubService
    let gitService: GitService
    private var allRepositories: [Repository] = []

    init(gitHubService: GitHubService, gitService: GitService) {
        self.gitHubService = gitHubService
        self.gitService = gitService
    }

    func loadRepositories(token: String) async {
        isLoading = true
        do {
            let repos = try await gitHubService.fetchRepositories(token: token)
            allRepositories = repos
            repositories = repos
        } catch {
            self.error = error as? GitServiceError ?? .networkFailure
        }
        isLoading = false
    }

    func filterRepositories() {
        guard !searchText.isEmpty else {
            repositories = allRepositories
            return
        }

        repositories = allRepositories.filter { repo in
            repo.displayName.localizedCaseInsensitiveContains(searchText)
        }
    }

    func clone(_ repository: Repository) async {
        guard let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            error = .commandFailed("Unable to locate documents folder")
            return
        }

        do {
            let path = try await gitService.clone(repository: repository, destination: documentsURL)
            updateRepository(repository, localPath: path)
        } catch {
            self.error = error as? GitServiceError ?? .commandFailed(error.localizedDescription)
        }
    }

    private func updateRepository(_ repository: Repository, localPath: URL) {
        guard let index = repositories.firstIndex(of: repository) else { return }
        repositories[index].localPath = localPath
        repositories[index].lastSyncedAt = Date()
    }
}
