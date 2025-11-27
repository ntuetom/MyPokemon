//
//  PokemonHomeView.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import UIKit
import SnapKit

protocol PokemonHomeViewDelegate: AnyObject {
    func didSelectPokemon(at index: Int)
    func didTapFavoriteButton(at index: Int)
}

class PokemonHomeView: UIView {

    // MARK: - Properties

    weak var delegate: PokemonHomeViewDelegate?

    private var featuredPokemons: [FeaturedPokemonItem] = []

    // MARK: - UI Components

    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = true
        return scrollView
    }()

    private let contentView: UIView = {
        let view = UIView()
        return view
    }()

    private let featuredSectionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Featured Pokemon"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textColor = .black
        return label
    }()

    private lazy var featuredCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 12 // Column 之間的間距
        layout.minimumInteritemSpacing = 8 // Item 之間的間距
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(FeaturedPokemonCell.self, forCellWithReuseIdentifier: FeaturedPokemonCell.identifier)
        return collectionView
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupUI() {
        backgroundColor = .systemBackground

        addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(featuredSectionTitleLabel)
        contentView.addSubview(featuredCollectionView)
    }

    private func setupConstraints() {
        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(safeAreaLayoutGuide)
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        featuredSectionTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
        }

        featuredCollectionView.snp.makeConstraints { make in
            make.top.equalTo(featuredSectionTitleLabel.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(256) // 3 個 item * 80 + 2 個間距 * 8
            make.bottom.equalToSuperview().offset(-16)
        }
    }

    // MARK: - Public Methods

    func updateFeaturedPokemons(_ pokemons: [FeaturedPokemonItem], reloadIndex: Int? = nil) {
        self.featuredPokemons = pokemons

        if let index = reloadIndex {
            // 只重新載入特定的 cell
            let indexPath = IndexPath(item: index, section: 0)
            featuredCollectionView.reloadItems(at: [indexPath])
        } else {
            // 重新載入全部
            featuredCollectionView.reloadData()
        }
    }
}

// MARK: - UICollectionViewDataSource

extension PokemonHomeView: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return featuredPokemons.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: FeaturedPokemonCell.identifier,
            for: indexPath
        ) as? FeaturedPokemonCell else {
            return UICollectionViewCell()
        }

        let pokemon = featuredPokemons[indexPath.item]
        cell.configure(with: pokemon)

        cell.onFavoriteButtonTapped = { [weak self] in
            self?.delegate?.didTapFavoriteButton(at: indexPath.item)
        }

        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension PokemonHomeView: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        delegate?.didSelectPokemon(at: indexPath.item)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension PokemonHomeView: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        // 橫向滾動，每個 Column 有 3 個橫條 item
        // 寬度：螢幕寬度的 85%，讓使用者可以看到下一個 Column
        let width = collectionView.bounds.width * 0.85
        let height: CGFloat = 80

        return CGSize(width: width, height: height)
    }
}
