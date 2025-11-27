//
//  PokemonHomeCoordinator.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import UIKit
import SwiftUI

protocol PokemonHomeCoordinatorProtocol: AnyObject {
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
        // TODO: 實作詳細頁面跳轉
        // 當需要跳轉到詳細頁面時，在這裡建立 DetailCoordinator 並執行
        print("Navigate to Pokemon Detail: \(id)")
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
