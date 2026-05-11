//
//  ComingSoonResponseDTO.swift
//  DesafioIngresso
//
//  Espelha o JSON da API pública; nomes dos campos têm de bater com o payload (ex.: `inPreSale`, não `isPreSale`).

import Foundation

struct ComingSoonResponseDTO: Decodable {
    let items: [MovieEventDTO]
}

struct MovieEventDTO: Decodable {
    let id: String
    let title: String
    let synopsis: String?
    let genres: [String]?
    let duration: String?
    let contentRating: String?
    let siteURL: String?
    let inPreSale: Bool
    let premiereDate: PremiereDateDTO?
    let images: [MovieImageDTO]

    struct PremiereDateDTO: Decodable {
        let localDate: String?
        let dayAndMonth: String?
        let dayOfWeek: String?
        let year: String?
    }

    struct MovieImageDTO: Decodable {
        let url: String
        let type: String
    }
}
