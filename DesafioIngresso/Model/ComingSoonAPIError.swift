//
//  ComingSoonAPIError.swift
//  DesafioIngresso
//
//  Erros tratados na UI (mensagem amigável); distintos de cancelamento de Task, que o ViewModel ignora.

import Foundation

enum ComingSoonAPIError: LocalizedError, Equatable {
    case invalidHTTPStatus(code: Int)
    case emptyResponseBody
    case decodingFailed(underlying: String)

    var errorDescription: String? {
        switch self {
        case .invalidHTTPStatus(let code):
            return "Servidor retornou status HTTP \(code)."
        case .emptyResponseBody:
            return "Resposta vazia do servidor."
        case .decodingFailed(let underlying):
            return "Não foi possível interpretar os dados (\(underlying))."
        }
    }
}
