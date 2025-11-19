import SwiftUI

struct RepositoryListView: View {
    @ObservedObject var viewModel: RepositoryListViewModel
    @State private var token: String = ""

    var body: some View {
        List {
            Section {
                TextField("GitHub Personal Access Token", text: $token)
                    .textInputAutocapitalization(.never)
                    .textContentType(.password)
                Button("Load Repositories") {
                    Task { await viewModel.loadRepositories(token: token) }
                }
                .disabled(token.isEmpty)
            }

            Section {
                ForEach(viewModel.repositories) { repo in
                    NavigationLink(value: repo.id) {
                        RepositoryRow(repository: repo)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Repositories")
        .searchable(text: $viewModel.searchText, placement: .navigationBarDrawer)
        .onChange(of: viewModel.searchText) { _ in
            viewModel.filterRepositories()
        }
        .navigationDestination(for: UUID.self) { id in
            if let repository = viewModel.repositories.first(where: { $0.id == id }) {
                RepositoryDetailView(viewModel: RepositoryDetailViewModel(repository: repository, gitService: viewModel.gitService))
            }
        }
        .overlay(alignment: .bottom) {
            if viewModel.isLoading {
                ProgressView().padding()
            }
        }
        .alert(item: Binding(
            get: { viewModel.error.map { ErrorWrapper(error: $0) } },
            set: { _ in viewModel.error = nil }
        )) { wrapper in
            Alert(title: Text("Git Error"), message: Text(wrapper.error.localizedDescription), dismissButton: .default(Text("OK")))
        }
    }
}

private struct ErrorWrapper: Identifiable {
    let id = UUID()
    let error: Error
}

private struct RepositoryRow: View {
    let repository: Repository

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(repository.displayName)
                .font(.headline)
            if !repository.description.isEmpty {
                Text(repository.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let date = repository.lastSyncedAt {
                Text("Last synced: \(date.formatted(.relative(presentation: .named)))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
