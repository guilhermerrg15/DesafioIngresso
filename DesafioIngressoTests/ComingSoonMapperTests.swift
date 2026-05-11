//
//  ComingSoonMapperTests.swift
//  DesafioIngressoTests
//
//  Valida o mapeamento DTO → modelo (incluindo variantes de data ISO da API).

import XCTest
@testable import DesafioIngresso

final class ComingSoonMapperTests: XCTestCase {
    func testMovieFromDTO_mapsCoreFields() throws {
        let json = """
        {
          "items": [
            {
              "id": "evt-1",
              "title": "Filme Teste",
              "synopsis": "Sinopse",
              "genres": ["Ação", "Drama"],
              "duration": "125",
              "contentRating": "14 anos",
              "siteURL": "https://ingresso.com/filme",
              "inPreSale": true,
              "premiereDate": {
                "localDate": "2026-05-07T00:00:00+00:00",
                "dayAndMonth": "07/05",
                "dayOfWeek": null,
                "year": "2026"
              },
              "images": [
                { "url": "https://cdn.example/p.jpg", "type": "PosterPortrait" }
              ]
            }
          ]
        }
        """
        let data = try XCTUnwrap(json.data(using: .utf8))
        let decoded = try JSONDecoder().decode(ComingSoonResponseDTO.self, from: data)
        let dto = try XCTUnwrap(decoded.items.first)
        let movie = ComingSoonMapper.movie(from: dto)

        XCTAssertEqual(movie.id, "evt-1")
        XCTAssertEqual(movie.title, "Filme Teste")
        XCTAssertEqual(movie.synopsis, "Sinopse")
        XCTAssertEqual(movie.genres, ["Ação", "Drama"])
        XCTAssertEqual(movie.durationMinutes, 125)
        XCTAssertEqual(movie.contentRating, "14 anos")
        XCTAssertTrue(movie.isPreSale)
        XCTAssertEqual(movie.premiereDisplayShort, "07/05")
        XCTAssertNotNil(movie.premiereInstant)
        XCTAssertEqual(movie.posterURL?.absoluteString, "https://cdn.example/p.jpg")
        XCTAssertEqual(movie.siteURL?.absoluteString, "https://ingresso.com/filme")
    }
}
