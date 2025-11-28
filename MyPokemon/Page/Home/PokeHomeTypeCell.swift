//
//  TypeCell.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import UIKit
import SnapKit

class PokeHomeTypeCell: UICollectionViewCell {

    // MARK: - Properties

    static let identifier = "PokeHomeTypeCell"

    // MARK: - UI Components

    private let containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 8
        view.clipsToBounds = true
        return view
    }()

    private let typeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        return label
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
        contentView.addSubview(containerView)
        containerView.addSubview(typeLabel)
    }

    private func setupConstraints() {
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        typeLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(8)
        }
    }

    // MARK: - Configuration

    func configure(with type: TypeListItem) {
        typeLabel.text = type.name.capitalized
        containerView.backgroundColor = PokemonTypeColor.uiColor(for: type.name)
    }

    // MARK: - Reuse

    override func prepareForReuse() {
        super.prepareForReuse()
        typeLabel.text = nil
        containerView.backgroundColor = nil
    }
}
