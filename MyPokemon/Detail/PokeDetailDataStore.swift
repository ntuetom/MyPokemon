//
//  PokeDetailDataStore.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

// MARK: - Data Store Actor

actor PokeDetailDataStore {
    private(set) var pokemon: PokemonDetailItemModel?

    func updatePokemon(_ pokemon: PokemonDetailItemModel) {
        self.pokemon = pokemon
    }

    func updateFavoriteStatus(isFavorite: Bool) {
        self.pokemon?.isFavorite = isFavorite
    }

    func getPokemon() -> PokemonDetailItemModel? {
        return pokemon
    }
}
