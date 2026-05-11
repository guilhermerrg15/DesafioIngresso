//
//  ComingSoonSorterTests.swift
//  DesafioIngressoTests
//
//  Garante a ordenação por `premiereDate` (ascendente, datas ausentes no fim) exigida no desafio.

import XCTest
@testable import DesafioIngresso

final class ComingSoonSorterTests: XCTestCase {
    func testSortByPremiereDate_ordersAscending_andNilDatesLast() throws {
        let cal = Calendar(identifier: .gregorian)
        var components = DateComponents()
        components.calendar = cal
        components.timeZone = TimeZone(secondsFromGMT: 0)

        components.year = 2026
        components.month = 5
        components.day = 10
        let d1 = try XCTUnwrap(cal.date(from: components))

        components.day = 7
        let d2 = try XCTUnwrap(cal.date(from: components))

        components.day = 15
        let d3 = try XCTUnwrap(cal.date(from: components))

        let a = ComingSoonMovie(id: "a", title: "A", synopsis: nil, genres: [], durationMinutes: nil, posterURL: nil, siteURL: nil, premiereInstant: d1, premiereDisplayShort: nil, contentRating: nil, isPreSale: false)
        let b = ComingSoonMovie(id: "b", title: "B", synopsis: nil, genres: [], durationMinutes: nil, posterURL: nil, siteURL: nil, premiereInstant: d2, premiereDisplayShort: nil, contentRating: nil, isPreSale: false)
        let c = ComingSoonMovie(id: "c", title: "C", synopsis: nil, genres: [], durationMinutes: nil, posterURL: nil, siteURL: nil, premiereInstant: nil, premiereDisplayShort: nil, contentRating: nil, isPreSale: false)
        let d = ComingSoonMovie(id: "d", title: "D", synopsis: nil, genres: [], durationMinutes: nil, posterURL: nil, siteURL: nil, premiereInstant: d3, premiereDisplayShort: nil, contentRating: nil, isPreSale: false)

        let input = [a, b, c, d]
        let sorted = ComingSoonSorter.sortedByPremiereDate(input)

        XCTAssertEqual(sorted.map(\.id), ["b", "a", "d", "c"])
    }

    func testParsePremiereInstant_handlesISO8601WithOffset() {
        let s = "2026-05-07T00:00:00+00:00"
        let date = ComingSoonMapper.parsePremiereInstant(s)
        XCTAssertNotNil(date)
    }
}
