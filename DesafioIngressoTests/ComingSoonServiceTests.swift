//
//  ComingSoonServiceTests.swift
//  DesafioIngressoTests
//
//  `MockURLProtocol` simula respostas da API sem rede; cobre sucesso, HTTP inválido e corpo malformado.

import XCTest
@testable import DesafioIngresso

final class ComingSoonServiceTests: XCTestCase {
    override func tearDown() {
        super.tearDown()
        MockURLProtocol.handler = nil
    }

    private func makeService() -> ComingSoonService {
        let url = URL(string: "https://example.com/coming-soon")!
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: config)
        let httpClient = URLSessionHTTPClient(session: session)
        return ComingSoonService(url: url, httpClient: httpClient)
    }

    func testNon2xx_throwsInvalidHTTPStatus() async throws {
        MockURLProtocol.handler = { _ in
            let response = HTTPURLResponse(
                url: URL(string: "https://example.com/coming-soon")!,
                statusCode: 404,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data("not found".utf8))
        }

        let service = makeService()
        do {
            _ = try await service.fetchMovies()
            XCTFail("Expected error")
        } catch let error as ComingSoonAPIError {
            XCTAssertEqual(error, .invalidHTTPStatus(code: 404))
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testSuccess_decodesAndSorts() async throws {
        let json = """
        {"items":[
          {"id":"b","title":"B","synopsis":null,"genres":[],"duration":null,"contentRating":null,"siteURL":null,"inPreSale":false,
           "premiereDate":{"localDate":"2026-05-10T00:00:00+00:00","dayAndMonth":null,"dayOfWeek":null,"year":null},
           "images":[{"url":"https://x/b.jpg","type":"PosterPortrait"}]},
          {"id":"a","title":"A","synopsis":null,"genres":[],"duration":null,"contentRating":null,"siteURL":null,"inPreSale":false,
           "premiereDate":{"localDate":"2026-05-05T00:00:00+00:00","dayAndMonth":null,"dayOfWeek":null,"year":null},
           "images":[{"url":"https://x/a.jpg","type":"PosterPortrait"}]}
        ]}
        """
        MockURLProtocol.handler = { _ in
            let response = HTTPURLResponse(
                url: URL(string: "https://example.com/coming-soon")!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            return (response, Data(json.utf8))
        }

        let service = makeService()
        let movies = try await service.fetchMovies()
        XCTAssertEqual(movies.map(\.id), ["a", "b"])
    }

    func testInvalidJSON_throwsDecodingFailed() async throws {
        MockURLProtocol.handler = { _ in
            let response = HTTPURLResponse(
                url: URL(string: "https://example.com/coming-soon")!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data("{".utf8))
        }

        let service = makeService()
        do {
            _ = try await service.fetchMovies()
            XCTFail("Expected error")
        } catch ComingSoonAPIError.decodingFailed {
            // ok
        } catch {
            XCTFail("Unexpected: \(error)")
        }
    }
}

// MARK: - MockURLProtocol

private final class MockURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
