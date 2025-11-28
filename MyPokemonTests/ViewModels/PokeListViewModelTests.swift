//
//  PokeListViewModelTests.swift
//  MyPokemonTests
//
//  Created on 2025-11-28.
//

import XCTest
import Combine
@testable import MyPokemon

@MainActor
final class PokeListViewModelTests: XCTestCase {

    var sut: PokeListViewModel!
    var mockAPIService: MockPokeAPIService!
    var mockFavoritesManager: MockFavoritesManager!
    var mockCoordinator: MockPokeListCoordinator!
    var cancellables: Set<AnyCancellable>!

    override func setUpWithError() throws {
        try super.setUpWithError()

        mockAPIService = MockPokeAPIService()
        mockFavoritesManager = MockFavoritesManager()
        mockCoordinator = MockPokeListCoordinator()
        cancellables = []

        sut = PokeListViewModel(
            apiService: mockAPIService,
            favoritesManager: mockFavoritesManager,
            coordinator: mockCoordinator
        )
    }

    override func tearDownWithError() throws {
        sut = nil
        mockAPIService = nil
        mockFavoritesManager = nil
        mockCoordinator = nil
        cancellables = nil

        try super.tearDownWithError()
    }

    // MARK: - Load Pokemons Tests

    func testLoadPokemons_Success() async throws {
        // Given
       
        let mockResponse: PaginatedResponse<PokemonListItem> = .init(
            count: 20,
            next: "https://pokeapi.co/api/v2/pokemon?offset=20&limit=20",
            previous: nil,
            results: [
                PokemonListItem(name: "bulbasaur", url: "https://pokeapi.co/api/v2/pokemon/1/")
            ]
        )

        let mockDetail = createMockPokemonDetail(id: 1, name: "bulbasaur", types: ["grass", "poison"])

        mockAPIService.mockPokemonList = mockResponse
        mockAPIService.mockPokemonDetail = mockDetail

        let expectation = XCTestExpectation(description: "Pokemons loaded")

        sut.$pokemons
            .dropFirst() // 跳过初始空值
            .sink { pokemons in
                if !pokemons.isEmpty {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When
        sut.loadPokemons()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertEqual(sut.pokemons.count, 1)
        XCTAssertEqual(sut.pokemons.first?.name, "Bulbasaur")
        XCTAssertEqual(sut.pokemons.first?.id, 1)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(mockAPIService.fetchPokemonListCallCount, 1)
        XCTAssertEqual(mockAPIService.fetchPokemonDetailCallCount, 1)
    }

    func testLoadPokemons_Failure() async throws {
        // Given
        mockAPIService.shouldThrowError = true
        mockAPIService.errorToThrow = NSError(domain: "TestError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Network error"])

        let expectation = XCTestExpectation(description: "Error message set")

        sut.$errorMessage
            .dropFirst()
            .sink { errorMessage in
                if errorMessage != nil {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When
        sut.loadPokemons()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertNotNil(sut.errorMessage)
        XCTAssertTrue(sut.pokemons.isEmpty)
        XCTAssertFalse(sut.isLoading)
    }

    // MARK: - Load More Pokemons Tests

    func testLoadMorePokemons_Success() async throws {
        // Given - 先加载第一页
        await setupInitialPokemons()

        let mockResponse: PaginatedResponse<PokemonListItem> = .init(
            count: 40,
            next: "https://pokeapi.co/api/v2/pokemon?offset=40&limit=20",
            previous: "https://pokeapi.co/api/v2/pokemon?offset=0&limit=20",
            results: [
                PokemonListItem(name: "ivysaur", url: "https://pokeapi.co/api/v2/pokemon/21/")
            ]
        )

        let mockDetail = createMockPokemonDetail(id: 21, name: "ivysaur", types: ["grass", "poison"])

        mockAPIService.mockPokemonList = mockResponse
        mockAPIService.mockPokemonDetail = mockDetail

        let expectation = XCTestExpectation(description: "More pokemons loaded")

        sut.$pokemons
            .dropFirst()
            .sink { pokemons in
                if pokemons.count == 2 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When
        sut.loadMorePokemons()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertEqual(sut.pokemons.count, 2)
        XCTAssertEqual(sut.pokemons.last?.name, "Ivysaur")
    }

    // MARK: - Toggle Favorite Tests

    func testToggleFavorite_AddToFavorites() async throws {
        // Given
        await setupInitialPokemons()

        let expectation = XCTestExpectation(description: "Favorite toggled")

        sut.$pokemons
            .dropFirst()
            .sink { pokemons in
                if let first = pokemons.first, first.isFavorite {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When
        sut.toggleFavorite(at: 0)

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertTrue(sut.pokemons[0].isFavorite)
        XCTAssertEqual(mockFavoritesManager.toggleFavoriteCallCount, 1)
    }

    func testToggleFavorite_RemoveFromFavorites() async throws {
        // Given - 先添加到收藏
        await setupInitialPokemons()

        // 第一次 toggle 添加到收藏
        let addExpectation = XCTestExpectation(description: "Favorite added")

        sut.$pokemons
            .dropFirst()
            .sink { pokemons in
                if let first = pokemons.first, first.isFavorite {
                    addExpectation.fulfill()
                }
            }
            .store(in: &cancellables)

        sut.toggleFavorite(at: 0)
        await fulfillment(of: [addExpectation], timeout: 2.0)

        // 确认已添加
        XCTAssertTrue(sut.pokemons[0].isFavorite)

        // When - 第二次 toggle 移除收藏
        let removeExpectation = XCTestExpectation(description: "Favorite removed")

        sut.$pokemons
            .dropFirst()
            .sink { pokemons in
                if let first = pokemons.first, !first.isFavorite {
                    removeExpectation.fulfill()
                }
            }
            .store(in: &cancellables)

        sut.toggleFavorite(at: 0)

        // Then
        await fulfillment(of: [removeExpectation], timeout: 2.0)
        XCTAssertFalse(sut.pokemons[0].isFavorite)
    }

    // MARK: - Navigation Tests

    func testDidSelectPokemon_CallsCoordinator() {
        // Given
        let pokemon = PokemonListItemModel(
            id: 1,
            name: "Bulbasaur",
            imageURL: nil,
            types: ["grass"]
        )

        // 手动设置 pokemons 用于测试
        sut.pokemons = [pokemon]

        // When
        sut.didSelectPokemon(at: 0)

        // Then
        XCTAssertEqual(mockCoordinator.showPokemonDetailCallCount, 1)
        XCTAssertEqual(mockCoordinator.lastPokemonDetailId, 1)
    }

    // MARK: - Notification Tests

    func testHandleFavoritesDidChange_UpdatesPokemon() async throws {
        // Given
        await setupInitialPokemons()

        let expectation = XCTestExpectation(description: "Pokemon updated from notification")

        sut.$pokemons
            .dropFirst()
            .sink { pokemons in
                if let first = pokemons.first, first.isFavorite {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When - 模拟外部触发收藏变更通知
        let userInfo: [String: Any] = [
            FavoritesNotificationKey.pokemonId: 1,
            FavoritesNotificationKey.isFavorite: true
        ]
        NotificationCenter.default.post(
            name: .favoritesDidChange,
            object: nil,
            userInfo: userInfo
        )

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertTrue(sut.pokemons[0].isFavorite)
    }

    // MARK: - Helper Methods

    private func setupInitialPokemons() async {
        let mockResponse: PaginatedResponse<PokemonListItem> = .init(
            count: 20,
            next: nil,
            previous: nil,
            results: [
                PokemonListItem(name: "bulbasaur", url: "https://pokeapi.co/api/v2/pokemon/1/")
            ]
        )

        let mockDetail = createMockPokemonDetail(id: 1, name: "bulbasaur", types: ["grass", "poison"])

        mockAPIService.mockPokemonList = mockResponse
        mockAPIService.mockPokemonDetail = mockDetail

        let expectation = XCTestExpectation(description: "Initial pokemons loaded")

        sut.$pokemons
            .dropFirst()
            .sink { pokemons in
                if !pokemons.isEmpty {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        sut.loadPokemons()

        await fulfillment(of: [expectation], timeout: 2.0)
    }

    private func createMockPokemonDetail(id: Int, name: String, types: [String]) -> PokemonDetail {
        return PokemonDetail(
            id: id,
            name: name,
            height: 7,
            weight: 69,
            baseExperience: 64,
            abilities: [],
            types: types.map { PokemonType(slot: 1, type: NamedAPIResource(name: $0, url: "")) },
            stats: [],
            sprites: PokemonSprites(
                frontDefault: "https://example.com/\(id).png",
                other: OtherSprites(officialArtwork: OfficialArtwork(frontDefault: "https://example.com/\(id).png"))
            )
        )
    }
}
