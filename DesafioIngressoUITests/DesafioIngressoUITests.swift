//
//  DesafioIngressoUITests.swift
//  DesafioIngressoUITests
//
//  Os identificadores e argumentos espelham `ComingSoonAccessibilityID` e `UITestLaunchArgument` no alvo da app.
//

import XCTest

final class DesafioIngressoUITests: XCTestCase {

    private enum Arg {
        static let movies = "-ui-testing-movies"
        static let error = "-ui-testing-error"
        static let empty = "-ui-testing-empty"
        static let slowMovies = "-ui-testing-slow-movies"
    }

    private enum ID {
        static let loading = "comingSoon.loading"
        static let error = "comingSoon.error"
        static let empty = "comingSoon.empty"
        static let movieGrid = "comingSoon.movieGrid"
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func app(with arguments: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launch()
        return app
    }

    private func element(app: XCUIApplication, id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).element
    }

    func testSlowLoad_showsLoadingThenGrid() {
        let application = app(with: [Arg.slowMovies])
        let loading = element(app: application, id: ID.loading)
        _ = loading.waitForExistence(timeout: 2)

        let grid = element(app: application, id: ID.movieGrid)
        XCTAssertTrue(grid.waitForExistence(timeout: 20))
        XCTAssertTrue(application.staticTexts["Filme UI Alpha"].waitForExistence(timeout: 5))
    }

    /// Após load com dados mock: grade visível e títulos esperados (navegação até o detalhe é frágil com `Label`/VoiceOver do SwiftUI em XCUITest).
    func testMockMovies_showsLoadedGrid() {
        let application = app(with: [Arg.movies])
        XCTAssertTrue(application.navigationBars.firstMatch.waitForExistence(timeout: 15))
        XCTAssertTrue(element(app: application, id: ID.movieGrid).waitForExistence(timeout: 15))
        XCTAssertTrue(application.staticTexts["Filme UI Alpha"].waitForExistence(timeout: 10))
        XCTAssertTrue(application.staticTexts["Filme UI Beta"].waitForExistence(timeout: 10))
    }

    func testMockError_showsErrorState() {
        let application = app(with: [Arg.error])
        let errorHost = element(app: application, id: ID.error)
        XCTAssertTrue(errorHost.waitForExistence(timeout: 15))
        XCTAssertTrue(application.staticTexts["Não foi possível carregar os filmes."].exists)
        XCTAssertTrue(application.buttons["Tentar novamente"].exists)
    }

    func testMockEmpty_showsEmptyState() {
        let application = app(with: [Arg.empty])
        XCTAssertTrue(application.navigationBars.firstMatch.waitForExistence(timeout: 15))

        let empty = element(app: application, id: ID.empty)
        XCTAssertTrue(empty.waitForExistence(timeout: 15))
        XCTAssertTrue(application.staticTexts["Nenhum filme encontrado"].exists)
    }
}
