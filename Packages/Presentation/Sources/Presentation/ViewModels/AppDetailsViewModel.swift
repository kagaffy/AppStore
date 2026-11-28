import Combine
import Domain
import Foundation

/// App 詳細画面の状態・操作。UIKit / SwiftUI 双方がこの抽象に依存する。
@MainActor
public protocol AppDetailsObservable: AnyObject, ObservableObject {
    var appID: String { get }
    var appDetails: AppDetailsModel? { get }
    var reviews: [ReviewModel] { get }
    var appDetailsPublisher: AnyPublisher<AppDetailsModel?, Never> { get }
    var reviewsPublisher: AnyPublisher<[ReviewModel], Never> { get }

    func load()
}

@MainActor
public final class AppDetailsViewModel: AppDetailsObservable {
    @Published public private(set) var appDetails: AppDetailsModel?
    @Published public private(set) var reviews: [ReviewModel] = []

    public let appID: String

    public var appDetailsPublisher: AnyPublisher<AppDetailsModel?, Never> {
        $appDetails.eraseToAnyPublisher()
    }

    public var reviewsPublisher: AnyPublisher<[ReviewModel], Never> {
        $reviews.eraseToAnyPublisher()
    }

    private let fetchAppDetails: FetchAppDetailsUseCase
    private let fetchReviews: FetchReviewsUseCase
    private var loadTask: Task<Void, Never>?

    public init(
        appID: String,
        fetchAppDetails: FetchAppDetailsUseCase,
        fetchReviews: FetchReviewsUseCase
    ) {
        self.appID = appID
        self.fetchAppDetails = fetchAppDetails
        self.fetchReviews = fetchReviews
    }

    public func load() {
        loadTask?.cancel()
        loadTask = Task { [weak self] in
            guard let self else { return }
            async let details: Void = self.loadDetails()
            async let reviews: Void = self.loadReviews()
            _ = await(details, reviews)
        }
    }

    private func loadDetails() async {
        do {
            guard let entity = try await fetchAppDetails.execute(id: appID) else { return }
            guard !Task.isCancelled else { return }
            appDetails = AppDetailsModel(entity: entity)
        } catch {}
    }

    private func loadReviews() async {
        do {
            let entities = try await fetchReviews.execute(appID: appID)
            guard !Task.isCancelled else { return }
            reviews = entities.map(ReviewModel.init(entity:))
        } catch {
            guard !Task.isCancelled else { return }
            reviews = []
        }
    }
}
