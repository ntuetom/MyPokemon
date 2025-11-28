//
//  FavoritesManager.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation

// MARK: - Notification Names

extension Notification.Name {
    static let favoritesDidChange = Notification.Name("FavoritesDidChange")
}

// MARK: - Notification Keys

struct FavoritesNotificationKey {
    static let pokemonId = "pokemonId"
    static let isFavorite = "isFavorite"
}

protocol FavoritesManagerProtocol {
    func isFavorite(pokemonId: Int) -> Bool
    func toggleFavorite(pokemonId: Int)
    func addFavorite(pokemonId: Int)
    func removeFavorite(pokemonId: Int)
    func getAllFavorites() -> [Int]
}

class FavoritesManager: FavoritesManagerProtocol {

    static let shared = FavoritesManager()

    private let favoritesKey = "FavoritePokemonDictionary"
    private let userDefaults: UserDefaults

    // 使用 Dictionary 快取，避免重複讀取 UserDefaults
    private var favoritesCache: [Int: Bool] = [:]

    private init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.favoritesCache = loadFavorites()
    }

    /// 檢查 Pokemon 是否已收藏 - O(1) 時間複雜度
    func isFavorite(pokemonId: Int) -> Bool {
        return favoritesCache[pokemonId] == true
    }

    /// 切換收藏狀態
    func toggleFavorite(pokemonId: Int) {
        if isFavorite(pokemonId: pokemonId) {
            removeFavorite(pokemonId: pokemonId)
        } else {
            addFavorite(pokemonId: pokemonId)
        }
    }

    /// 新增收藏 - O(1) 時間複雜度
    func addFavorite(pokemonId: Int) {
        favoritesCache[pokemonId] = true
        saveFavorite(pokemonId: pokemonId, isFavorite: true)
        postFavoriteChangedNotification(pokemonId: pokemonId, isFavorite: true)
    }

    /// 移除收藏 - O(1) 時間複雜度
    func removeFavorite(pokemonId: Int) {
        favoritesCache.removeValue(forKey: pokemonId)
        saveFavorite(pokemonId: pokemonId, isFavorite: false)
        postFavoriteChangedNotification(pokemonId: pokemonId, isFavorite: false)
    }

    /// 取得所有收藏的 ID 列表（排序後）
    func getAllFavorites() -> [Int] {
        return Array(favoritesCache.keys).sorted()
    }

    // MARK: - Private Methods

    /// 從 UserDefaults 載入收藏資料
    private func loadFavorites() -> [Int: Bool] {
        guard let dict = userDefaults.dictionary(forKey: favoritesKey) as? [String: Bool] else {
            return [:]
        }

        // 將 String key 轉換回 Int
        var favorites: [Int: Bool] = [:]
        for (key, value) in dict {
            if let pokemonId = Int(key) {
                favorites[pokemonId] = value
            }
        }
        return favorites
    }

    /// 儲存單一收藏狀態到 UserDefaults（只更新變動的 key）
    private func saveFavorite(pokemonId: Int, isFavorite: Bool) {
        // 取得現有的 Dictionary
        var dict = userDefaults.dictionary(forKey: favoritesKey) as? [String: Bool] ?? [:]

        // 只更新變動的 key
        let key = String(pokemonId)
        if isFavorite {
            dict[key] = true
        } else {
            dict.removeValue(forKey: key)
        }

        // 儲存回 UserDefaults
        userDefaults.set(dict, forKey: favoritesKey)
    }

    /// 發送收藏狀態變更通知
    private func postFavoriteChangedNotification(pokemonId: Int, isFavorite: Bool) {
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
}
