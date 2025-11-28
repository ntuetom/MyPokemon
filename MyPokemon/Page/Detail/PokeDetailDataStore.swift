//
//  PokeDetailDataStore.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

// MARK: - Data Store Actor

actor PokeDetailDataStore {
    private let favoritesManager: FavoritesManagerProtocol
    private(set) var pokemon: PokemonDetailItemModel?

    init(favoritesManager: FavoritesManagerProtocol) {
        self.favoritesManager = favoritesManager
    }

    func updatePokemon(_ pokemon: PokemonDetailItemModel) -> PokemonDetailItemModel {
        var newPoke = pokemon
        newPoke.isFavorite = favoritesManager.isFavorite(pokemonId: pokemon.id)
        self.pokemon = newPoke
        return newPoke
    }

    func toggleFavorite() -> Bool? {
        guard let pokemon = pokemon else { return nil }

        // 切換收藏狀態
        favoritesManager.toggleFavorite(pokemonId: pokemon.id)
        let isFavorite = favoritesManager.isFavorite(pokemonId: pokemon.id)

        // 更新快取
        self.pokemon?.isFavorite = isFavorite
        return isFavorite
    }

    func updateFavoriteStatus(isFavorite: Bool) {
        self.pokemon?.isFavorite = isFavorite
    }

    func getPokemon() -> PokemonDetailItemModel? {
        return pokemon
    }
}
