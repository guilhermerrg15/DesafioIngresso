//
//  HTTPClienting.swift
//  DesafioIngresso
//
//  Separa transporte HTTP da regra de negócio: qualquer serviço pode reutilizar o mesmo cliente.

import Foundation

/// Só busca bytes e valida status/corpo; quem decodifica é o chamador (ex.: `ComingSoonService`).
protocol HTTPClienting {
    func data(from url: URL) async throws -> Data
}

struct URLSessionHTTPClient: HTTPClienting {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func data(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)
        try HTTPResponseValidator.validate(data: data, response: response)
        return data
    }
}

/// Garante resposta HTTP utilizável antes de tentar `JSONDecoder` no serviço.
enum HTTPResponseValidator {
    static func validate(data: Data, response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else {
            throw ComingSoonAPIError.invalidHTTPStatus(code: -1)
        }
        guard (200 ... 299).contains(http.statusCode) else {
            throw ComingSoonAPIError.invalidHTTPStatus(code: http.statusCode)
        }
        guard !data.isEmpty else {
            throw ComingSoonAPIError.emptyResponseBody
        }
    }
}
