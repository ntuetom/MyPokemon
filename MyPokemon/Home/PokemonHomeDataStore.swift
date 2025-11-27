//
//  HomeDataStore.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/27.
//

// MARK: - Data Store Actor

actor PokemonHomeDataStore {
    private(set) var featuredPokemons: [FeaturedPokemonItem] = []
    private(set) var types: [TypeListItem] = []
    private(set) var regions: [RegionItem] = []

    func updateFeaturedPokemons(_ pokemons: [FeaturedPokemonItem]) -> [FeaturedPokemonItem] {
        self.featuredPokemons = pokemons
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
