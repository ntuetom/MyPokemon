//
//  PokeDetailView.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/27.
//

import SwiftUI

struct PokeDetailView: View {

    @ObservedObject var viewModel: PokeDetailViewModel
    @Environment(\.dismiss) var dismiss
    @State private var scrollOffset: CGFloat = 0

    init(viewModel: PokeDetailViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        ZStack {
            if viewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            } else if let pokemon = viewModel.pokemon {
                
                ZStack(alignment: .top) {
                    // 漸層背景
                    LinearGradient(
                        gradient: Gradient(colors: [
                            PokemonTypeColor.color(for: pokemon.types.first ?? "Normal"),
                            PokemonTypeColor.color(for: pokemon.types.last ?? "Normal").opacity(0.6)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 300)
                    .cornerRadius(40, corners: [.bottomLeft, .bottomRight])
                    
                    ScrollView {
                        scrollViewContent(pokemon)
                            .background(GeometryReader { contentView in
                                Color.clear.preference(key: ScrollOffsetPreferenceKey.self, value: contentView.frame(in: .global).minY)
                            })
                            .onPreferenceChange(ScrollOffsetPreferenceKey.self) {
                                scrollOffset = $0
                            }
                    }
                    
                    // 頂部按鈕和 ID
                    HStack {
                        // 返回按鈕
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(.black)
                                .frame(width: 50, height: 50)
                                .background(Color.white.opacity(0.3))
                                .clipShape(Circle())
                        }
                        
                        
                        Spacer()
                        
                        // Pokemon ID
                        Text("#\(String(format: "%03d", pokemon.id))")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        // 收藏按鈕
                        Button(action: {
                            viewModel.toggleFavorite()
                        }) {
                            PokeballIcon(isFavorite: pokemon.isFavorite)
                                .frame(width: 50, height: 50)
                                .background(Color.white.opacity(0.3))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 60)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(scrollOffset < -40 ? Color.black.opacity(0.01) : Color.clear)
                    )
                    .scrollShadow(offset: scrollOffset)
                    
                }
                
                
                .edgesIgnoringSafeArea(.top)
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 60))
                        .foregroundColor(.red)
                    Text("Error")
                        .font(.system(size: 24, weight: .bold))
                    Text(error)
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadPokemonDetail()
        }
    }
    
    func scrollViewContent(_ pokemon: PokemonDetailItemModel) -> some View {
        VStack {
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
                        .font(.system(size: 80))
                        .foregroundColor(.white)
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 250, height: 250)
            .padding(.top, 100)
            
            VStack(spacing: 24) {
                // Pokemon 名稱
                Text(pokemon.name)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 24)
                
                // 屬性標籤
                HStack(spacing: 12) {
                    ForEach(pokemon.types, id: \.self) { type in
                        Text(type)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 8)
                            .background(PokemonTypeColor.color(for: type))
                            .cornerRadius(20)
                    }
                }
                
                // Weight 和 Height
                HStack(spacing: 60) {
                    VStack(spacing: 8) {
                        Text("\(String(format: "%.1f", Double(pokemon.weight) / 10.0)) KG")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        Text("Weight")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    
                    VStack(spacing: 8) {
                        Text("\(String(format: "%.1f", Double(pokemon.height) / 10.0)) M")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        Text("Height")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.top, 12)
                
                // Base Stats
                VStack(alignment: .leading, spacing: 16) {
                    Text("Base Stats")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.bottom, 8)
                    
                    ForEach(pokemon.stats, id: \.name) { stat in
                        HStack(spacing: 16) {
                            // Stat 名稱縮寫
                            Text(getStatAbbreviation(for: stat.name))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.gray)
                                .frame(width: 60, alignment: .leading)
                            
                            // 進度條
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    // 背景
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 20)
                                    
                                    // 前景
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(getStatColorByName(for: stat.name))
                                        .frame(width: CGFloat(stat.baseStat) / 255.0 * geometry.size.width, height: 20)
                                }
                            }
                            .frame(height: 20)
                            
                            // 數值
                            Text("\(stat.baseStat)/255")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                                .frame(width: 70, alignment: .trailing)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
        }
    }

    // MARK: - Helper Functions

    private func getStatAbbreviation(for statName: String) -> String {
        switch statName.lowercased() {
        case "hp": return "HP"
        case "attack": return "ATK"
        case "defense": return "DEF"
        case "special-attack": return "SATK"
        case "special-defense": return "SDEF"
        case "speed": return "SPD"
        default: return statName.uppercased()
        }
    }

    private func getStatColorByName(for statName: String) -> Color {
        switch statName.lowercased() {
        case "hp":
            return Color(red: 1.0, green: 0.4, blue: 0.4) // 紅色
        case "attack":
            return Color(red: 1.0, green: 0.6, blue: 0.2) // 橙色
        case "defense":
            return Color(red: 0.3, green: 0.6, blue: 1.0) // 藍色
        case "special-attack":
            return Color(red: 0.5, green: 0.4, blue: 0.9) // 紫色
        case "special-defense":
            return Color(red: 0.4, green: 0.8, blue: 0.4) // 綠色
        case "speed":
            return Color(red: 0.3, green: 0.8, blue: 0.8) // 青色
        default:
            return Color.gray
        }
    }
}

// MARK: - Scroll Offset Preference Key

struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value += nextValue()
    }
}
