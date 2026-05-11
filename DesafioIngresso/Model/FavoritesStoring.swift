//
//  FavoritesStoring.swift
//  DesafioIngresso
//
//  Persistência de favoritos desacoplada do ViewModel (testes e eventual troca por Keychain/Core Data).

import Foundation

protocol FavoritesStoring {
    func loadFavoriteIDs() -> Set<String>
    func saveFavoriteIDs(_ ids: Set<String>)
}

struct UserDefaultsFavoritesStore: FavoritesStoring {
    private let key: String

    init(key: String = "favoriteMovieIDs") {
        self.key = key
    }

    func loadFavoriteIDs() -> Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
    }

    func saveFavoriteIDs(_ ids: Set<String>) {
        UserDefaults.standard.set(Array(ids), forKey: key)
    }
}
