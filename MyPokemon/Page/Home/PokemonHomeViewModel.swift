//
//  PokemonHomeViewModel.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation

// MARK: - Featured Pokemon Item (用於 UI 顯示)

struct FeaturedPokemonItem {
    let id: Int
    let name: String
    let imageURL: String?
    let types: [String]
    var isFavorite: Bool = false
}

// MARK: - Region Item (用於 UI 顯示)

struct RegionItem {
    let id: Int
    let name: String
    let locationCount: Int
}

// MARK: - ViewModel Protocol

protocol PokemonHomeViewModelProtocol: AnyObject {
    var featuredPokemons: [FeaturedPokemonItem] { get }
    var types: [TypeListItem] { get }
    var regions: [RegionItem] { get }
    var onDataUpdated: ((Int?) -> Void)? { get set }
    var onTypesUpdated: (() -> Void)? { get set }
    var onRegionsUpdated: (() -> Void)? { get set }
    var onError: ((String) -> Void)? { get set }

    func loadFeaturedPokemons()
    func loadTypes()
    func loadRegions()
    func toggleFavorite(at index: Int)
    func didSelectPokemon(at index: Int)
    func didTapFeaturedSeeMore()
}

// MARK: - ViewModel Implementation

class PokemonHomeViewModel: PokemonHomeViewModelProtocol {

    // MARK: - Properties

    private let apiService: PokeAPIServiceProtocol
    private weak var coordinator: PokemonHomeCoordinatorProtocol?
    private let dataStore: PokemonHomeDataStore

    private(set) var featuredPokemons: [FeaturedPokemonItem] = []
    private(set) var types: [TypeListItem] = []
    private(set) var regions: [RegionItem] = []

    var onDataUpdated: ((Int?) -> Void)?
    var onTypesUpdated: (() -> Void)?
    var onRegionsUpdated: (() -> Void)?
    var onError: ((String) -> Void)?

    // MARK: - Initialization

    init(
        apiService: PokeAPIServiceProtocol,
        favoritesManager: FavoritesManagerProtocol,
        coordinator: PokemonHomeCoordinatorProtocol?
    ) {
        self.apiService = apiService
        self.coordinator = coordinator
        self.dataStore = PokemonHomeDataStore(favoritesManager: favoritesManager)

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

    /// 載入前 9 個 Featured Pokemon
    func loadFeaturedPokemons() {
        Task { [weak self] in
            guard let self else{return}
            do {
                // 1. 取得前 9 個 Pokemon 列表（背景執行緒）
                let response = try await self.apiService.fetchPokemonList(limit: 9, offset: 0)

                // 2. 取得每個 Pokemon 的詳細資料（背景執行緒）
                var items: [FeaturedPokemonItem] = []

                for (index, _) in response.results.enumerated() {
                    let pokemonId = index + 1 // Pokemon ID 從 1 開始
                    let detail = try await apiService.fetchPokemonDetail(id: pokemonId)

                    let item = FeaturedPokemonItem(
                        id: detail.id,
                        name: detail.name.capitalized,
                        imageURL: detail.sprites.other?.officialArtwork?.frontDefault,
                        types: detail.types.map { $0.type.name.capitalized }
                    )
                    items.append(item)
                }

                // 3. 更新 Actor 資料
                let newItems = await self.dataStore.updateFeaturedPokemons(items)

                // 4. 切回 MainActor 更新快取和 UI
                await MainActor.run { [weak self] in
                    self?.featuredPokemons = newItems
                    self?.onDataUpdated?(nil) // 載入資料時重新載入全部
                }

            } catch {
                await MainActor.run { [weak self] in
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }

    /// 切換收藏狀態
    func toggleFavorite(at index: Int) {
        Task { [weak self] in
            guard let self else{return}
            // 1. 從快取中獲取 Pokemon（同步）
            guard index < self.featuredPokemons.count else { return }

            // 2. 透過 DataStore 切換收藏狀態
            guard let isFavorite = await self.dataStore.toggleFavorite(at: index) else { return }

            // 3. 切回 MainActor 更新快取和 UI
            await MainActor.run { [weak self] in
                guard let self = self, index < self.featuredPokemons.count else { return }
                self.featuredPokemons[index].isFavorite = isFavorite
                self.onDataUpdated?(index)
            }
        }
    }

    /// 點擊 Pokemon Cell
    func didSelectPokemon(at index: Int) {
        guard index < featuredPokemons.count else { return }
        let pokemon = featuredPokemons[index]
        coordinator?.showPokemonDetail(id: pokemon.id)
    }

    /// 點擊 Featured Pokemon 的 See More 按鈕
    func didTapFeaturedSeeMore() {
        coordinator?.showPokemonList()
    }

    /// 載入所有 Types
    func loadTypes() {
        Task { [weak self] in
            guard let self else{return}
            do {
                // 1. 背景執行緒執行 API 呼叫
                let response = try await self.apiService.fetchTypeList(limit: 100, offset: 0)
                let types = response.results

                // 2. 更新 Actor 資料
                let newTypes = await self.dataStore.updateTypes(types)

                // 3. 切回 MainActor 更新快取和 UI
                await MainActor.run { [weak self] in
                    self?.types = newTypes
                    self?.onTypesUpdated?()
                }
            } catch {
                await MainActor.run { [weak self] in
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }

    /// 載入前 6 個 Regions
    func loadRegions() {
        Task { [weak self] in
            guard let self else{return}
            do {
                // 1. 取得前 6 個 Region 列表（背景執行緒）
                let response = try await self.apiService.fetchRegionList()
                let regionList = Array(response.results.prefix(6))

                // 2. 取得每個 Region 的詳細資料（背景執行緒）
                var items: [RegionItem] = []

                for (index, _) in regionList.enumerated() {
                    let regionId = index + 1 // Region ID 從 1 開始
                    let detail = try await apiService.fetchRegionDetail(id: regionId)

                    let item = RegionItem(
                        id: detail.id,
                        name: detail.name.capitalized,
                        locationCount: detail.locations.count
                    )
                    items.append(item)
                }

                // 3. 更新 Actor 資料
                let newRegions = await self.dataStore.updateRegions(items)

                // 4. 切回 MainActor 更新快取和 UI
                await MainActor.run { [weak self] in
                    self?.regions = newRegions
                    self?.onRegionsUpdated?()
                }

            } catch {
                await MainActor.run { [weak self] in
                    self?.onError?(error.localizedDescription)
                }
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

        // 找到對應的 Pokemon 並更新收藏狀態
        Task { [weak self] in
            guard let self else{return}
            // 1. 從快取中找到對應的 Pokemon index
            guard let index = self.featuredPokemons.firstIndex(where: { $0.id == pokemonId }) else {
                return
            }

            // 2. 更新 Actor 資料
            await self.dataStore.updateFavoriteStatus(at: index, isFavorite: isFavorite)

            // 3. 切回 MainActor 更新快取和 UI
            await MainActor.run { [weak self] in
                guard let self = self, index < self.featuredPokemons.count else { return }
                self.featuredPokemons[index].isFavorite = isFavorite
                self.onDataUpdated?(index)
            }
        }
    }
}
