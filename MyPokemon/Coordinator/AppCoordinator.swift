//
//  AppCoordinator.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import UIKit

class AppCoordinator: BaseCoordinator {

    var window: UIWindow?

    init(window: UIWindow?) {
        self.window = window
        super.init()
    }

    override func start() {
        // 初始化並啟動 PokemonHomeCoordinator
        let homeCoordinator = PokemonHomeCoordinator(
            navigationController: navigationController,
            apiService: PokeAPIService.shared,
            favoritesManager: FavoritesManager.shared
        )

        // 啟動 HomeCoordinator 作為子 Coordinator
        start(coordinator: homeCoordinator)
        
        // 設定 window 的 rootViewController
        window?.overrideUserInterfaceStyle = .light
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }
}
