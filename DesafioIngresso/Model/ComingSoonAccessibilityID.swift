//
//  ComingSoonAccessibilityID.swift
//  DesafioIngresso
//
//  IDs estáveis para XCUITest; manter alinhados com os literais no target `DesafioIngressoUITests`.

import Foundation

/// Chaves usadas em `accessibilityIdentifier` nas views de lista/estado.
enum ComingSoonAccessibilityID {
    static let loading = "comingSoon.loading"
    static let error = "comingSoon.error"
    static let empty = "comingSoon.empty"
    static let movieGrid = "comingSoon.movieGrid"
    static let navigationTitle = "comingSoon.navTitle"

    static func movieCell(_ movieID: String) -> String {
        "comingSoon.movieCell.\(movieID)"
    }

    static let detailFavoriteButton = "comingSoon.detail.favorite"
}
