//
//  APIEndpoints.swift
//  DesafioIngresso
//
//  URL do desafio (README): lista JSON de filmes em breve — não expor chaves; endpoint é público HTTPS.

import Foundation

enum APIEndpoints {
    static let comingSoonURL = URL(string: "https://api-content.ingresso.com/v0/events/coming-soon/partnership/desafio")!
}
