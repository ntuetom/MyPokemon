//
//  HomeDataStore.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/27.
//

// MARK: - Data Store Actor

actor PokemonHomeDataStore {
    private let favoritesManager: FavoritesManagerProtocol
    private(set) var featuredPokemons: [FeaturedPokemonItem] = []
    private(set) var types: [TypeListItem] = []
    private(set) var regions: [RegionItem] = []

    init(favoritesManager: FavoritesManagerProtocol) {
        self.favoritesManager = favoritesManager
    }

    func updateFeaturedPokemons(_ pokemons: [FeaturedPokemonItem]) -> [FeaturedPokemonItem] {
        var newPokes = pokemons
        newPokes.enumerated().forEach { i, element in
            newPokes[i].isFavorite = favoritesManager.isFavorite(pokemonId: element.id)
        }
        self.featuredPokemons = newPokes
        return self.featuredPokemons
    }

    func updateTypes(_ types: [TypeListItem]) -> [TypeListItem] {
        self.types = types
        return self.types
    }

    func updateRegions(_ regions: [RegionItem]) -> [RegionItem] {
        self.regions = regions
        return self.regions
    }

    func toggleFavorite(at index: Int) -> Bool? {
        guard index < featuredPokemons.count else { return nil }
        let pokemonId = featuredPokemons[index].id

        // 切換收藏狀態
        favoritesManager.toggleFavorite(pokemonId: pokemonId)
        let isFavorite = favoritesManager.isFavorite(pokemonId: pokemonId)

        // 更新快取
        featuredPokemons[index].isFavorite = isFavorite
        return isFavorite
    }

    func updateFavoriteStatus(at index: Int, isFavorite: Bool) {
        guard index < featuredPokemons.count else { return }
        featuredPokemons[index].isFavorite = isFavorite
    }

    func getFeaturedPokemon(at index: Int) -> FeaturedPokemonItem? {
        guard index < featuredPokemons.count else { return nil }
        return featuredPokemons[index]
    }

    func getAllFeaturedPokemons() -> [FeaturedPokemonItem] {
        return featuredPokemons
    }

    func getAllTypes() -> [TypeListItem] {
        return types
    }

    func getAllRegions() -> [RegionItem] {
        return regions
    }
}
