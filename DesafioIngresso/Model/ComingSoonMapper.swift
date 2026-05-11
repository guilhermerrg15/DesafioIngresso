//
//  ComingSoonMapper.swift
//  DesafioIngresso
//
//  Converte DTO → modelo: `premiereDate.localDate` alimenta ordenação; poster vem de `images` tipo PosterPortrait.

import Foundation

enum ComingSoonMapper {
    // A API alterna entre string com e sem frações de segundo.
    private static let isoParser: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let isoParserNoFraction: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    static func parsePremiereInstant(_ localDate: String?) -> Date? {
        guard let localDate, !localDate.isEmpty else { return nil }
        if let d = isoParser.date(from: localDate) { return d }
        return isoParserNoFraction.date(from: localDate)
    }

    static func movie(from dto: MovieEventDTO) -> ComingSoonMovie {
        let portrait = dto.images.first { $0.type == "PosterPortrait" }
        let posterURL = portrait.flatMap { URL(string: $0.url) }

        let pd = dto.premiereDate
        let instant = parsePremiereInstant(pd?.localDate)
        let siteURL = dto.siteURL.flatMap { URL(string: $0) }
        let durationMinutes = dto.duration.flatMap(Int.init)
        let short: String? = {
            if let dm = pd?.dayAndMonth, !dm.isEmpty { return dm }
            guard let instant else { return nil }
            let f = DateFormatter()
            f.locale = Locale(identifier: "pt_BR")
            f.dateFormat = "dd/MM/yy"
            return f.string(from: instant)
        }()

        return ComingSoonMovie(
            id: dto.id,
            title: dto.title,
            synopsis: dto.synopsis,
            genres: dto.genres ?? [],
            durationMinutes: durationMinutes,
            posterURL: posterURL,
            siteURL: siteURL,
            premiereInstant: instant,
            premiereDisplayShort: short,
            contentRating: dto.contentRating,
            isPreSale: dto.inPreSale
        )
    }
}
