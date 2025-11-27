//
//  PokeListViewController.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/27.
//

import SwiftUI

struct PokeListViewController: View {

    @ObservedObject var viewModel: PokeListViewModel
    @Environment(\.dismiss) var dismiss
    
    init(viewModel: PokeListViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        ZStack(alignment: .top) {
            // 背景顏色
            Color(.systemGray6)
                .edgesIgnoringSafeArea(.all)

            // Pokemon 列表
            ScrollView {
                Spacer().frame(height: 60)
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.pokemons.indices, id: \.self) { index in
                        PokemonListCell(
                            pokemon: viewModel.pokemons[index],
                            onFavoriteTapped: {
                                viewModel.toggleFavorite(at: index)
                            }
                        )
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

                    // Loading 指示器
                    if viewModel.isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle())
                                .padding()
                            Spacer()
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            
            HStack {
                // 返回按鈕
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 40, height: 40)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                }

                Spacer()

                // 標題
                Text("All Pokémon")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)

                Spacer()

                // 佔位符保持平衡
                Color.clear
                    .frame(width: 40, height: 40)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .background(.ultraThinMaterial)
        }
        .navigationBarHidden(true)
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
        ZStack(alignment: .topTrailing) {
            HStack(spacing: 16) {
                // 左側：圖片容器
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
                .frame(width: 100, height: 100)
                .background(Color(.systemGray6))
                .cornerRadius(16)

                // 中間：資訊容器
                VStack(alignment: .leading, spacing: 6) {
                    Text(pokemon.name)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.black)

                    Text("#\(pokemon.id)")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.gray)

                    HStack(spacing: 6) {
                        ForEach(Array(pokemon.types.prefix(2)), id: \.self) { type in
                            Text(type)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                                .background(getTypeColor(for: type))
                                .cornerRadius(16)
                        }
                    }
                }

                Spacer()
            }
            .padding(16)

            // 右上角：Pokeball 收藏按鈕
            Button(action: onFavoriteTapped) {
                PokeballIcon(isFavorite: pokemon.isFavorite)
            }
            .buttonStyle(.plain)
            .padding(16)
        }
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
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

// MARK: - Pokeball Icon Component

struct PokeballIcon: View {
    let isFavorite: Bool

    var body: some View {
        ZStack {
            // Pokeball 外圓
            Circle()
                .stroke(Color.black, lineWidth: 2)
                .frame(width: 40, height: 40)

            // 上半部
            Circle()
                .trim(from: 0, to: 0.5)
                .fill(isFavorite ? Color.red : Color.gray)
                .frame(width: 40, height: 40)
                .rotationEffect(.degrees(180))

            // 中間橫線
            Rectangle()
                .fill(Color.black)
                .frame(width: 40, height: 2)

            // 中間圓圈（外圈）
            Circle()
                .stroke(Color.black, lineWidth: 2)
                .frame(width: 14, height: 14)

            // 中間圓圈（內圈）
            Circle()
                .fill(Color.white)
                .frame(width: 10, height: 10)
        }
    }
}
