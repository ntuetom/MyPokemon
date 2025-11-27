//
//  PokeDetailViewController.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/27.
//

import SwiftUI

struct PokeDetailViewController: View {

    @ObservedObject var viewModel: PokeDetailViewModel
    @Environment(\.dismiss) var dismiss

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
                            getTypeColor(for: pokemon.types.first ?? "Normal"),
                            getTypeColor(for: pokemon.types.last ?? "Normal").opacity(0.6)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 300)
                    .cornerRadius(40, corners: [.bottomLeft, .bottomRight])

                    ScrollView {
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
                        .padding(.top, 60)
                        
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
                                        .background(getTypeColor(for: type))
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
                            Image(systemName: pokemon.isFavorite ? "heart.fill" : "heart")
                                .font(.system(size: 24))
                                .foregroundColor(pokemon.isFavorite ? .red : .white)
                                .frame(width: 50, height: 50)
                                .background(Color.white.opacity(0.3))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 60)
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

    // MARK: - Helper Functions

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

// MARK: - Custom Corner Radius Extension

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
