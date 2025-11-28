//
//  MockPokeAPIService.swift
//  MyPokemonTests
//
//  Created on 2025-11-28.
//

import Foundation
@testable import MyPokemon

class MockPokeAPIService: PokeAPIServiceProtocol {

    // 控制返回的数据
    var mockPokemonList: PaginatedResponse<PokemonListItem>?
    var mockPokemonDetail: PokemonDetail?
    var mockTypeList: PaginatedResponse<TypeListItem>?
    var mockRegionList: PaginatedResponse<RegionListItem>?
    var mockRegionDetail: RegionDetail?

    // 控制是否抛出错误
    var shouldThrowError = false
    var errorToThrow: Error = NSError(domain: "MockError", code: -1, userInfo: nil)

    // 记录调用次数
    var fetchPokemonListCallCount = 0
    var fetchPokemonDetailCallCount = 0
    var fetchTypeListCallCount = 0
    var fetchRegionListCallCount = 0
    var fetchRegionDetailCallCount = 0

    // MARK: - Mock Implementation

    func fetchPokemonList(limit: Int, offset: Int) async throws -> PaginatedResponse<PokemonListItem> {
        fetchPokemonListCallCount += 1

        if shouldThrowError {
            throw errorToThrow
        }

        guard let response = mockPokemonList else {
            throw NSError(domain: "MockError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No mock data"])
        }

        return response
    }

    func fetchPokemonDetail(id: Int) async throws -> PokemonDetail {
        fetchPokemonDetailCallCount += 1

        if shouldThrowError {
            throw errorToThrow
        }

        guard let detail = mockPokemonDetail else {
            throw NSError(domain: "MockError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No mock data"])
        }

        return detail
    }

    func fetchTypeList(limit: Int, offset: Int) async throws -> PaginatedResponse<TypeListItem> {
        fetchTypeListCallCount += 1

        if shouldThrowError {
            throw errorToThrow
        }

        guard let response = mockTypeList else {
            throw NSError(domain: "MockError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No mock data"])
        }

        return response
    }

    func fetchRegionList() async throws -> PaginatedResponse<RegionListItem> {
        fetchRegionListCallCount += 1

        if shouldThrowError {
            throw errorToThrow
        }

        guard let response = mockRegionList else {
            throw NSError(domain: "MockError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No mock data"])
        }

        return response
    }

    func fetchRegionDetail(id: Int) async throws -> RegionDetail {
        fetchRegionDetailCallCount += 1

        if shouldThrowError {
            throw errorToThrow
        }

        guard let detail = mockRegionDetail else {
            throw NSError(domain: "MockError", code: -1, userInfo: [NSLocalizedDescriptionKey: "No mock data"])
        }

        return detail
    }
}
