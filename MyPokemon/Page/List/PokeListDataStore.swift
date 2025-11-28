//
//  PokeListDataStore.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/27.
//

// MARK: - Data Store Actor

actor PokeListDataStore {
    private let favoritesManager: FavoritesManagerProtocol
    private(set) var pokemons: [PokemonListItemModel] = []

    init(favoritesManager: FavoritesManagerProtocol) {
        self.favoritesManager = favoritesManager
    }

    func updatePokemons(_ pokemons: [PokemonListItemModel]) -> [PokemonListItemModel] {
        var newPokes = pokemons
        newPokes.enumerated().forEach { i, element in
            newPokes[i].isFavorite = favoritesManager.isFavorite(pokemonId: element.id)
        }
        self.pokemons = newPokes
        return self.pokemons
    }

    func appendPokemons(_ newPokemons: [PokemonListItemModel]) -> [PokemonListItemModel] {
        var newPokes = newPokemons
        newPokes.enumerated().forEach { i, element in
            newPokes[i].isFavorite = favoritesManager.isFavorite(pokemonId: element.id)
        }
        self.pokemons.append(contentsOf: newPokes)
        return pokemons
    }

    func toggleFavorite(at index: Int) -> Bool? {
        guard index < pokemons.count else { return nil }
        let pokemonId = pokemons[index].id

        // 切換收藏狀態
        favoritesManager.toggleFavorite(pokemonId: pokemonId)
        let isFavorite = favoritesManager.isFavorite(pokemonId: pokemonId)

        // 更新快取
        pokemons[index].isFavorite = isFavorite
        return isFavorite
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
