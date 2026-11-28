import Foundation

public protocol FetchAppDetailsUseCase: Sendable {
    func execute(id: String) async throws -> AppDetails?
}

public final class DefaultFetchAppDetailsUseCase: FetchAppDetailsUseCase, @unchecked Sendable {
    private let repository: AppDetailsRepository

    public init(repository: AppDetailsRepository) {
        self.repository = repository
    }

    public func execute(id: String) async throws -> AppDetails? {
        try await repository.fetchAppDetails(id: id)
    }
}
