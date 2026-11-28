import Combine
import Foundation

/// Ranking（Apps / Games 導入）画面の状態・操作。UIKit / SwiftUI 双方がこの抽象に依存する。
@MainActor
public protocol IntroductionObservable: AnyObject, ObservableObject {
    var appsGroups: [AppsGroupModel] { get }
    var appsGroupsPublisher: AnyPublisher<[AppsGroupModel], Never> { get }

    func load()
}
