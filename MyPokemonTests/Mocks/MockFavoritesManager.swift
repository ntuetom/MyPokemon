//
//  MockFavoritesManager.swift
//  MyPokemonTests
//
//  Created on 2025-11-28.
//

import Foundation
@testable import MyPokemon

class MockFavoritesManager: FavoritesManagerProtocol {

    // 内部状态
    private var favorites: Set<Int> = []

    // 记录调用次数
    var isFavoriteCallCount = 0
    var toggleFavoriteCallCount = 0
    var addFavoriteCallCount = 0
    var removeFavoriteCallCount = 0
    var getAllFavoritesCallCount = 0

    // 控制是否发送通知
    var shouldPostNotification = true

    // MARK: - Mock Implementation

    func isFavorite(pokemonId: Int) -> Bool {
        isFavoriteCallCount += 1
        return favorites.contains(pokemonId)
    }

    func toggleFavorite(pokemonId: Int) {
        toggleFavoriteCallCount += 1

        if favorites.contains(pokemonId) {
            removeFavorite(pokemonId: pokemonId)
        } else {
            addFavorite(pokemonId: pokemonId)
        }
    }

    func addFavorite(pokemonId: Int) {
        addFavoriteCallCount += 1
        favorites.insert(pokemonId)

        if shouldPostNotification {
            postNotification(pokemonId: pokemonId, isFavorite: true)
        }
    }

    func removeFavorite(pokemonId: Int) {
        removeFavoriteCallCount += 1
        favorites.remove(pokemonId)

        if shouldPostNotification {
            postNotification(pokemonId: pokemonId, isFavorite: false)
        }
    }

    func getAllFavorites() -> [Int] {
        getAllFavoritesCallCount += 1
        return Array(favorites).sorted()
    }

    // MARK: - Helper Methods

    private func postNotification(pokemonId: Int, isFavorite: Bool) {
        let userInfo: [String: Any] = [
            FavoritesNotificationKey.pokemonId: pokemonId,
            FavoritesNotificationKey.isFavorite: isFavorite
        ]
        NotificationCenter.default.post(
            name: .favoritesDidChange,
            object: nil,
            userInfo: userInfo
        )
    }

    // 测试辅助方法
    func reset() {
        favorites.removeAll()
        isFavoriteCallCount = 0
        toggleFavoriteCallCount = 0
        addFavoriteCallCount = 0
        removeFavoriteCallCount = 0
        getAllFavoritesCallCount = 0
    }

    func setFavorites(_ pokemonIds: [Int]) {
        favorites = Set(pokemonIds)
    }
}
