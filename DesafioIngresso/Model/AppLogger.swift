//
//  AppLogger.swift
//  DesafioIngresso
//
//  Requisito do desafio: logs úteis (rede, decode, UI) — filtrar no Console por subsistema/categoria.

import OSLog

enum AppLogger {
    static let networking = Logger(subsystem: "guilherme.gomes.DesafioIngresso", category: "networking")
    static let decoding = Logger(subsystem: "guilherme.gomes.DesafioIngresso", category: "decoding")
    static let ui = Logger(subsystem: "guilherme.gomes.DesafioIngresso", category: "ui")
}
