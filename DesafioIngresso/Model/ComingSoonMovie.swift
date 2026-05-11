//
//  ComingSoonMovie.swift
//  DesafioIngresso
//
//  Modelo de domínio após o mapeamento do DTO: o que a UI precisa (poster opcional, estreia, pré-venda, etc.).

import Foundation

struct ComingSoonMovie: Identifiable, Equatable {
    let id: String
    let title: String
    let synopsis: String?
    let genres: [String]
    let durationMinutes: Int?
    let posterURL: URL?
    let siteURL: URL?
    let premiereInstant: Date?
    /// Texto curto para overlay (ex.: API `dayAndMonth` ou data formatada).
    let premiereDisplayShort: String?
    let contentRating: String?
    let isPreSale: Bool

    var shareURL: URL? { siteURL ?? posterURL }
    var durationDisplay: String? {
        guard let durationMinutes, durationMinutes > 0 else { return nil }
        let hours = durationMinutes / 60
        let minutes = durationMinutes % 60
        if hours == 0 { return "\(minutes)min" }
        if minutes == 0 { return "\(hours)h" }
        return "\(hours)h \(minutes)min"
    }
}
