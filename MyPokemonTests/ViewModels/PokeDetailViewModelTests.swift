//
//  PokeDetailViewModelTests.swift
//  MyPokemonTests
//
//  Created on 2025-11-28.
//

import XCTest
import Combine
@testable import MyPokemon

@MainActor
final class PokeDetailViewModelTests: XCTestCase {

    var sut: PokeDetailViewModel!
    var mockAPIService: MockPokeAPIService!
    var mockFavoritesManager: MockFavoritesManager!
    var mockCoordinator: MockPokeDetailCoordinator!
    var cancellables: Set<AnyCancellable>!

    override func setUpWithError() throws {
        try super.setUpWithError()

        mockAPIService = MockPokeAPIService()
        mockFavoritesManager = MockFavoritesManager()
        mockCoordinator = MockPokeDetailCoordinator()
        cancellables = []
    }

    override func tearDownWithError() throws {
        sut = nil
        mockAPIService = nil
        mockFavoritesManager = nil
        mockCoordinator = nil
        cancellables = nil

        try super.tearDownWithError()
    }

    // MARK: - Load Pokemon Detail Tests

    func testLoadPokemonDetail_Success() async throws {
        // Given
        let pokemonId = 25 // Pikachu
        let mockDetail = createMockPokemonDetail(
            id: pokemonId,
            name: "pikachu",
            types: ["electric"],
            height: 4,
            weight: 60,
            stats: [
                ("hp", 35),
                ("attack", 55),
                ("defense", 40)
            ]
        )

        mockAPIService.mockPokemonDetail = mockDetail

        sut = PokeDetailViewModel(
            pokemonId: pokemonId,
            apiService: mockAPIService,
            favoritesManager: mockFavoritesManager,
            coordinator: mockCoordinator
        )

        let expectation = XCTestExpectation(description: "Pokemon detail loaded")

        sut.$pokemon
            .dropFirst()
            .sink { pokemon in
                if pokemon != nil {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When
        sut.loadPokemonDetail()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertNotNil(sut.pokemon)
        XCTAssertEqual(sut.pokemon?.id, pokemonId)
        XCTAssertEqual(sut.pokemon?.name, "Pikachu")
        XCTAssertEqual(sut.pokemon?.types, ["Electric"])
        XCTAssertEqual(sut.pokemon?.height, 4)
        XCTAssertEqual(sut.pokemon?.weight, 60)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(mockAPIService.fetchPokemonDetailCallCount, 1)
    }

    func testLoadPokemonDetail_Failure() async throws {
        // Given
        let pokemonId = 1
        mockAPIService.shouldThrowError = true
        mockAPIService.errorToThrow = NSError(
            domain: "TestError",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "Network error"]
        )

        sut = PokeDetailViewModel(
            pokemonId: pokemonId,
            apiService: mockAPIService,
            favoritesManager: mockFavoritesManager,
            coordinator: mockCoordinator
        )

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
        sut.loadPokemonDetail()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertNotNil(sut.errorMessage)
        XCTAssertNil(sut.pokemon)
        XCTAssertFalse(sut.isLoading)
    }

    func testLoadPokemonDetail_WithFavorite() async throws {
        // Given
        let pokemonId = 1
        mockFavoritesManager.setFavorites([pokemonId])

        let mockDetail = createMockPokemonDetail(
            id: pokemonId,
            name: "bulbasaur",
            types: ["grass", "poison"]
        )

        mockAPIService.mockPokemonDetail = mockDetail

        sut = PokeDetailViewModel(
            pokemonId: pokemonId,
            apiService: mockAPIService,
            favoritesManager: mockFavoritesManager,
            coordinator: mockCoordinator
        )

        let expectation = XCTestExpectation(description: "Pokemon detail loaded with favorite")

        sut.$pokemon
            .dropFirst()
            .sink { pokemon in
                if pokemon != nil {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When
        sut.loadPokemonDetail()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertTrue(sut.pokemon!.isFavorite)
    }

    // MARK: - Toggle Favorite Tests

    func testToggleFavorite_AddToFavorites() async throws {
        // Given
        let pokemonId = 1
        await setupPokemonDetail(id: pokemonId)

        XCTAssertFalse(sut.pokemon!.isFavorite)

        let expectation = XCTestExpectation(description: "Favorite toggled")

        sut.$pokemon
            .dropFirst()
            .sink { pokemon in
                if pokemon?.isFavorite == true {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When
        sut.toggleFavorite()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertTrue(sut.pokemon!.isFavorite)
        XCTAssertEqual(mockFavoritesManager.toggleFavoriteCallCount, 1)
    }

    func testToggleFavorite_RemoveFromFavorites() async throws {
        // Given
        let pokemonId = 1
        await setupPokemonDetail(id: pokemonId)

        // 先添加到收藏
        let addExpectation = XCTestExpectation(description: "Favorite added")
        sut.$pokemon
            .dropFirst()
            .sink { pokemon in
                if pokemon?.isFavorite == true {
                    addExpectation.fulfill()
                }
            }
            .store(in: &cancellables)

        sut.toggleFavorite()
        await fulfillment(of: [addExpectation], timeout: 2.0)

        XCTAssertTrue(sut.pokemon!.isFavorite)

        // When - 从收藏中移除
        let removeExpectation = XCTestExpectation(description: "Favorite removed")
        sut.$pokemon
            .dropFirst()
            .sink { pokemon in
                if pokemon?.isFavorite == false {
                    removeExpectation.fulfill()
                }
            }
            .store(in: &cancellables)

        sut.toggleFavorite()

        // Then
        await fulfillment(of: [removeExpectation], timeout: 2.0)
        XCTAssertFalse(sut.pokemon!.isFavorite)
        XCTAssertEqual(mockFavoritesManager.toggleFavoriteCallCount, 2)
    }

    func testToggleFavorite_WhenNoPokemonLoaded_DoesNothing() async throws {
        // Given
        let pokemonId = 1
        sut = PokeDetailViewModel(
            pokemonId: pokemonId,
            apiService: mockAPIService,
            favoritesManager: mockFavoritesManager,
            coordinator: mockCoordinator
        )

        // When
        sut.toggleFavorite()

        // Then - 等待一小段时间确保没有崩溃
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 秒
        XCTAssertEqual(mockFavoritesManager.toggleFavoriteCallCount, 0)
    }

    // MARK: - Notification Tests

    func testHandleFavoritesDidChange_UpdatesPokemon() async throws {
        // Given
        let pokemonId = 1
        await setupPokemonDetail(id: pokemonId)

        XCTAssertFalse(sut.pokemon!.isFavorite)

        let expectation = XCTestExpectation(description: "Pokemon updated from notification")

        sut.$pokemon
            .dropFirst()
            .sink { pokemon in
                if pokemon?.isFavorite == true {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When - 模拟外部触发收藏变更通知
        let userInfo: [String: Any] = [
            FavoritesNotificationKey.pokemonId: pokemonId,
            FavoritesNotificationKey.isFavorite: true
        ]
        NotificationCenter.default.post(
            name: .favoritesDidChange,
            object: nil,
            userInfo: userInfo
        )

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)
        XCTAssertTrue(sut.pokemon!.isFavorite)
    }

    func testHandleFavoritesDidChange_DifferentPokemon_NoUpdate() async throws {
        // Given
        let pokemonId = 1
        await setupPokemonDetail(id: pokemonId)

        var updateCount = 0
        sut.$pokemon
            .dropFirst()
            .sink { _ in
                updateCount += 1
            }
            .store(in: &cancellables)

        // When - 发送不同 Pokemon ID 的通知
        let userInfo: [String: Any] = [
            FavoritesNotificationKey.pokemonId: 999,
            FavoritesNotificationKey.isFavorite: true
        ]
        NotificationCenter.default.post(
            name: .favoritesDidChange,
            object: nil,
            userInfo: userInfo
        )

        // Then - 等待一小段时间确保不会被更新
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 秒
        XCTAssertEqual(updateCount, 0)
        XCTAssertFalse(sut.pokemon!.isFavorite)
    }

    // MARK: - Stats Tests

    func testLoadPokemonDetail_WithStats_ParsesCorrectly() async throws {
        // Given
        let pokemonId = 1
        let mockDetail = createMockPokemonDetail(
            id: pokemonId,
            name: "bulbasaur",
            types: ["grass", "poison"],
            height: 7,
            weight: 69,
            stats: [
                ("hp", 45),
                ("attack", 49),
                ("defense", 49),
                ("special-attack", 65),
                ("special-defense", 65),
                ("speed", 45)
            ]
        )

        mockAPIService.mockPokemonDetail = mockDetail

        sut = PokeDetailViewModel(
            pokemonId: pokemonId,
            apiService: mockAPIService,
            favoritesManager: mockFavoritesManager,
            coordinator: mockCoordinator
        )

        let expectation = XCTestExpectation(description: "Pokemon detail with stats loaded")

        sut.$pokemon
            .dropFirst()
            .sink { pokemon in
                if pokemon != nil {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        // When
        sut.loadPokemonDetail()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertEqual(sut.pokemon!.stats.count, 6)
        XCTAssertEqual(sut.pokemon!.stats[0].name, "Hp")
        XCTAssertEqual(sut.pokemon!.stats[0].baseStat, 45)
    }

    // MARK: - Helper Methods

    private func setupPokemonDetail(id: Int) async {
        let mockDetail = createMockPokemonDetail(
            id: id,
            name: "bulbasaur",
            types: ["grass", "poison"]
        )

        mockAPIService.mockPokemonDetail = mockDetail

        sut = PokeDetailViewModel(
            pokemonId: id,
            apiService: mockAPIService,
            favoritesManager: mockFavoritesManager,
            coordinator: mockCoordinator
        )

        let expectation = XCTestExpectation(description: "Pokemon detail loaded")

        sut.$pokemon
            .dropFirst()
            .sink { pokemon in
                if pokemon != nil {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)

        sut.loadPokemonDetail()

        await fulfillment(of: [expectation], timeout: 2.0)
    }

    private func createMockPokemonDetail(
        id: Int,
        name: String,
        types: [String],
        height: Int = 7,
        weight: Int = 69,
        stats: [(String, Int)] = []
    ) -> PokemonDetail {
        let statItems = stats.isEmpty ? [
            ("hp", 45),
            ("attack", 49),
            ("defense", 49)
        ] : stats

        return PokemonDetail(
            id: id,
            name: name,
            height: height,
            weight: weight,
            baseExperience: 64,
            abilities: [
                PokemonAbility(
                    ability: NamedAPIResource(name: "overgrow", url: ""),
                    isHidden: false,
                    slot: 1
                )
            ],
            types: types.map { PokemonType(slot: 1, type: NamedAPIResource(name: $0, url: "")) },
            stats: statItems.map {
                PokemonStat(
                    baseStat: $0.1,
                    effort: 0,
                    stat: NamedAPIResource(name: $0.0, url: "")
                )
            },
            sprites: PokemonSprites(
                frontDefault: "https://example.com/\(id).png",
                other: OtherSprites(officialArtwork: OfficialArtwork(frontDefault: "https://example.com/\(id).png"))
            )
        )
    }
}
