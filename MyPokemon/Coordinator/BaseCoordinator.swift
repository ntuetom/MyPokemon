//
//  BaseCoordinator.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation
import UIKit

protocol Coordinator: AnyObject {
    var navigationController: UINavigationController { get set }
    var parentCoordinator: Coordinator? { get set }
    func start()
    func start(coordinator: Coordinator)
    func removeChildCoordinators()
}

class BaseCoordinator: NSObject, Coordinator {
    var navigationController: UINavigationController = UINavigationController()
    var childCoordinators = [Coordinator]()
    var parentCoordinator: Coordinator?

    deinit {
        print(self, "deinit")
    }
    
    func start() {
        fatalError("Start method should be implemented.")
    }

    func start(coordinator: Coordinator) {
        childCoordinators += [coordinator]
        coordinator.parentCoordinator = self
        coordinator.start()
    }

    func removeChildCoordinators() {
        childCoordinators.forEach { $0.removeChildCoordinators() }
        childCoordinators.removeAll()
    }
}
