//
//  ComingSoonViewModelTests.swift
//  DesafioIngressoTests
//
//  Estados da lista, busca com debounce, filtros de género e ordenação após filtrar.

import XCTest
@testable import DesafioIngresso

@MainActor
final class ComingSoonViewModelTests: XCTestCase {
    private func gmtCalendar() -> Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }

    private func date(year: Int, month: Int, day: Int, calendar: Calendar) throws -> Date {
        var c = DateComponents()
        c.calendar = calendar
        c.timeZone = calendar.timeZone
        c.year = year
        c.month = month
        c.day = day
        return try XCTUnwrap(calendar.date(from: c))
    }

    private func movie(
        id: String,
        title: String,
        premiere: Date?,
        genres: [String] = [],
        isPreSale: Bool = false
    ) -> ComingSoonMovie {
        ComingSoonMovie(
            id: id,
            title: title,
            synopsis: nil,
            genres: genres,
            durationMinutes: nil,
            posterURL: nil,
            siteURL: nil,
            premiereInstant: premiere,
            premiereDisplayShort: nil,
            contentRating: nil,
            isPreSale: isPreSale
        )
    }

    func testThisMonthFilter_usesInjectedClockAndCalendar() async throws {
        let cal = gmtCalendar()
        let ref = try date(year: 2026, month: 5, day: 15, calendar: cal)
        let mayPremiere = try date(year: 2026, month: 5, day: 7, calendar: cal)
        let junePremiere = try date(year: 2026, month: 6, day: 1, calendar: cal)

        let mMay = movie(id: "1", title: "May", premiere: mayPremiere)
        let mJune = movie(id: "2", title: "June", premiere: junePremiere)

        let vm = ComingSoonViewModel(
            service: MockComingSoonService(result: .success([mMay, mJune])),
            favoritesStore: InMemoryFavoritesStore(),
            dateProvider: FixedDateProvider(nowValue: ref),
            calendar: cal
        )

        await vm.load()
        vm.listFilter = .thisMonth

        XCTAssertEqual(vm.filteredMovies.map(\.id), ["1"])
    }

    func testPreSaleFilter() async throws {
        let cal = gmtCalendar()
        let d = try date(year: 2026, month: 5, day: 1, calendar: cal)
        let a = movie(id: "a", title: "A", premiere: d, isPreSale: true)
        let b = movie(id: "b", title: "B", premiere: d, isPreSale: false)

        let vm = ComingSoonViewModel(
            service: MockComingSoonService(result: .success([a, b])),
            favoritesStore: InMemoryFavoritesStore(),
            dateProvider: FixedDateProvider(nowValue: d),
            calendar: cal
        )
        await vm.load()
        vm.listFilter = .preSale

        XCTAssertEqual(vm.filteredMovies.map(\.id), ["a"])
    }

    func testFavoritesFilter_andToggleFavorite_persistsThroughStore() async throws {
        let cal = gmtCalendar()
        let d = try date(year: 2026, month: 5, day: 1, calendar: cal)
        let a = movie(id: "f1", title: "One", premiere: d)
        let b = movie(id: "f2", title: "Two", premiere: d)
        let store = InMemoryFavoritesStore(ids: ["f2"])

        let vm = ComingSoonViewModel(
            service: MockComingSoonService(result: .success([a, b])),
            favoritesStore: store,
            dateProvider: FixedDateProvider(nowValue: d),
            calendar: cal
        )
        await vm.load()
        vm.listFilter = .favorites

        XCTAssertEqual(Set(vm.filteredMovies.map(\.id)), ["f2"])

        vm.toggleFavorite(b)
        XCTAssertTrue(vm.filteredMovies.isEmpty)

        vm.toggleFavorite(a)
        XCTAssertEqual(vm.filteredMovies.map(\.id), ["f1"])
        XCTAssertTrue(store.loadFavoriteIDs().contains("f1"))
    }

    func testGenreFilter_requiresAllSelectedGenres() async throws {
        let cal = gmtCalendar()
        let d = try date(year: 2026, month: 5, day: 1, calendar: cal)
        let m1 = movie(id: "1", title: "X", premiere: d, genres: ["Ação", "Comédia"])
        let m2 = movie(id: "2", title: "Y", premiere: d, genres: ["Ação"])

        let vm = ComingSoonViewModel(
            service: MockComingSoonService(result: .success([m1, m2])),
            favoritesStore: InMemoryFavoritesStore(),
            dateProvider: FixedDateProvider(nowValue: d),
            calendar: cal
        )
        await vm.load()
        vm.toggleGenre("Ação")
        vm.toggleGenre("Comédia")

        XCTAssertEqual(vm.filteredMovies.map(\.id), ["1"])
    }

    func testFilteredList_isSortedByPremiere() async throws {
        let cal = gmtCalendar()
        let d10 = try date(year: 2026, month: 5, day: 10, calendar: cal)
        let d5 = try date(year: 2026, month: 5, day: 5, calendar: cal)
        let late = movie(id: "late", title: "L", premiere: d10)
        let early = movie(id: "early", title: "E", premiere: d5)

        let vm = ComingSoonViewModel(
            service: MockComingSoonService(result: .success([late, early])),
            favoritesStore: InMemoryFavoritesStore(),
            dateProvider: FixedDateProvider(nowValue: d10),
            calendar: cal
        )
        await vm.load()

        XCTAssertEqual(vm.filteredMovies.map(\.id), ["early", "late"])
    }
}

// MARK: - Test doubles

private struct FixedDateProvider: DateProviding {
    var nowValue: Date
    func now() -> Date { nowValue }
}

private final class InMemoryFavoritesStore: FavoritesStoring {
    private(set) var stored: Set<String>
    init(ids: Set<String> = []) { stored = ids }
    func loadFavoriteIDs() -> Set<String> { stored }
    func saveFavoriteIDs(_ ids: Set<String>) { stored = ids }
}

private struct MockComingSoonService: ComingSoonServiceProtocol {
    enum Outcome {
        case success([ComingSoonMovie])
        case failure(Error)
    }

    let result: Outcome

    func fetchMovies() async throws -> [ComingSoonMovie] {
        switch result {
        case .success(let movies): return movies
        case .failure(let error): throw error
        }
    }
}
