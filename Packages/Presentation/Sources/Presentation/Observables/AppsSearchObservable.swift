import Combine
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
