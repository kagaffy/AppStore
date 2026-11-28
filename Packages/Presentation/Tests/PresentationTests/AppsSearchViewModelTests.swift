import Domain
import Foundation
import Presentation
import Testing

@MainActor
@Test
func appsSearchViewModelMapsSuccessfulResults() async throws {
    let details = makeAppDetails(id: 1, trackName: "LINE")
    let searchApps = MockSearchAppsUseCase(result: [details])
    let viewModel = AppsSearchViewModel(searchApps: searchApps)

    viewModel.searchTextDidChange("LINE")
    try await waitUntil { !viewModel.results.isEmpty }

    #expect(viewModel.results.count == 1)
    #expect(viewModel.results[0].id == 1)
    #expect(viewModel.results[0].trackName == "LINE")
    #expect(searchApps.terms == ["LINE"])
}

@MainActor
@Test
func appsSearchViewModelClearsOnEmptyQuery() {
    let searchApps = MockSearchAppsUseCase(result: [makeAppDetails(id: 1, trackName: "LINE")])
    let viewModel = AppsSearchViewModel(searchApps: searchApps)

    viewModel.searchTextDidChange("LINE")
    viewModel.searchTextDidChange("")

    #expect(viewModel.results.isEmpty)
    #expect(viewModel.isLoading == false)
}

@MainActor
@Test
func appsSearchViewModelClearResultsResetsState() async throws {
    let searchApps = MockSearchAppsUseCase(result: [makeAppDetails(id: 1, trackName: "LINE")])
    let viewModel = AppsSearchViewModel(searchApps: searchApps)

    viewModel.searchTextDidChange("LINE")
    try await waitUntil { !viewModel.results.isEmpty }
    viewModel.clearResults()

    #expect(viewModel.results.isEmpty)
    #expect(viewModel.isLoading == false)
}
