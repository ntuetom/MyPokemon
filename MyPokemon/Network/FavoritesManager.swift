//
//  FavoritesManager.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation

protocol FavoritesManagerProtocol {
    func isFavorite(pokemonId: Int) -> Bool
    func toggleFavorite(pokemonId: Int)
    func addFavorite(pokemonId: Int)
    func removeFavorite(pokemonId: Int)
    func getAllFavorites() -> [Int]
}

class FavoritesManager: FavoritesManagerProtocol {

    static let shared = FavoritesManager()

    private let favoritesKey = "FavoritePokemonIds"
    private let userDefaults: UserDefaults

    private init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    /// 檢查 Pokemon 是否已收藏
    func isFavorite(pokemonId: Int) -> Bool {
        let favorites = getAllFavorites()
        return favorites.contains(pokemonId)
    }

    /// 切換收藏狀態
    func toggleFavorite(pokemonId: Int) {
        if isFavorite(pokemonId: pokemonId) {
            removeFavorite(pokemonId: pokemonId)
        } else {
            addFavorite(pokemonId: pokemonId)
        }
    }

    /// 新增收藏
    func addFavorite(pokemonId: Int) {
        var favorites = getAllFavorites()
        if !favorites.contains(pokemonId) {
            favorites.append(pokemonId)
            saveFavorites(favorites)
        }
    }

    /// 移除收藏
    func removeFavorite(pokemonId: Int) {
        var favorites = getAllFavorites()
        favorites.removeAll { $0 == pokemonId }
        saveFavorites(favorites)
    }

    /// 取得所有收藏
    func getAllFavorites() -> [Int] {
        return userDefaults.array(forKey: favoritesKey) as? [Int] ?? []
    }

    // MARK: - Private Methods

    private func saveFavorites(_ favorites: [Int]) {
        userDefaults.set(favorites, forKey: favoritesKey)
    }
}
