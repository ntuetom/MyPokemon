//
//  PokeDetailCoordinator.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import UIKit
import SwiftUI

protocol PokeDetailCoordinatorProtocol: AnyObject {
    // 可以在這裡添加從詳細頁面導航到其他頁面的方法
}

class PokeDetailCoordinator: BaseCoordinator, PokeDetailCoordinatorProtocol {

    private let pokemonId: Int
    private let apiService: PokeAPIServiceProtocol
    private let favoritesManager: FavoritesManagerProtocol

    init(
        pokemonId: Int,
        navigationController: UINavigationController,
        apiService: PokeAPIServiceProtocol = PokeAPIService.shared,
        favoritesManager: FavoritesManagerProtocol = FavoritesManager.shared
    ) {
        self.pokemonId = pokemonId
        self.apiService = apiService
        self.favoritesManager = favoritesManager
        super.init()
        self.navigationController = navigationController
    }

    override func start() {
        // 創建 ViewModel
        let viewModel = PokeDetailViewModel(
            pokemonId: pokemonId,
            apiService: apiService,
            favoritesManager: favoritesManager,
            coordinator: self
        )

        // 創建 SwiftUI View
        let detailView = PokeDetailViewController(viewModel: viewModel)

        // 使用 UIHostingController 包裝 SwiftUI View
        let hostingController = UIHostingController(rootView: detailView)
        hostingController.title = "Pokemon Detail"

        // 導航到詳細頁面
        navigationController.pushViewController(hostingController, animated: true)
    }
}
