//
//  PokeListViewModel.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation
import Combine

// MARK: - Pokemon List Item (用於 UI 顯示)

struct PokemonListItemModel: Identifiable {
    let id: Int
    let name: String
    let imageURL: String?
    let types: [String]
    var isFavorite: Bool = false
}

// MARK: - ViewModel Protocol

protocol PokeListViewModelProtocol: AnyObject {
    func loadPokemons()
    func loadMorePokemons()
    func toggleFavorite(at index: Int)
    func didSelectPokemon(at index: Int)
}

// MARK: - ViewModel Implementation

class PokeListViewModel: ObservableObject, PokeListViewModelProtocol {

    // MARK: - Published Properties

    @Published var pokemons: [PokemonListItemModel] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Private Properties

    private let apiService: PokeAPIServiceProtocol
    private weak var coordinator: PokeListCoordinatorProtocol?
    private let dataStore: PokeListDataStore

    // 分頁參數
    private var currentOffset: Int = 0
    private let pageSize: Int = 20

    // MARK: - Initialization

    init(
        apiService: PokeAPIServiceProtocol,
        favoritesManager: FavoritesManagerProtocol,
        coordinator: PokeListCoordinatorProtocol?
    ) {
        self.apiService = apiService
        self.coordinator = coordinator
        self.dataStore = PokeListDataStore(favoritesManager: favoritesManager)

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

    /// 載入 Pokemon 列表
    func loadPokemons() {
        guard pokemons.count == 0 else {return}
        Task { [weak self] in
            guard let self else{return}
            do {
                // 1. 取得 Pokemon 列表（背景執行緒）
                let response = try await self.apiService.fetchPokemonList(limit: pageSize, offset: 0)

                // 2. 取得每個 Pokemon 的詳細資料（背景執行緒）
                var items: [PokemonListItemModel] = []

                for (index, _) in response.results.enumerated() {
                    let pokemonId = index + 1
                    let detail = try await apiService.fetchPokemonDetail(id: pokemonId)

                    let item = PokemonListItemModel(
                        id: detail.id,
                        name: detail.name.capitalized,
                        imageURL: detail.sprites.other?.officialArtwork?.frontDefault,
                        types: detail.types.map { $0.type.name.capitalized }
                    )
                    items.append(item)
                }

                // 3. 更新 Actor 資料
                let newPokemons = await self.dataStore.updatePokemons(items)

                // 4. 切回 MainActor 更新 UI
                await MainActor.run { [weak self] in
                    guard let self = self else { return }
                    self.pokemons = newPokemons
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

    /// 載入更多 Pokemon（分頁）
    func loadMorePokemons() {
        guard !isLoading else { return }
        isLoading = true
        Task { [weak self] in
            guard let self else{return}
            do {
                // 1. 取得下一頁 Pokemon 列表
                let response = try await self.apiService.fetchPokemonList(limit: self.pageSize, offset: self.pokemons.count)

                // 2. 取得每個 Pokemon 的詳細資料
                var items: [PokemonListItemModel] = []
                let currentCount = self.pokemons.count
                for (index, _) in response.results.enumerated() {
                    let pokemonId = currentCount + index + 1
                    let detail = try await apiService.fetchPokemonDetail(id: pokemonId)

                    let item = PokemonListItemModel(
                        id: detail.id,
                        name: detail.name.capitalized,
                        imageURL: detail.sprites.other?.officialArtwork?.frontDefault,
                        types: detail.types.map { $0.type.name.capitalized }
                    )
                    items.append(item)
                }

                // 3. 更新 Actor 資料（追加）
                let allPokemons = await self.dataStore.appendPokemons(items)

                // 4. 切回 MainActor 更新 UI
                await MainActor.run { [weak self] in
                    guard let self = self else { return }
                    self.pokemons = allPokemons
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
    func toggleFavorite(at index: Int) {
        Task { [weak self] in
            guard let self else{return}
            
            guard index < self.pokemons.count else { return }

            // 透過 DataStore 切換收藏狀態
            guard let isFavorite = await self.dataStore.toggleFavorite(at: index) else { return }

            // 切回 MainActor 更新 UI
            await MainActor.run { [weak self] in
                guard let self = self, index < self.pokemons.count else { return }
                self.pokemons[index].isFavorite = isFavorite
            }
        }
    }

    /// 點擊 Pokemon Cell
    func didSelectPokemon(at index: Int) {
        guard index < pokemons.count else { return }
        let pokemon = pokemons[index]
        coordinator?.showPokemonDetail(id: pokemon.id)
    }

    // MARK: - Notification Handlers

    @objc private func handleFavoritesDidChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let pokemonId = userInfo[FavoritesNotificationKey.pokemonId] as? Int,
              let isFavorite = userInfo[FavoritesNotificationKey.isFavorite] as? Bool else {
            return
        }

        // 找到對應的 Pokemon 並更新收藏狀態
        Task { [weak self] in
            guard let self else{return}
            // 1. 從快取中找到對應的 Pokemon index
            guard let index = self.pokemons.firstIndex(where: { $0.id == pokemonId }) else {
                return
            }

            // 2. 更新 Actor 資料
            await self.dataStore.updateFavoriteStatus(at: index, isFavorite: isFavorite)

            // 3. 切回 MainActor 更新 UI
            await MainActor.run { [weak self] in
                guard let self = self, index < self.pokemons.count else { return }
                self.pokemons[index].isFavorite = isFavorite
            }
        }
    }
}
