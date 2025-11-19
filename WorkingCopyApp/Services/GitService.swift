import Foundation

enum GitServiceError: Error, LocalizedError {
    case repositoryNotCloned
    case commandFailed(String)
    case networkFailure

    var errorDescription: String? {
        switch self {
        case .repositoryNotCloned:
            return "Repository has not been cloned to the device."
        case .commandFailed(let message):
            return "Git command failed: \(message)"
        case .networkFailure:
            return "Network request failed. Check your connection and token."
        }
    }
}

final class GitService {
    private let fileManager = FileManager.default

    func clone(repository: Repository, destination: URL) async throws -> URL {
        try createDirectoryIfNeeded(at: destination)
        let repoFolder = destination.appending(path: repository.name)
        let arguments = ["clone", repository.cloneURL.absoluteString, repoFolder.path()]
        try await runGit(arguments)
        return repoFolder
    }

    func pull(at path: URL) async throws {
        try await runGit(["-C", path.path(), "pull"])
    }

    func push(at path: URL) async throws {
        try await runGit(["-C", path.path(), "push"])
    }

    func stageAll(at path: URL) async throws {
        try await runGit(["-C", path.path(), "add", "."])
    }

    func commit(message: String, at path: URL) async throws {
        try await runGit(["-C", path.path(), "commit", "-m", message])
    }

    private func createDirectoryIfNeeded(at url: URL) throws {
        if !fileManager.fileExists(atPath: url.path()) {
            try fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }

    @discardableResult
    private func runGit(_ arguments: [String]) async throws -> String {
        let process = Process()
        process.launchPath = "/usr/bin/env"
        process.arguments = ["git"] + arguments

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe

        return try await withCheckedThrowingContinuation { continuation in
            process.terminationHandler = { process in
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let message = String(data: data, encoding: .utf8) ?? ""
                if process.terminationStatus == 0 {
                    continuation.resume(returning: message)
                } else {
                    continuation.resume(throwing: GitServiceError.commandFailed(message))
                }
            }

            do {
                try process.run()
            } catch {
                continuation.resume(throwing: GitServiceError.commandFailed(error.localizedDescription))
            }
        }
    }
}
