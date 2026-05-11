//
//  ComingSoonService.swift
//  DesafioIngresso
//
//  Serviço “em breve”: `HTTPClienting` traz os bytes; aqui decode JSON, `ComingSoonMapper` e ordenação por estreia.

import Foundation
import OSLog

/// Contrato que o `ComingSoonViewModel` chama; facilita mocks em testes e dados fixos em UI test.
protocol ComingSoonServiceProtocol {
    func fetchMovies() async throws -> [ComingSoonMovie]
}

struct ComingSoonService: ComingSoonServiceProtocol {
    private let url: URL
    private let httpClient: HTTPClienting

    init(url: URL = APIEndpoints.comingSoonURL, httpClient: HTTPClienting = URLSessionHTTPClient()) {
        self.url = url
        self.httpClient = httpClient
    }

    func fetchMovies() async throws -> [ComingSoonMovie] {
        AppLogger.networking.info("GET coming-soon: \(self.url.absoluteString, privacy: .public)")
        let data = try await httpClient.data(from: url)

        do {
            let decoded = try JSONDecoder().decode(ComingSoonResponseDTO.self, from: data)
            AppLogger.networking.info("Decoded \(decoded.items.count, privacy: .public) raw items")
            let mapped = decoded.items.map(ComingSoonMapper.movie(from:))
            return ComingSoonSorter.sortedByPremiereDate(mapped)
        } catch {
            AppLogger.decoding.error("Decode failed: \(String(describing: error), privacy: .public)")
            throw ComingSoonAPIError.decodingFailed(underlying: String(describing: error))
        }
    }
}
