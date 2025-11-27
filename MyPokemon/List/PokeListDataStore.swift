//
//  PokeListDataStore.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/27.
//

// MARK: - Data Store Actor

actor PokeListDataStore {
    private(set) var pokemons: [PokemonListItemModel] = []

    func updatePokemons(_ pokemons: [PokemonListItemModel]) -> [PokemonListItemModel] {
        self.pokemons = pokemons
        return pokemons
    }

    func appendPokemons(_ newPokemons: [PokemonListItemModel]) -> [PokemonListItemModel] {
        self.pokemons.append(contentsOf: newPokemons)
        return pokemons
    }

    func updateFavoriteStatus(at index: Int, isFavorite: Bool) {
        guard index < pokemons.count else { return }
        pokemons[index].isFavorite = isFavorite
    }

    func getPokemon(at index: Int) -> PokemonListItemModel? {
        guard index < pokemons.count else { return nil }
        return pokemons[index]
    }

    func getAllPokemons() -> [PokemonListItemModel] {
        return pokemons
    }
}
