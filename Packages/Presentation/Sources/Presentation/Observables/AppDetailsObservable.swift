import Combine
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
