//
//  UITestAppConfiguration.swift
//  DesafioIngresso
//
//  Requisito do desafio inclui teste de interface: o runner passa estes argumentos para evitar rede real/flakiness.

import Foundation

/// Valores de `launchArguments` que o target da app interpreta ao iniciar (só em builds de teste manual/CI).
enum UITestLaunchArgument: String {
    case movies = "-ui-testing-movies"
    case error = "-ui-testing-error"
    case empty = "-ui-testing-empty"
    case slowMovies = "-ui-testing-slow-movies"
}

enum UITestAppConfiguration {
    @MainActor
    static func makeComingSoonViewModel() -> ComingSoonViewModel {
        let args = ProcessInfo.processInfo.arguments
        if args.contains(UITestLaunchArgument.movies.rawValue) {
            return ComingSoonViewModel(service: UITestStubComingSoonService(outcome: .success(Self.sampleMovies)))
        }
        if args.contains(UITestLaunchArgument.error.rawValue) {
            return ComingSoonViewModel(service: UITestStubComingSoonService(outcome: .failure(ComingSoonAPIError.invalidHTTPStatus(code: 503))))
        }
        if args.contains(UITestLaunchArgument.empty.rawValue) {
            return ComingSoonViewModel(service: UITestStubComingSoonService(outcome: .success([])))
        }
        if args.contains(UITestLaunchArgument.slowMovies.rawValue) {
            let inner = UITestStubComingSoonService(outcome: .success(Self.sampleMovies))
            return ComingSoonViewModel(service: UITestDelayedComingSoonService(delayNanoseconds: 1_500_000_000, inner: inner))
        }
        return ComingSoonViewModel()
    }

    private static var sampleMovies: [ComingSoonMovie] {
        let cal = Calendar(identifier: .gregorian)
        var c = DateComponents()
        c.calendar = cal
        c.timeZone = TimeZone(secondsFromGMT: 0)
        c.year = 2026
        c.month = 6
        c.day = 1
        let premiere = cal.date(from: c)!
        return [
            ComingSoonMovie(
                id: "ui-test-1",
                title: "Filme UI Alpha",
                synopsis: "Sinopse de teste.",
                genres: ["Ação"],
                durationMinutes: 95,
                posterURL: nil,
                siteURL: nil,
                premiereInstant: premiere,
                premiereDisplayShort: "01/06",
                contentRating: "12 anos",
                isPreSale: false
            ),
            ComingSoonMovie(
                id: "ui-test-2",
                title: "Filme UI Beta",
                synopsis: nil,
                genres: ["Drama"],
                durationMinutes: nil,
                posterURL: nil,
                siteURL: nil,
                premiereInstant: premiere,
                premiereDisplayShort: "01/06",
                contentRating: nil,
                isPreSale: true
            ),
        ]
    }
}

private struct UITestStubComingSoonService: ComingSoonServiceProtocol {
    let outcome: Result<[ComingSoonMovie], Error>

    func fetchMovies() async throws -> [ComingSoonMovie] {
        switch outcome {
        case .success(let movies): return movies
        case .failure(let error): throw error
        }
    }
}

private struct UITestDelayedComingSoonService: ComingSoonServiceProtocol {
    let delayNanoseconds: UInt64
    let inner: ComingSoonServiceProtocol

    func fetchMovies() async throws -> [ComingSoonMovie] {
        try await Task.sleep(nanoseconds: delayNanoseconds)
        return try await inner.fetchMovies()
    }
}
