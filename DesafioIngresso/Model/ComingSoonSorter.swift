//
//  ComingSoonSorter.swift
//  DesafioIngresso
//
//  Requisito do desafio: ordem pela data de estreia (`premiereDate` na API → `premiereInstant` aqui).

import Foundation

enum ComingSoonSorter {
    /// Mais próximo de estrear primeiro; sem data no fim; desempate pelo título.
    static func sortedByPremiereDate(_ movies: [ComingSoonMovie]) -> [ComingSoonMovie] {
        movies.sorted { lhs, rhs in
            switch (lhs.premiereInstant, rhs.premiereInstant) {
            case (nil, nil):
                return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
            case (nil, _):
                return false
            case (_, nil):
                return true
            case let (l?, r?):
                if l != r { return l < r }
                return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
            }
        }
    }
}
