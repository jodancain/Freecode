import Foundation

final class GitHubService {
    private let session: URLSession
    private let decoder = JSONDecoder()

    init(session: URLSession = .shared) {
        self.session = session
        decoder.dateDecodingStrategy = .iso8601
    }

    func fetchRepositories(token: String) async throws -> [Repository] {
        var request = URLRequest(url: URL(string: "https://api.github.com/user/repos")!)
        request.setValue("token \(token)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, 200..<300 ~= httpResponse.statusCode else {
            throw GitServiceError.networkFailure
        }

        let remoteRepos = try decoder.decode([RemoteRepository].self, from: data)
        return remoteRepos.map { repo in
            Repository(
                name: repo.name,
                owner: repo.owner.login,
                description: repo.description ?? "",
                cloneURL: repo.cloneURL,
                defaultBranch: repo.defaultBranch
            )
        }
    }
}

private struct RemoteRepository: Codable {
    let name: String
    let owner: Owner
    let description: String?
    let cloneURL: URL
    let defaultBranch: String

    struct Owner: Codable {
        let login: String
    }

    enum CodingKeys: String, CodingKey {
        case name
        case owner
        case description
        case cloneURL = "clone_url"
        case defaultBranch = "default_branch"
    }
}
