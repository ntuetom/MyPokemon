//
//  PokemonHomeCoordinator.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import UIKit

protocol PokemonHomeCoordinatorProtocol: AnyObject {
    func start() -> UIViewController
    func showPokemonDetail(id: Int)
}

class PokemonHomeCoordinator: PokemonHomeCoordinatorProtocol {

    private weak var navigationController: UINavigationController?
    private let apiService: PokeAPIServiceProtocol
    private let favoritesManager: FavoritesManagerProtocol

    init(
        navigationController: UINavigationController?,
        apiService: PokeAPIServiceProtocol = PokeAPIService.shared,
        favoritesManager: FavoritesManagerProtocol = FavoritesManager.shared
    ) {
        self.navigationController = navigationController
        self.apiService = apiService
        self.favoritesManager = favoritesManager
    }

    func start() -> UIViewController {
        let viewModel = PokemonHomeViewModel(
            apiService: apiService,
            favoritesManager: favoritesManager,
            coordinator: self
        )
        let viewController = PokemonHomeViewController(viewModel: viewModel)
        return viewController
    }

    func showPokemonDetail(id: Int) {
        // TODO: 實作詳細頁面跳轉
        // 當需要跳轉到詳細頁面時，在這裡建立 DetailCoordinator 並執行
        print("Navigate to Pokemon Detail: \(id)")
    }
}
