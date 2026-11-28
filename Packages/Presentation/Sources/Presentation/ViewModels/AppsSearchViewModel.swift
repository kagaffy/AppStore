import Combine
import Domain
import Foundation

/// Search 画面の状態・操作。UIKit / SwiftUI 双方がこの抽象に依存する。
@MainActor
public protocol AppsSearchObservable: AnyObject, ObservableObject {
    var results: [AppsSearchResultModel] { get }
    var isLoading: Bool { get }
    var resultsPublisher: AnyPublisher<[AppsSearchResultModel], Never> { get }

    func searchTextDidChange(_ text: String)
    func clearResults()
}

@MainActor
public final class AppsSearchViewModel: AppsSearchObservable {
    @Published public private(set) var results: [AppsSearchResultModel] = []
    @Published public private(set) var isLoading = false

    public var resultsPublisher: AnyPublisher<[AppsSearchResultModel], Never> {
        $results.eraseToAnyPublisher()
    }

    private let searchApps: SearchAppsUseCase
    private var searchTask: Task<Void, Never>?

    public init(searchApps: SearchAppsUseCase) {
        self.searchApps = searchApps
    }

    public func searchTextDidChange(_ text: String) {
        searchTask?.cancel()
        results = []

        let term = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else {
            isLoading = false
            return
        }

        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            await self?.performSearch(term: term)
        }
    }

    public func clearResults() {
        searchTask?.cancel()
        results = []
        isLoading = false
    }

    private func performSearch(term: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            let apps = try await searchApps.execute(term: term)
            guard !Task.isCancelled else { return }
            results = apps.map(AppsSearchResultModel.init(entity:))
        } catch {
            guard !Task.isCancelled else { return }
            results = []
        }
    }
}
