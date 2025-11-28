//
//  PokeDetailViewModel.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation
import Combine

// MARK: - Pokemon Detail Item (用於 UI 顯示)

struct PokemonDetailItemModel {
    let id: Int
    let name: String
    let imageURL: String?
    let height: Int
    let weight: Int
    let baseExperience: Int?
    let abilities: [String]
    let types: [String]
    let stats: [StatItem]
    var isFavorite: Bool = false
}

struct StatItem {
    let name: String
    let baseStat: Int
    let effort: Int
}

// MARK: - ViewModel Protocol

protocol PokeDetailViewModelProtocol: AnyObject {
    func loadPokemonDetail()
    func toggleFavorite()
}

// MARK: - ViewModel Implementation

class PokeDetailViewModel: ObservableObject, PokeDetailViewModelProtocol {

    // MARK: - Published Properties

    @Published var pokemon: PokemonDetailItemModel?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Private Properties

    private let pokemonId: Int
    private let apiService: PokeAPIServiceProtocol
    private weak var coordinator: Coordinator?
    private let dataStore: PokeDetailDataStore

    // MARK: - Initialization

    init(
        pokemonId: Int,
        apiService: PokeAPIServiceProtocol,
        favoritesManager: FavoritesManagerProtocol,
        coordinator: Coordinator?
    ) {
        self.pokemonId = pokemonId
        self.apiService = apiService
        self.coordinator = coordinator
        self.dataStore = PokeDetailDataStore(favoritesManager: favoritesManager)

        // 監聽收藏狀態變更通知
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleFavoritesDidChange(_:)),
            name: .favoritesDidChange,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        coordinator?.parentCoordinator?.removeChildCoordinators()
    }

    // MARK: - Public Methods

    /// 載入 Pokemon 詳細資訊
    func loadPokemonDetail() {
        guard !isLoading else { return }
        isLoading = true

        Task { [weak self] in
            guard let self else{return}
            do {
                // 1. 取得 Pokemon 詳細資料（背景執行緒）
                let detail = try await self.apiService.fetchPokemonDetail(id: pokemonId)

                // 2. 轉換為 UI Model
                let item = PokemonDetailItemModel(
                    id: detail.id,
                    name: detail.name.capitalized,
                    imageURL: detail.sprites.other?.officialArtwork?.frontDefault,
                    height: detail.height,
                    weight: detail.weight,
                    baseExperience: detail.baseExperience,
                    abilities: detail.abilities.map { $0.ability.name.capitalized },
                    types: detail.types.map { $0.type.name.capitalized },
                    stats: detail.stats.map { StatItem(
                        name: $0.stat.name.capitalized,
                        baseStat: $0.baseStat,
                        effort: $0.effort
                    )}
                )

                // 3. 更新 Actor 資料
                let newItem = await self.dataStore.updatePokemon(item)

                // 4. 切回 MainActor 更新 UI
                await MainActor.run { [weak self] in
                    guard let self = self else { return }
                    self.pokemon = newItem
                    self.isLoading = false
                }

            } catch {
                await MainActor.run { [weak self] in
                    self?.isLoading = false
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    /// 切換收藏狀態
    func toggleFavorite() {
        Task { [weak self] in
            guard let self else{return}
            guard self.pokemon != nil else { return }

            // 透過 DataStore 切換收藏狀態
            guard let isFavorite = await self.dataStore.toggleFavorite() else { return }

            // 切回 MainActor 更新 UI
            await MainActor.run { [weak self] in
                guard let self = self else { return }
                self.pokemon?.isFavorite = isFavorite
            }
        }
    }

    // MARK: - Notification Handlers

    @objc private func handleFavoritesDidChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let pokemonId = userInfo[FavoritesNotificationKey.pokemonId] as? Int,
              let isFavorite = userInfo[FavoritesNotificationKey.isFavorite] as? Bool else {
            return
        }

        // 如果是當前顯示的 Pokemon，更新收藏狀態
        Task { [weak self] in
            guard let self else{return}
            guard let currentPokemon = self.pokemon, currentPokemon.id == pokemonId else {
                return
            }

            // 更新 Actor 資料
            await self.dataStore.updateFavoriteStatus(isFavorite: isFavorite)

            // 切回 MainActor 更新 UI
            await MainActor.run { [weak self] in
                guard let self = self else { return }
                self.pokemon?.isFavorite = isFavorite
            }
        }
    }
}
