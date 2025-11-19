import SwiftUI

struct RepositoryDetailView: View {
    @ObservedObject var viewModel: RepositoryDetailViewModel
    @State private var commitMessage: String = ""

    var body: some View {
        VStack(spacing: 12) {
            CodeEditorView(text: $viewModel.editorText)
                .frame(maxHeight: .infinity)
                .overlay(alignment: .bottomTrailing) {
                    Button("Save") {
                        viewModel.saveEditorContent()
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                }

            HStack {
                TextField("Commit message", text: $commitMessage)
                    .textFieldStyle(.roundedBorder)
                Button("Commit") {
                    Task { await viewModel.commit(message: commitMessage) }
                }
                .disabled(commitMessage.isEmpty)
            }
            .padding(.horizontal)

            HStack(spacing: 16) {
                Button("Stage All") {
                    Task { await viewModel.stageAllChanges() }
                }
                Button("Pull") {
                    Task { await viewModel.pull() }
                }
                Button("Push") {
                    Task { await viewModel.push() }
                }
            }
            .buttonStyle(.bordered)
            .padding(.bottom)
        }
        .navigationTitle(viewModel.repository.displayName)
        .toolbar {
            if viewModel.isPerformingGitAction {
                ProgressView()
            }
        }
        .alert(item: Binding(
            get: { viewModel.error.map { ErrorWrapper(error: $0) } },
            set: { _ in viewModel.error = nil }
        )) { wrapper in
            Alert(title: Text("Git Action Failed"), message: Text(wrapper.error.localizedDescription), dismissButton: .default(Text("OK")))
        }
        .padding(.top)
    }
}

private struct ErrorWrapper: Identifiable {
    let id = UUID()
    let error: Error
}
