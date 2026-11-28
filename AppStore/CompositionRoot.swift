import AppData
import Domain
import Foundation
import Presentation

/// Application composition root. Wires AppData implementations to Domain / Presentation abstractions.
enum CompositionRoot {
    static let appsGroupRepository: AppsGroupRepository = DefaultAppsGroupRepository()
    static let appDetailsRepository: AppDetailsRepository = DefaultAppDetailsRepository()
    static let reviewRepository: ReviewRepository = DefaultReviewRepository()

    static var fetchAppsGroupUseCase: any FetchAppsGroupUseCase {
        DefaultFetchAppsGroupUseCase(repository: appsGroupRepository)
    }

    static var fetchAppDetailsUseCase: any FetchAppDetailsUseCase {
        DefaultFetchAppDetailsUseCase(repository: appDetailsRepository)
    }

    static var searchAppsUseCase: any SearchAppsUseCase {
        DefaultSearchAppsUseCase(repository: appDetailsRepository)
    }

    static var fetchReviewsUseCase: any FetchReviewsUseCase {
        DefaultFetchReviewsUseCase(repository: reviewRepository)
    }

    @MainActor
    static func makeAppsSearchObservable() -> any AppsSearchObservable {
        AppsSearchViewModel(searchApps: searchAppsUseCase)
    }

    @MainActor
    static func makeIntroductionObservable(charts: [RankingChart]) -> any IntroductionObservable {
        IntroductionViewModel(fetchAppsGroup: fetchAppsGroupUseCase, charts: charts)
    }

    @MainActor
    static func makeAppDetailsObservable(id: String) -> any AppDetailsObservable {
        AppDetailsViewModel(
            appID: id,
            fetchAppDetails: fetchAppDetailsUseCase,
            fetchReviews: fetchReviewsUseCase
        )
    }
}
