import Combine
import Domain
import Foundation

/// Ranking（Apps / Games 導入）画面の状態・操作。UIKit / SwiftUI 双方がこの抽象に依存する。
@MainActor
public protocol IntroductionObservable: AnyObject, ObservableObject {
    var appsGroups: [AppsGroupModel] { get }
    var appsGroupsPublisher: AnyPublisher<[AppsGroupModel], Never> { get }

    func load()
}

@MainActor
public final class IntroductionViewModel: IntroductionObservable {
    @Published public private(set) var appsGroups: [AppsGroupModel] = []

    public var appsGroupsPublisher: AnyPublisher<[AppsGroupModel], Never> {
        $appsGroups.eraseToAnyPublisher()
    }

    private let fetchAppsGroup: FetchAppsGroupUseCase
    private let charts: [RankingChart]
    private var loadTasks: [Task<Void, Never>] = []

    public init(fetchAppsGroup: FetchAppsGroupUseCase, charts: [RankingChart]) {
        self.fetchAppsGroup = fetchAppsGroup
        self.charts = charts
    }

    public func load() {
        loadTasks.forEach { $0.cancel() }
        loadTasks = []
        appsGroups = []

        for chart in charts {
            let task = Task { [weak self] in
                guard let self else { return }
                do {
                    let entity = try await self.fetchAppsGroup.execute(chart: chart)
                    guard !Task.isCancelled else { return }
                    self.appsGroups.append(AppsGroupModel(entity: entity))
                } catch {
                    // Ranking failures stay quiet (legacy API tolerance).
                }
            }
            loadTasks.append(task)
        }
    }
}
