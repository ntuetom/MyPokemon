//
//  PokemonHomeCoordinator.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import UIKit
import SwiftUI

protocol PokemonHomeCoordinatorProtocol: Coordinator {
    func showPokemonDetail(id: Int)
    func showPokemonList()
}

class PokemonHomeCoordinator: BaseCoordinator, PokemonHomeCoordinatorProtocol {

    private let apiService: PokeAPIServiceProtocol
    private let favoritesManager: FavoritesManagerProtocol

    init(
        navigationController: UINavigationController,
        apiService: PokeAPIServiceProtocol = PokeAPIService.shared,
        favoritesManager: FavoritesManagerProtocol = FavoritesManager.shared
    ) {
        self.apiService = apiService
        self.favoritesManager = favoritesManager
        super.init()
        self.navigationController = navigationController
    }

    override func start() {
        let viewModel = PokemonHomeViewModel(
            apiService: apiService,
            favoritesManager: favoritesManager,
            coordinator: self
        )
        let viewController = PokemonHomeViewController(viewModel: viewModel)
        navigationController.setViewControllers([viewController], animated: false)
    }

    func showPokemonDetail(id: Int) {
        let detailCoordinator = PokeDetailCoordinator(
            pokemonId: id,
            navigationController: navigationController,
            apiService: apiService,
            favoritesManager: favoritesManager
        )
        start(coordinator: detailCoordinator)
    }

    func showPokemonList() {
        // 創建並啟動 PokeListCoordinator
        let listCoordinator = PokeListCoordinator(
            navigationController: navigationController,
            apiService: apiService,
            favoritesManager: favoritesManager
        )
        start(coordinator: listCoordinator)
    }
}
