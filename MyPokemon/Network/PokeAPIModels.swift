//
//  PokeAPIModels.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation

// MARK: - Common Models

struct NamedAPIResource: Codable {
    let name: String
    let url: String
}

struct PaginatedResponse<T: Codable>: Codable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [T]
}

// MARK: - Pokemon Models

struct PokemonListItem: Codable {
    let name: String
    let url: String
}

struct PokemonDetail: Codable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int
    let baseExperience: Int?
    let abilities: [PokemonAbility]
    let types: [PokemonType]
    let stats: [PokemonStat]
    let sprites: PokemonSprites
}

struct PokemonAbility: Codable {
    let ability: NamedAPIResource
    let isHidden: Bool
    let slot: Int
}

struct PokemonType: Codable {
    let slot: Int
    let type: NamedAPIResource
}

struct PokemonStat: Codable {
    let baseStat: Int
    let effort: Int
    let stat: NamedAPIResource
}

struct PokemonSprites: Codable {
    let frontDefault: String?
    let frontShiny: String?
    let backDefault: String?
    let backShiny: String?
    let other: OtherSprites?
    
    init(frontDefault: String? = nil, frontShiny: String? = nil, backDefault: String? = nil, backShiny: String? = nil, other: OtherSprites? = nil) {
        self.frontDefault = frontDefault
        self.frontShiny = frontShiny
        self.backDefault = backDefault
        self.backShiny = backShiny
        self.other = other
    }
}

struct OtherSprites: Codable {
    let officialArtwork: OfficialArtwork?

    enum CodingKeys: String, CodingKey {
        case officialArtwork = "official-artwork"
    }
}

struct OfficialArtwork: Codable {
    let frontDefault: String?
    let frontShiny: String?
    
    init(frontDefault: String? = nil, frontShiny: String? = nil) {
        self.frontDefault = frontDefault
        self.frontShiny = frontShiny
    }
}

// MARK: - Type Models

struct TypeListItem: Codable {
    let name: String
    let url: String
}

struct TypeDetail: Codable {
    let id: Int
    let name: String
    let damageRelations: TypeDamageRelations
    let pokemon: [TypePokemon]
}

struct TypeDamageRelations: Codable {
    let doubleDamageFrom: [NamedAPIResource]
    let doubleDamageTo: [NamedAPIResource]
    let halfDamageFrom: [NamedAPIResource]
    let halfDamageTo: [NamedAPIResource]
    let noDamageFrom: [NamedAPIResource]
    let noDamageTo: [NamedAPIResource]
}

struct TypePokemon: Codable {
    let slot: Int
    let pokemon: NamedAPIResource
}

// MARK: - Region Models

struct RegionListItem: Codable {
    let name: String
    let url: String
}

struct RegionDetail: Codable {
    let id: Int
    let name: String
    let locations: [NamedAPIResource]
    let mainGeneration: NamedAPIResource?
    let pokedexes: [NamedAPIResource]
    let versionGroups: [NamedAPIResource]
    
    init(id: Int, name: String, locations: [NamedAPIResource], mainGeneration: NamedAPIResource? = nil, pokedexes: [NamedAPIResource] = [], versionGroups: [NamedAPIResource] = []) {
        self.id = id
        self.name = name
        self.locations = locations
        self.mainGeneration = mainGeneration
        self.pokedexes = pokedexes
        self.versionGroups = versionGroups
    }
}
