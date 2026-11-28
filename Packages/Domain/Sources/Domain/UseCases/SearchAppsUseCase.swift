import Foundation

public protocol SearchAppsUseCase: Sendable {
    func execute(term: String) async throws -> [AppDetails]
}

public final class DefaultSearchAppsUseCase: SearchAppsUseCase, @unchecked Sendable {
    private let repository: AppDetailsRepository

    public init(repository: AppDetailsRepository) {
        self.repository = repository
    }

    public func execute(term: String) async throws -> [AppDetails] {
        try await repository.searchApps(term: term)
    }
}
