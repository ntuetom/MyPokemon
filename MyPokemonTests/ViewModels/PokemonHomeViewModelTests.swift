//
//  PokemonHomeViewModelTests.swift
//  MyPokemonTests
//
//  Created on 2025-11-28.
//

import XCTest
import Combine
@testable import MyPokemon

@MainActor
final class PokemonHomeViewModelTests: XCTestCase {

    var sut: PokemonHomeViewModel!
    var mockAPIService: MockPokeAPIService!
    var mockFavoritesManager: MockFavoritesManager!
    var mockCoordinator: MockPokemonHomeCoordinator!
    var cancellables: Set<AnyCancellable>!

    override func setUpWithError() throws {
        try super.setUpWithError()

        mockAPIService = MockPokeAPIService()
        mockFavoritesManager = MockFavoritesManager()
        mockCoordinator = MockPokemonHomeCoordinator()
        cancellables = []

        sut = PokemonHomeViewModel(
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

    // MARK: - Load Featured Pokemons Tests

    func testLoadFeaturedPokemons_Success() async throws {
        // Given
        let mockResponse: PaginatedResponse<PokemonListItem> = .init(
            count: 9,
            next: nil,
            previous: nil,
            results: [
                PokemonListItem(name: "bulbasaur", url: "https://pokeapi.co/api/v2/pokemon/1/"),
                PokemonListItem(name: "ivysaur", url: "https://pokeapi.co/api/v2/pokemon/2/")
            ]
        )

        let mockDetail1 = createMockPokemonDetail(id: 1, name: "bulbasaur", types: ["grass", "poison"])
        let mockDetail2 = createMockPokemonDetail(id: 2, name: "ivysaur", types: ["grass", "poison"])

        mockAPIService.mockPokemonList = mockResponse
        // 需要为每个 Pokemon 返回详情
        mockAPIService.mockPokemonDetail = mockDetail1

        let expectation = XCTestExpectation(description: "Featured pokemons loaded")
        var callbackInvoked = false

        sut.onDataUpdated = { index in
            if index == nil && !callbackInvoked {
                callbackInvoked = true
                expectation.fulfill()
            }
        }

        // When
        sut.loadFeaturedPokemons()

        // Then
        await fulfillment(of: [expectation], timeout: 3.0)

        XCTAssertGreaterThan(sut.featuredPokemons.count, 0)
        XCTAssertFalse(sut.featuredPokemons[0].isFavorite)
        XCTAssertEqual(mockAPIService.fetchPokemonListCallCount, 1)
        XCTAssertGreaterThan(mockAPIService.fetchPokemonDetailCallCount, 0)
    }

    func testLoadFeaturedPokemons_Failure() async throws {
        // Given
        mockAPIService.shouldThrowError = true
        mockAPIService.errorToThrow = NSError(
            domain: "TestError",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "Network error"]
        )

        let expectation = XCTestExpectation(description: "Error callback invoked")

        sut.onError = { errorMessage in
            XCTAssertNotNil(errorMessage)
            expectation.fulfill()
        }

        // When
        sut.loadFeaturedPokemons()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)
        XCTAssertTrue(sut.featuredPokemons.isEmpty)
    }

    // MARK: - Load Types Tests

    func testLoadTypes_Success() async throws {
        // Given
        let mockResponse: PaginatedResponse<TypeListItem> = .init(
            count: 6,
            next: nil,
            previous: nil,
            results: [
                TypeListItem(name: "fire", url: ""),
                TypeListItem(name: "water", url: ""),
                TypeListItem(name: "grass", url: "")
            ]
        )

        mockAPIService.mockTypeList = mockResponse

        let expectation = XCTestExpectation(description: "Types loaded")

        sut.onTypesUpdated = {
            expectation.fulfill()
        }

        // When
        sut.loadTypes()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertEqual(sut.types.count, 3)
        XCTAssertEqual(sut.types[0].name, "fire")
        XCTAssertEqual(mockAPIService.fetchTypeListCallCount, 1)
    }

    func testLoadTypes_Failure() async throws {
        // Given
        mockAPIService.shouldThrowError = true

        let expectation = XCTestExpectation(description: "Error callback invoked")

        sut.onError = { errorMessage in
            expectation.fulfill()
        }

        // When
        sut.loadTypes()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)
        XCTAssertTrue(sut.types.isEmpty)
    }

    // MARK: - Load Regions Tests

    func testLoadRegions_Success() async throws {
        // Given
        let mockRegionList: PaginatedResponse<RegionListItem> = .init(
            count: 6,
            next: nil,
            previous: nil,
            results: [
                RegionListItem(name: "kanto", url: ""),
                RegionListItem(name: "johto", url: "")
            ]
        )

        let mockRegionDetail = RegionDetail(
            id: 1,
            name: "kanto",
            locations: [
                NamedAPIResource(name: "location1", url: ""),
                NamedAPIResource(name: "location2", url: "")
            ]
        )

        mockAPIService.mockRegionList = mockRegionList
        mockAPIService.mockRegionDetail = mockRegionDetail

        let expectation = XCTestExpectation(description: "Regions loaded")

        sut.onRegionsUpdated = {
            expectation.fulfill()
        }

        // When
        sut.loadRegions()

        // Then
        await fulfillment(of: [expectation], timeout: 3.0)

        XCTAssertGreaterThan(sut.regions.count, 0)
        XCTAssertEqual(mockAPIService.fetchRegionListCallCount, 1)
        XCTAssertGreaterThan(mockAPIService.fetchRegionDetailCallCount, 0)
    }

    func testLoadRegions_Failure() async throws {
        // Given
        mockAPIService.shouldThrowError = true

        let expectation = XCTestExpectation(description: "Error callback invoked")

        sut.onError = { _ in
            expectation.fulfill()
        }

        // When
        sut.loadRegions()

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)
        XCTAssertTrue(sut.regions.isEmpty)
    }

    // MARK: - Toggle Favorite Tests

    func testToggleFavorite_AddToFavorites() async throws {
        // Given
        await setupFeaturedPokemons()

        let expectation = XCTestExpectation(description: "Favorite toggled")

        sut.onDataUpdated = { index in
            if index == 0 {
                expectation.fulfill()
            }
        }

        // When
        sut.toggleFavorite(at: 0)

        // Then
        await fulfillment(of: [expectation], timeout: 2.0)

        XCTAssertTrue(sut.featuredPokemons[0].isFavorite)
        XCTAssertEqual(mockFavoritesManager.toggleFavoriteCallCount, 1)
    }

    func testToggleFavorite_RemoveFromFavorites() async throws {
        // Given
        await setupFeaturedPokemons()

        // 先添加到收藏
        let addExpectation = XCTestExpectation(description: "Favorite added")
        sut.onDataUpdated = { index in
            if index == 0 {
                addExpectation.fulfill()
            }
        }
        sut.toggleFavorite(at: 0)
        await fulfillment(of: [addExpectation], timeout: 2.0)

        XCTAssertTrue(sut.featuredPokemons[0].isFavorite)

        // When - 从收藏中移除
        let removeExpectation = XCTestExpectation(description: "Favorite removed")
        sut.onDataUpdated = { index in
            if index == 0 {
                removeExpectation.fulfill()
            }
        }
        sut.toggleFavorite(at: 0)

        // Then
        await fulfillment(of: [removeExpectation], timeout: 2.0)
        XCTAssertFalse(sut.featuredPokemons[0].isFavorite)
    }

    // MARK: - Navigation Tests

    func testDidSelectPokemon_CallsCoordinator() async throws {
        // Given
        await setupFeaturedPokemons()

        // When
        sut.didSelectPokemon(at: 0)

        // Then
        XCTAssertEqual(mockCoordinator.showPokemonDetailCallCount, 1)
        XCTAssertEqual(mockCoordinator.lastPokemonDetailId, 1)
    }

    func testDidTapFeaturedSeeMore_CallsCoordinator() {
        // When
        sut.didTapFeaturedSeeMore()

        // Then
        XCTAssertEqual(mockCoordinator.showPokemonListCallCount, 1)
    }

    // MARK: - Notification Tests

    func testHandleFavoritesDidChange_UpdatesPokemon() async throws {
        // Given
        await setupFeaturedPokemons()

        let expectation = XCTestExpectation(description: "Pokemon updated from notification")

        sut.onDataUpdated = { index in
            if index == 0 {
                expectation.fulfill()
            }
        }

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
        XCTAssertTrue(sut.featuredPokemons[0].isFavorite)
    }

    func testHandleFavoritesDidChange_NonExistentPokemon_NoUpdate() async throws {
        // Given
        await setupFeaturedPokemons()

        var callbackInvoked = false
        sut.onDataUpdated = { _ in
            callbackInvoked = true
        }

        // When - 发送不存在的 Pokemon ID 的通知
        let userInfo: [String: Any] = [
            FavoritesNotificationKey.pokemonId: 999,
            FavoritesNotificationKey.isFavorite: true
        ]
        NotificationCenter.default.post(
            name: .favoritesDidChange,
            object: nil,
            userInfo: userInfo
        )

        // Then - 等待一小段时间确保不会被调用
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 秒
        XCTAssertFalse(callbackInvoked)
    }

    // MARK: - Helper Methods

    private func setupFeaturedPokemons() async {
        let mockResponse: PaginatedResponse<PokemonListItem> = .init(
            count: 9,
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

        sut.onDataUpdated = { index in
            if index == nil {
                expectation.fulfill()
            }
        }

        sut.loadFeaturedPokemons()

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
