//
//  MockCoordinators.swift
//  MyPokemonTests
//
//  Created on 2025-11-28.
//

import UIKit
@testable import MyPokemon

// MARK: - MockPokemonHomeCoordinator

class MockPokemonHomeCoordinator: PokemonHomeCoordinatorProtocol {

    var navigationController = UINavigationController()
    var parentCoordinator: Coordinator?

    // 记录调用次数
    var showPokemonDetailCallCount = 0
    var showPokemonListCallCount = 0

    // 记录传入的参数
    var lastPokemonDetailId: Int?

    func start() {
        // Mock implementation
    }

    func start(coordinator: Coordinator) {
        // Mock implementation
    }

    func removeChildCoordinators() {
        // Mock implementation
    }

    func showPokemonDetail(id: Int) {
        showPokemonDetailCallCount += 1
        lastPokemonDetailId = id
    }

    func showPokemonList() {
        showPokemonListCallCount += 1
    }

    // 测试辅助方法
    func reset() {
        showPokemonDetailCallCount = 0
        showPokemonListCallCount = 0
        lastPokemonDetailId = nil
    }
}

// MARK: - MockPokeListCoordinator

class MockPokeListCoordinator: PokeListCoordinatorProtocol {

    var navigationController = UINavigationController()
    var parentCoordinator: Coordinator?

    // 记录调用次数
    var showPokemonDetailCallCount = 0

    // 记录传入的参数
    var lastPokemonDetailId: Int?

    func start() {
        // Mock implementation
    }

    func start(coordinator: Coordinator) {
        // Mock implementation
    }

    func removeChildCoordinators() {
        // Mock implementation
    }

    func showPokemonDetail(id: Int) {
        showPokemonDetailCallCount += 1
        lastPokemonDetailId = id
    }

    // 测试辅助方法
    func reset() {
        showPokemonDetailCallCount = 0
        lastPokemonDetailId = nil
    }
}

// MARK: - MockPokeDetailCoordinator

class MockPokeDetailCoordinator: Coordinator {

    var navigationController = UINavigationController()
    var parentCoordinator: Coordinator?

    func start() {
        // Mock implementation
    }

    func start(coordinator: Coordinator) {
        // Mock implementation
    }

    func removeChildCoordinators() {
        // Mock implementation
    }

    // 测试辅助方法
    func reset() {
        // No specific methods to track yet
    }
}
