//
//  PokeListCoordinator.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import UIKit
import SwiftUI

protocol PokeListCoordinatorProtocol: AnyObject {
    func showPokemonDetail(id: Int)
}

class PokeListCoordinator: BaseCoordinator, PokeListCoordinatorProtocol {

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
        // 創建 ViewModel
        let viewModel = PokeListViewModel(
            apiService: apiService,
            favoritesManager: favoritesManager,
            coordinator: self
        )

        // 創建 SwiftUI View
        let pokeListView = PokeListViewController(viewModel: viewModel)

        // 使用 UIHostingController 包裝 SwiftUI View
        let hostingController = UIHostingController(rootView: pokeListView)
        hostingController.title = "Pokemon List"

        // 導航到列表頁面
        navigationController.pushViewController(hostingController, animated: true)
    }

    func showPokemonDetail(id: Int) {
        // TODO: 實作詳細頁面跳轉
        // 當需要跳轉到詳細頁面時，在這裡建立 DetailCoordinator 並執行
        print("Navigate to Pokemon Detail: \(id)")
    }
}
