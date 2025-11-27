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
    var isFavorite: Bool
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
}

// MARK: - ViewModel Implementation

class PokemonHomeViewModel: PokemonHomeViewModelProtocol {

    // MARK: - Properties

    private let apiService: PokeAPIServiceProtocol
    private let favoritesManager: FavoritesManagerProtocol
    private weak var coordinator: PokemonHomeCoordinatorProtocol?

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
        self.favoritesManager = favoritesManager
        self.coordinator = coordinator
    }

    // MARK: - Public Methods

    /// 載入前 9 個 Featured Pokemon
    func loadFeaturedPokemons() {
        Task { @MainActor in
            do {
                // 1. 取得前 9 個 Pokemon 列表
                let response = try await apiService.fetchPokemonList(limit: 9, offset: 0)

                // 2. 取得每個 Pokemon 的詳細資料
                var items: [FeaturedPokemonItem] = []

                for (index, pokemon) in response.results.enumerated() {
                    let pokemonId = index + 1 // Pokemon ID 從 1 開始
                    let detail = try await apiService.fetchPokemonDetail(id: pokemonId)

                    let item = FeaturedPokemonItem(
                        id: detail.id,
                        name: detail.name.capitalized,
                        imageURL: detail.sprites.other?.officialArtwork?.frontDefault,
                        types: detail.types.map { $0.type.name.capitalized },
                        isFavorite: favoritesManager.isFavorite(pokemonId: detail.id)
                    )
                    items.append(item)
                }

                self.featuredPokemons = items
                self.onDataUpdated?(nil) // 載入資料時重新載入全部

            } catch {
                self.onError?(error.localizedDescription)
            }
        }
    }

    /// 切換收藏狀態
    func toggleFavorite(at index: Int) {
        guard index < featuredPokemons.count else { return }

        let pokemon = featuredPokemons[index]
        favoritesManager.toggleFavorite(pokemonId: pokemon.id)

        // 更新本地資料
        featuredPokemons[index].isFavorite = favoritesManager.isFavorite(pokemonId: pokemon.id)

        // 通知 View 更新特定 cell
        onDataUpdated?(index)
    }

    /// 點擊 Pokemon Cell
    func didSelectPokemon(at index: Int) {
        guard index < featuredPokemons.count else { return }
        let pokemon = featuredPokemons[index]
        coordinator?.showPokemonDetail(id: pokemon.id)
    }

    /// 載入所有 Types
    func loadTypes() {
        Task { @MainActor in
            do {
                let response = try await apiService.fetchTypeList(limit: 6, offset: 0)
                self.types = response.results
                self.onTypesUpdated?()
            } catch {
                self.onError?(error.localizedDescription)
            }
        }
    }

    /// 載入前 6 個 Regions
    func loadRegions() {
        Task { @MainActor in
            do {
                // 1. 取得前 6 個 Region 列表
                let response = try await apiService.fetchRegionList()
                let regionList = Array(response.results.prefix(6))

                // 2. 取得每個 Region 的詳細資料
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

                self.regions = items
                self.onRegionsUpdated?()

            } catch {
                self.onError?(error.localizedDescription)
            }
        }
    }
}
