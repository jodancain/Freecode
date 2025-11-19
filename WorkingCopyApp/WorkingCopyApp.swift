import SwiftUI

@main
struct WorkingCopyApp: App {
    @StateObject private var coordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                RepositoryListView(viewModel: coordinator.repositoryListViewModel)
            }
            .environmentObject(coordinator)
        }
    }
}

final class AppCoordinator: ObservableObject {
    private let gitHubService = GitHubService()
    private let gitService = GitService()

    lazy var repositoryListViewModel: RepositoryListViewModel = {
        RepositoryListViewModel(gitHubService: gitHubService, gitService: gitService)
    }()
}
