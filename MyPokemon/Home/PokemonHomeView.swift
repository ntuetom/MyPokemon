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
    private var types: [TypeListItem] = []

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
        collectionView.tag = 0 // Featured Pokemon Collection View
        return collectionView
    }()

    private let typesSectionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Types"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textColor = .black
        return label
    }()

    private lazy var typesCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 20 // Cell 之間的間距
        layout.minimumInteritemSpacing = 20
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(TypeCell.self, forCellWithReuseIdentifier: TypeCell.identifier)
        collectionView.tag = 1 // Types Collection View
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
        contentView.addSubview(typesSectionTitleLabel)
        contentView.addSubview(typesCollectionView)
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
        }

        typesSectionTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(featuredCollectionView.snp.bottom).offset(24)
            make.leading.trailing.equalToSuperview().inset(16)
        }

        typesCollectionView.snp.makeConstraints { make in
            make.top.equalTo(typesSectionTitleLabel.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(120) // 正方形 Cell 的高度（約螢幕寬度的三分之一）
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

    func updateTypes(_ types: [TypeListItem]) {
        self.types = types
        typesCollectionView.reloadData()
    }
}

// MARK: - UICollectionViewDataSource

extension PokemonHomeView: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView.tag == 0 {
            // Featured Pokemon Collection View
            return featuredPokemons.count
        } else {
            // Types Collection View
            return types.count
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView.tag == 0 {
            // Featured Pokemon Cell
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
        } else {
            // Type Cell
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: TypeCell.identifier,
                for: indexPath
            ) as? TypeCell else {
                return UICollectionViewCell()
            }

            let type = types[indexPath.item]
            cell.configure(with: type)

            return cell
        }
    }
}

// MARK: - UICollectionViewDelegate

extension PokemonHomeView: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView.tag == 0 {
            // Featured Pokemon Collection View
            delegate?.didSelectPokemon(at: indexPath.item)
        }
        // Types Collection View - 不需要點擊事件
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension PokemonHomeView: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        if collectionView.tag == 0 {
            // Featured Pokemon Collection View
            // 橫向滾動，每個 Column 有 3 個橫條 item
            // 寬度：螢幕寬度的 85%，讓使用者可以看到下一個 Column
            let width = collectionView.bounds.width * 0.85
            let height: CGFloat = 80
            return CGSize(width: width, height: height)
        } else {
            // Types Collection View
            // 正方形 Cell，大小約是螢幕寬度的三分之一
            let screenWidth = UIScreen.main.bounds.width
            let size = (screenWidth - 16 * 2 - 20 * 2) / 3 // 減去左右邊距和間距
            return CGSize(width: size, height: size)
        }
    }
}
