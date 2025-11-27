//
//  PokeListViewController.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/27.
//

import SwiftUI

struct PokeListViewController: View {

    @ObservedObject var viewModel: PokeListViewModel

    init(viewModel: PokeListViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        VStack {
            List {
                ForEach(viewModel.pokemons.indices, id: \.self) { index in
                    PokemonListCell(
                        pokemon: viewModel.pokemons[index],
                        onFavoriteTapped: {
                            viewModel.toggleFavorite(at: index)
                        }
                    )
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    .listRowSeparator(.hidden)
                    .onTapGesture {
                        viewModel.didSelectPokemon(at: index)
                    }
                    .onAppear {
                        // 當最後一個項目出現時，載入更多
                        if index == viewModel.pokemons.count - 1 {
                            viewModel.loadMorePokemons()
                        }
                    }
                }
                
            }
            .listStyle(.plain)
            if viewModel.isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .padding()
                    Spacer()
                }
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
            }
        }
        .onAppear {
            viewModel.loadPokemons()
        }
    }
}

// MARK: - Pokemon List Cell

struct PokemonListCell: View {
    let pokemon: PokemonListItemModel
    let onFavoriteTapped: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // 第一欄：圖片容器
            AsyncImage(url: URL(string: pokemon.imageURL ?? "")) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    Image(systemName: "photo")
                        .foregroundColor(.gray)
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 50, height: 50)
            .frame(width: 60, height: 60)
            .background(Color(.systemGray6))
            .cornerRadius(8)

            // 第二欄：資訊容器
            VStack(alignment: .leading, spacing: 2) {
                Text("#\(String(format: "%03d", pokemon.id))")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)

                Text(pokemon.name)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.black)

                HStack(spacing: 4) {
                    ForEach(Array(pokemon.types.prefix(2)), id: \.self) { type in
                        Text(type)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(getTypeColor(for: type))
                            .cornerRadius(6)
                    }
                }
                .frame(height: 18)
            }

            Spacer()

            // 第三欄：收藏按鈕
            Button(action: onFavoriteTapped) {
                Image(systemName: pokemon.isFavorite ? "heart.fill" : "heart")
                    .foregroundColor(.red)
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }

    private func getTypeColor(for type: String) -> Color {
        switch type.lowercased() {
        case "fire": return Color(red: 0.93, green: 0.51, blue: 0.19)
        case "water": return Color(red: 0.39, green: 0.56, blue: 0.93)
        case "grass": return Color(red: 0.48, green: 0.78, blue: 0.30)
        case "electric": return Color(red: 0.98, green: 0.82, blue: 0.25)
        case "psychic": return Color(red: 0.98, green: 0.33, blue: 0.45)
        case "ice": return Color(red: 0.60, green: 0.85, blue: 0.85)
        case "dragon": return Color(red: 0.44, green: 0.21, blue: 0.98)
        case "dark": return Color(red: 0.44, green: 0.35, blue: 0.30)
        case "fairy": return Color(red: 0.85, green: 0.52, blue: 0.73)
        case "normal": return Color(red: 0.66, green: 0.66, blue: 0.47)
        case "fighting": return Color(red: 0.75, green: 0.19, blue: 0.15)
        case "flying": return Color(red: 0.66, green: 0.56, blue: 0.95)
        case "poison": return Color(red: 0.64, green: 0.25, blue: 0.64)
        case "ground": return Color(red: 0.89, green: 0.75, blue: 0.42)
        case "rock": return Color(red: 0.72, green: 0.63, blue: 0.36)
        case "bug": return Color(red: 0.66, green: 0.71, blue: 0.13)
        case "ghost": return Color(red: 0.44, green: 0.35, blue: 0.60)
        case "steel": return Color(red: 0.72, green: 0.72, blue: 0.81)
        default: return Color(.systemGray)
        }
    }
}
