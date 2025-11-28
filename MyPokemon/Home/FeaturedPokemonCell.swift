//
//  FeaturedPokemonCell.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import UIKit
import SnapKit

class FeaturedPokemonCell: UICollectionViewCell {

    // MARK: - Properties

    static let identifier = "FeaturedPokemonCell"

    var onFavoriteButtonTapped: (() -> Void)?

    // MARK: - UI Components

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        return view
    }()

    // 第一欄：圖片容器（灰色背景）
    private let imageContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        return view
    }()

    private let pokemonImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        return imageView
    }()

    // 第二欄：資訊容器
    private let infoContainerView: UIView = {
        let view = UIView()
        return view
    }()

    private let idLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .regular)
        label.textColor = .black
        return label
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .black
        label.numberOfLines = 1
        return label
    }()

    private let nameStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.distribution = .fillProportionally
        return stackView
    }()

    private let typeStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 4
        stackView.distribution = .fillProportionally
        return stackView
    }()

    // 第三欄：收藏按鈕 (Pokeball)
    private let favoriteButton: PokeballView = {
        let view = PokeballView()
        view.isUserInteractionEnabled = true
        return view
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupConstraints()
        setupActions()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupUI() {
        contentView.addSubview(containerView)

        // 第一欄：圖片
        containerView.addSubview(imageContainerView)
        imageContainerView.addSubview(pokemonImageView)

        // 第二欄：資訊
        containerView.addSubview(infoContainerView)
        nameStackView.addArrangedSubview(idLabel)
        nameStackView.addArrangedSubview(nameLabel)
        infoContainerView.addSubview(nameStackView)
        infoContainerView.addSubview(typeStackView)

        // 第三欄：收藏按鈕
        containerView.addSubview(favoriteButton)
    }

    private func setupConstraints() {
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(4)
        }

        // 第一欄：圖片容器（灰色正方形）
        imageContainerView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(80)
        }

        pokemonImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(70)
        }

        // 第二欄：資訊容器
        infoContainerView.snp.makeConstraints { make in
            make.leading.equalTo(imageContainerView.snp.trailing).offset(12)
            make.centerY.equalToSuperview()
            make.trailing.equalTo(favoriteButton.snp.leading).offset(-8)
        }

        // ID 和名稱 StackView
        nameStackView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }

        // 屬性在下方
        typeStackView.snp.makeConstraints { make in
            make.top.equalTo(nameStackView.snp.bottom).offset(8)
            make.leading.equalToSuperview()
            make.trailing.lessThanOrEqualToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(20)
        }

        // 第三欄：收藏按鈕置中
        favoriteButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-12)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(40)
        }
    }

    private func setupActions() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(favoriteButtonTapped))
        favoriteButton.addGestureRecognizer(tapGesture)
    }

    // MARK: - Configuration

    func configure(with item: FeaturedPokemonItem) {
        idLabel.text = "#\(item.id)"
        nameLabel.text = item.name.uppercased()
        favoriteButton.isFavorite = item.isFavorite

        // 載入圖片
        if let imageURLString = item.imageURL, let imageURL = URL(string: imageURLString) {
            loadImage(from: imageURL)
        } else {
            pokemonImageView.image = UIImage(systemName: "photo")
        }

        // 設定屬性標籤
        setupTypeLabels(types: item.types)
    }

    private func setupTypeLabels(types: [String]) {
        // 清除舊的標籤
        typeStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        // 最多顯示 2 個屬性
        let displayTypes = Array(types.prefix(2))

        for type in displayTypes {
            // 創建容器來添加 padding
            let containerView = UIView()
            containerView.backgroundColor = getTypeColor(for: type)
            containerView.layer.cornerRadius = 6
            containerView.clipsToBounds = true

            let typeLabel = UILabel()
            typeLabel.text = type
            typeLabel.font = .systemFont(ofSize: 12, weight: .semibold)
            typeLabel.textColor = .white
            typeLabel.textAlignment = .center

            containerView.addSubview(typeLabel)
            typeLabel.snp.makeConstraints { make in
                make.top.bottom.equalToSuperview().inset(4)
                make.leading.trailing.equalToSuperview().inset(12)
            }

            typeStackView.addArrangedSubview(containerView)
        }
    }

    private func getTypeColor(for type: String) -> UIColor {
        switch type.lowercased() {
        case "fire": return UIColor(red: 0.93, green: 0.51, blue: 0.19, alpha: 1.0)
        case "water": return UIColor(red: 0.39, green: 0.56, blue: 0.93, alpha: 1.0)
        case "grass": return UIColor(red: 0.48, green: 0.78, blue: 0.30, alpha: 1.0)
        case "electric": return UIColor(red: 0.98, green: 0.82, blue: 0.25, alpha: 1.0)
        case "psychic": return UIColor(red: 0.98, green: 0.33, blue: 0.45, alpha: 1.0)
        case "ice": return UIColor(red: 0.60, green: 0.85, blue: 0.85, alpha: 1.0)
        case "dragon": return UIColor(red: 0.44, green: 0.21, blue: 0.98, alpha: 1.0)
        case "dark": return UIColor(red: 0.44, green: 0.35, blue: 0.30, alpha: 1.0)
        case "fairy": return UIColor(red: 0.85, green: 0.52, blue: 0.73, alpha: 1.0)
        case "normal": return UIColor(red: 0.66, green: 0.66, blue: 0.47, alpha: 1.0)
        case "fighting": return UIColor(red: 0.75, green: 0.19, blue: 0.15, alpha: 1.0)
        case "flying": return UIColor(red: 0.66, green: 0.56, blue: 0.95, alpha: 1.0)
        case "poison": return UIColor(red: 0.64, green: 0.25, blue: 0.64, alpha: 1.0)
        case "ground": return UIColor(red: 0.89, green: 0.75, blue: 0.42, alpha: 1.0)
        case "rock": return UIColor(red: 0.72, green: 0.63, blue: 0.36, alpha: 1.0)
        case "bug": return UIColor(red: 0.66, green: 0.71, blue: 0.13, alpha: 1.0)
        case "ghost": return UIColor(red: 0.44, green: 0.35, blue: 0.60, alpha: 1.0)
        case "steel": return UIColor(red: 0.72, green: 0.72, blue: 0.81, alpha: 1.0)
        default: return .systemGray
        }
    }

    private func loadImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let data = data, error == nil, let image = UIImage(data: data) else {
                return
            }
            DispatchQueue.main.async {
                self?.pokemonImageView.image = image
            }
        }.resume()
    }

    // MARK: - Actions

    @objc private func favoriteButtonTapped() {
        onFavoriteButtonTapped?()
    }

    // MARK: - Reuse

    override func prepareForReuse() {
        super.prepareForReuse()
        pokemonImageView.image = nil
        idLabel.text = nil
        nameLabel.text = nil
        favoriteButton.isFavorite = false
        typeStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
    }
}

// MARK: - PokeballView (UIKit)

class PokeballView: UIView {

    var isFavorite: Bool = false {
        didSet {
            setNeedsDisplay()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        let size = min(rect.width, rect.height)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let inset: CGFloat = 3 // 內縮避免被切到
        let radius = (size / 2) - inset

        // 外圓框
        context.setStrokeColor(UIColor.black.cgColor)
        context.setLineWidth(2)
        context.addArc(center: center, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: true)
        context.strokePath()

        // 上半部填充
        let topColor = isFavorite ? UIColor.red : UIColor.gray
        context.setFillColor(topColor.cgColor)
        context.addArc(center: center, radius: radius, startAngle: .pi, endAngle: 0, clockwise: false)
        context.fillPath()

        // 中間橫線
        context.setFillColor(UIColor.black.cgColor)
        context.fill(CGRect(x: center.x - radius, y: center.y - 1, width: radius * 2, height: 2))

        // 中間圓圈（外圈）
        let innerRadius: CGFloat = 5
        context.setStrokeColor(UIColor.black.cgColor)
        context.setLineWidth(2)
        context.addArc(center: center, radius: innerRadius, startAngle: 0, endAngle: .pi * 2, clockwise: true)
        context.strokePath()

        // 中間圓圈（內圈白色填充）
        context.setFillColor(UIColor.white.cgColor)
        context.addArc(center: center, radius: innerRadius - 1.5, startAngle: 0, endAngle: .pi * 2, clockwise: true)
        context.fillPath()
    }
}
