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
    func didTapFeaturedSeeMore()
    func didTapTypesSeeMore()
    func didTapRegionsSeeMore()
}

class PokemonHomeView: UIView {

    // MARK: - Properties

    weak var delegate: PokemonHomeViewDelegate?

    private var featuredPokemons: [FeaturedPokemonItem] = []
    private var types: [TypeListItem] = []
    private var regions: [RegionItem] = []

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

    // Featured Pokemon Section Header
    private let featuredSectionHeaderView: UIView = {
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

    private lazy var featuredSeeMoreButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("See more", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitleColor(.systemBlue, for: .normal)
        button.addTarget(self, action: #selector(featuredSeeMoreTapped), for: .touchUpInside)
        return button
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

    // Types Section Header
    private let typesSectionHeaderView: UIView = {
        let view = UIView()
        return view
    }()

    private let typesSectionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Types"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textColor = .black
        return label
    }()

    private lazy var typesSeeMoreButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("See more", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitleColor(.systemBlue, for: .normal)
        button.addTarget(self, action: #selector(typesSeeMoreTapped), for: .touchUpInside)
        return button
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
        collectionView.register(PokeHomeTypeCell.self, forCellWithReuseIdentifier: PokeHomeTypeCell.identifier)
        collectionView.tag = 1 // Types Collection View
        return collectionView
    }()

    // Regions Section Header
    private let regionsSectionHeaderView: UIView = {
        let view = UIView()
        return view
    }()

    private let regionsSectionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Regions"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textColor = .black
        return label
    }()

    private lazy var regionsSeeMoreButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("See more", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitleColor(.systemBlue, for: .normal)
        button.addTarget(self, action: #selector(regionsSeeMoreTapped), for: .touchUpInside)
        return button
    }()

    private lazy var regionsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 16 // 行間距
        layout.minimumInteritemSpacing = 16 // 列間距
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false // 禁用滑動，讓外層 ScrollView 處理
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PokeHomeRegionCell.self, forCellWithReuseIdentifier: PokeHomeRegionCell.identifier)
        collectionView.tag = 2 // Regions Collection View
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

        // Featured Pokemon Section
        contentView.addSubview(featuredSectionHeaderView)
        featuredSectionHeaderView.addSubview(featuredSectionTitleLabel)
        featuredSectionHeaderView.addSubview(featuredSeeMoreButton)
        contentView.addSubview(featuredCollectionView)

        // Types Section
        contentView.addSubview(typesSectionHeaderView)
        typesSectionHeaderView.addSubview(typesSectionTitleLabel)
        typesSectionHeaderView.addSubview(typesSeeMoreButton)
        contentView.addSubview(typesCollectionView)

        // Regions Section
        contentView.addSubview(regionsSectionHeaderView)
        regionsSectionHeaderView.addSubview(regionsSectionTitleLabel)
        regionsSectionHeaderView.addSubview(regionsSeeMoreButton)
        contentView.addSubview(regionsCollectionView)
    }

    private func setupConstraints() {
        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(safeAreaLayoutGuide)
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        // Featured Pokemon Section Header
        featuredSectionHeaderView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(28)
        }

        featuredSectionTitleLabel.snp.makeConstraints { make in
            make.leading.centerY.equalToSuperview()
        }

        featuredSeeMoreButton.snp.makeConstraints { make in
            make.trailing.centerY.equalToSuperview()
        }

        featuredCollectionView.snp.makeConstraints { make in
            make.top.equalTo(featuredSectionHeaderView.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(256) // 3 個 item * 80 + 2 個間距 * 8
        }

        // Types Section Header
        typesSectionHeaderView.snp.makeConstraints { make in
            make.top.equalTo(featuredCollectionView.snp.bottom).offset(24)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(28)
        }

        typesSectionTitleLabel.snp.makeConstraints { make in
            make.leading.centerY.equalToSuperview()
        }

        typesSeeMoreButton.snp.makeConstraints { make in
            make.trailing.centerY.equalToSuperview()
        }

        typesCollectionView.snp.makeConstraints { make in
            make.top.equalTo(typesSectionHeaderView.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(120) // 正方形 Cell 的高度（約螢幕寬度的三分之一）
        }

        // Regions Section Header
        regionsSectionHeaderView.snp.makeConstraints { make in
            make.top.equalTo(typesCollectionView.snp.bottom).offset(24)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(28)
        }

        regionsSectionTitleLabel.snp.makeConstraints { make in
            make.leading.centerY.equalToSuperview()
        }

        regionsSeeMoreButton.snp.makeConstraints { make in
            make.trailing.centerY.equalToSuperview()
        }

        regionsCollectionView.snp.makeConstraints { make in
            make.top.equalTo(regionsSectionHeaderView.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(540) // 三列 Cell 的總高度（每列約 168，加上兩個行間距 16）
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

    func updateRegions(_ regions: [RegionItem]) {
        self.regions = regions
        regionsCollectionView.reloadData()
    }
}

// MARK: - UICollectionViewDataSource

extension PokemonHomeView: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch collectionView.tag {
        case 0: // Featured Pokemon Collection View
            return featuredPokemons.count
        case 1: // Types Collection View
            return types.count
        case 2: // Regions Collection View
            return regions.count
        default:
            return 0
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        switch collectionView.tag {
        case 0: // Featured Pokemon Cell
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

        case 1: // Type Cell
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: PokeHomeTypeCell.identifier,
                for: indexPath
            ) as? PokeHomeTypeCell else {
                return UICollectionViewCell()
            }

            let type = types[indexPath.item]
            cell.configure(with: type)

            return cell

        case 2: // Region Cell
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: PokeHomeRegionCell.identifier,
                for: indexPath
            ) as? PokeHomeRegionCell else {
                return UICollectionViewCell()
            }

            let region = regions[indexPath.item]
            cell.configure(with: region)

            return cell

        default:
            return UICollectionViewCell()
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
        let screenWidth = UIScreen.main.bounds.width

        switch collectionView.tag {
        case 0: // Featured Pokemon Collection View
            // 橫向滾動，每個 Column 有 3 個橫條 item
            // 寬度：螢幕寬度的 85%，讓使用者可以看到下一個 Column
            let width = collectionView.bounds.width * 0.85
            let height: CGFloat = 80
            return CGSize(width: width, height: height)

        case 1: // Types Collection View
            // 正方形 Cell，大小約是螢幕寬度的三分之一
            let size = (screenWidth - 16 * 2 - 20 * 2) / 3 // 減去左右邊距和間距
            return CGSize(width: size, height: size)

        case 2: // Regions Collection View
            // 正方形 Cell，大小約是螢幕寬度的一半
            let size = (screenWidth - 16 * 2 - 16) / 2 // 減去左右邊距和一個間距
            return CGSize(width: size, height: size)

        default:
            return CGSize.zero
        }
    }
}

// MARK: - Actions

extension PokemonHomeView {

    @objc private func featuredSeeMoreTapped() {
        delegate?.didTapFeaturedSeeMore()
    }

    @objc private func typesSeeMoreTapped() {
        delegate?.didTapTypesSeeMore()
    }

    @objc private func regionsSeeMoreTapped() {
        delegate?.didTapRegionsSeeMore()
    }
}
