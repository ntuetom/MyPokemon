//
//  PokemonTypeColor.swift
//  MyPokemon
//
//  Created on 2025-11-28.
//

import SwiftUI
import UIKit

// MARK: - Pokemon Type Color Utility

struct PokemonTypeColor {

    static func color(for type: String) -> Color {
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

    static func uiColor(for type: String) -> UIColor {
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
}
