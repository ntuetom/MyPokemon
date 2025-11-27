//
//  PokeAPIService.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation

protocol PokeAPIServiceProtocol {
    func fetchPokemonList(limit: Int, offset: Int) async throws -> PaginatedResponse<PokemonListItem>
    func fetchPokemonDetail(id: Int) async throws -> PokemonDetail
    func fetchTypeList(limit: Int, offset: Int) async throws -> PaginatedResponse<TypeListItem>
    func fetchRegionList() async throws -> PaginatedResponse<RegionListItem>
    func fetchRegionDetail(id: Int) async throws -> RegionDetail
}

class PokeAPIService: PokeAPIServiceProtocol {

    static let shared = PokeAPIService()

    private let baseURL = "https://pokeapi.co/api/v2"
    private let networkService: NetworkServiceProtocol

    init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }

    // MARK: - API 1: 取得 Pokemon 列表
    /// 取得 Pokemon 列表
    /// - Parameters:
    ///   - limit: 每頁數量 (預設20)
    ///   - offset: 起始位置（用於分頁）
    /// - Returns: Pokemon 列表的分頁回應
    func fetchPokemonList(limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<PokemonListItem> {
        guard let url = URL(string: "\(baseURL)/pokemon?limit=\(limit)&offset=\(offset)") else {
            throw NetworkError.invalidURL
        }
        return try await networkService.request(url: url)
    }

    // MARK: - API 2: 取得 Pokemon 詳細資訊
    /// 取得 Pokemon 詳細資訊
    /// - Parameter id: Pokemon ID
    /// - Returns: Pokemon 詳細資料
    func fetchPokemonDetail(id: Int) async throws -> PokemonDetail {
        guard let url = URL(string: "\(baseURL)/pokemon/\(id)") else {
            throw NetworkError.invalidURL
        }
        return try await networkService.request(url: url)
    }

    // MARK: - API 3: 取得 Type 列表
    /// 取得 Type 列表
    /// - Parameters:
    ///   - limit: 每頁數量 (預設20)
    ///   - offset: 起始位置（用於分頁）
    /// - Returns: Type 列表的分頁回應
    func fetchTypeList(limit: Int = 20, offset: Int = 0) async throws -> PaginatedResponse<TypeListItem> {
        guard let url = URL(string: "\(baseURL)/type?limit=\(limit)&offset=\(offset)") else {
            throw NetworkError.invalidURL
        }
        return try await networkService.request(url: url)
    }

    // MARK: - API 4: 取得 Region 列表
    /// 取得 Region 列表
    /// - Returns: Region 列表的分頁回應
    func fetchRegionList() async throws -> PaginatedResponse<RegionListItem> {
        guard let url = URL(string: "\(baseURL)/region") else {
            throw NetworkError.invalidURL
        }
        return try await networkService.request(url: url)
    }

    // MARK: - API 5: 取得 Region 詳細資訊
    /// 取得 Region 詳細資訊
    /// - Parameter id: Region ID
    /// - Returns: Region 詳細資料
    func fetchRegionDetail(id: Int) async throws -> RegionDetail {
        guard let url = URL(string: "\(baseURL)/region/\(id)") else {
            throw NetworkError.invalidURL
        }
        return try await networkService.request(url: url)
    }
}
