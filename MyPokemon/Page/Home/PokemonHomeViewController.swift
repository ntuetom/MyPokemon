//
//  PokemonHomeViewController.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/26.
//

import UIKit
import SnapKit

class PokemonHomeViewController: UIViewController {

    // MARK: - Properties

    private let viewModel: PokemonHomeViewModelProtocol
    private let homeView = PokemonHomeView()

    // MARK: - Initialization

    init(viewModel: PokemonHomeViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func loadView() {
        view = homeView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupBindings()
        homeView.delegate = self

        // 載入資料
        viewModel.loadFeaturedPokemons()
        viewModel.loadTypes()
        viewModel.loadRegions()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.isNavigationBarHidden = false
    }

    // MARK: - Setup

    private func setupNavigationBar() {
        title = "Pokédex"
    }

    private func setupBindings() {
        // ViewModel 資料更新時，更新 View
        viewModel.onDataUpdated = { [weak self] index in
            guard let self = self else { return }
            self.homeView.updateFeaturedPokemons(self.viewModel.featuredPokemons, reloadIndex: index)
        }

        // ViewModel Types 更新時，更新 View
        viewModel.onTypesUpdated = { [weak self] in
            guard let self = self else { return }
            self.homeView.updateTypes(self.viewModel.types)
        }

        // ViewModel Regions 更新時，更新 View
        viewModel.onRegionsUpdated = { [weak self] in
            guard let self = self else { return }
            self.homeView.updateRegions(self.viewModel.regions)
        }

        // ViewModel 錯誤處理
        viewModel.onError = { [weak self] errorMessage in
            self?.showErrorAlert(message: errorMessage)
        }
    }

    // MARK: - Private Methods

    private func showErrorAlert(message: String) {
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - PokemonHomeViewDelegate

extension PokemonHomeViewController: PokemonHomeViewDelegate {

    func didSelectPokemon(at index: Int) {
        viewModel.didSelectPokemon(at: index)
    }

    func didTapFavoriteButton(at index: Int) {
        viewModel.toggleFavorite(at: index)
    }

    func didTapFeaturedSeeMore() {
        viewModel.didTapFeaturedSeeMore()
    }

    func didTapTypesSeeMore() {
        // TODO: Navigate to Types List
        print("Types See More tapped")
    }

    func didTapRegionsSeeMore() {
        // TODO: Navigate to Regions List
        print("Regions See More tapped")
    }
}

