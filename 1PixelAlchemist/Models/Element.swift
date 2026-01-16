//
//  Element.swift
//  1PixelAlchemist
//
//  Element model representing alchemical substances
//

import SwiftUI
import Combine

struct Element: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let color: ElementColor
    let level: Int // Hierarchy level for merging
    let emoji: String? // Optional emoji representation
    
    enum ElementColor: String, Codable {
        case aqua
        case ignis
        case glacies
        case flamma
        case vapor
        case tempestas
        case aurum
        case terra
        case aer
        case metallum
        case vita
        case mortem
        case lapis
        
        var uiColor: Color {
            switch self {
            case .aqua:
                return .paAqua
            case .ignis:
                return .paIgnis
            case .glacies:
                return Color(hex: "B8E6FF") // Light blue-white
            case .flamma:
                return Color(hex: "FF8C42") // Orange
            case .vapor:
                return .white
            case .tempestas:
                return Color(hex: "808080") // Gray with sparkles
            case .aurum:
                return Color(hex: "FFD700") // Gold
            case .terra:
                return Color(hex: "8B4513") // Brown
            case .aer:
                return Color(hex: "E0E0E0") // Light gray
            case .metallum:
                return Color(hex: "C0C0C0") // Silver
            case .vita:
                return Color(hex: "90EE90") // Light green
            case .mortem:
                return Color(hex: "2F2F2F") // Dark gray
            case .lapis:
                return Color(hex: "4B0082") // Indigo (Philosopher's Stone)
            }
        }
    }
    
    // Basic elements (level 0)
    static let aqua = Element(id: "aqua", name: "Aqua", color: .aqua, level: 0, emoji: "💧")
    static let ignis = Element(id: "ignis", name: "Ignis", color: .ignis, level: 0, emoji: "🔥")
    
    // First tier combinations (level 1)
    static let glacies = Element(id: "glacies", name: "Glacies", color: .glacies, level: 1, emoji: "❄️")
    static let flamma = Element(id: "flamma", name: "Flamma", color: .flamma, level: 1, emoji: "⚡")
    static let vapor = Element(id: "vapor", name: "Vapor", color: .vapor, level: 1, emoji: "💨")
    static let terra = Element(id: "terra", name: "Terra", color: .terra, level: 1, emoji: "🌍")
    static let aer = Element(id: "aer", name: "Aer", color: .aer, level: 1, emoji: "🌪️")
    
    // Second tier (level 2)
    static let tempestas = Element(id: "tempestas", name: "Tempestas", color: .tempestas, level: 2, emoji: "⛈️")
    static let metallum = Element(id: "metallum", name: "Metallum", color: .metallum, level: 2, emoji: "⚒️")
    
    // Third tier (level 3)
    static let aurum = Element(id: "aurum", name: "Aurum", color: .aurum, level: 3, emoji: "✨")
    static let vita = Element(id: "vita", name: "Vita", color: .vita, level: 3, emoji: "🌿")
    
    // Fourth tier (level 4)
    static let mortem = Element(id: "mortem", name: "Mortem", color: .mortem, level: 4, emoji: "💀")
    
    // Ultimate (level 5)
    static let lapis = Element(id: "lapis", name: "Lapis Philosophorum", color: .lapis, level: 5, emoji: "🔮")
}

// Element description extension
extension Element {
    var description: String {
        switch id {
        case "aqua":
            return "The essence of water. Flowing and life-giving, it represents purity and healing."
        case "ignis":
            return "The essence of fire. Burning and transformative, it represents energy and passion."
        case "glacies":
            return "Frozen water, solid and unyielding. Created when two waters meet in stillness."
        case "flamma":
            return "Raging fire, explosive and powerful. Born from the union of twin flames."
        case "vapor":
            return "Steam rising from the meeting of water and fire. Ephemeral and rising."
        case "terra":
            return "The essence of earth. Stable and grounding, foundation of all matter."
        case "aer":
            return "The essence of air. Light and free, carrier of winds and storms."
        case "tempestas":
            return "A great storm, born from ice and flame. Chaos and power combined."
        case "metallum":
            return "Refined metal, strong and enduring. Crafted from earth and fire."
        case "aurum":
            return "Pure gold, the metal of kings. Created when storm meets water."
        case "vita":
            return "The essence of life itself. Green and growing, eternal renewal."
        case "mortem":
            return "The end of all things. Dark and final, yet part of the great cycle."
        case "lapis":
            return "The Philosopher's Stone. The ultimate goal of alchemy, capable of transmutation."
        default:
            return "An alchemical element with mysterious properties."
        }
    }
}

// Recipe for element combination
struct Recipe: Identifiable, Codable {
    let id: String
    let element1: String
    let element2: String
    let result: String
    let discovered: Bool
    
    var element1Ref: Element? {
        ElementDatabase.shared.element(id: element1)
    }
    
    var element2Ref: Element? {
        ElementDatabase.shared.element(id: element2)
    }
    
    var resultRef: Element? {
        ElementDatabase.shared.element(id: result)
    }
}

// Element database and recipe manager
class ElementDatabase: ObservableObject {
    static let shared = ElementDatabase()
    
    let allElements: [Element] = [
        .aqua, .ignis, .glacies, .flamma, .vapor, .terra, .aer,
        .tempestas, .metallum, .aurum, .vita, .mortem, .lapis
    ]
    
    @Published var discoveredRecipes: Set<String> = []
    
    private init() {
        // Start with basic elements discovered
        discoverBasicElements()
    }
    
    func element(id: String) -> Element? {
        allElements.first { $0.id == id }
    }
    
    func combine(_ element1: Element, _ element2: Element) -> Element? {
        let sortedIds = [element1.id, element2.id].sorted()
        let recipeId = "\(sortedIds[0])_\(sortedIds[1])"
        
        // Try to find recipe
        if let recipe = allRecipes.first(where: { recipeId == "\($0.element1)_\($0.element2)" || recipeId == "\($0.element2)_\($0.element1)" }) {
            if recipe.element1 == sortedIds[0] && recipe.element2 == sortedIds[1] ||
               recipe.element2 == sortedIds[0] && recipe.element1 == sortedIds[1] {
                discoveredRecipes.insert(recipe.id)
                return element(id: recipe.result)
            }
        }
        
        return nil
    }
    
    private func discoverBasicElements() {
        // Auto-discover basic recipes when app starts
        discoveredRecipes.insert("aqua_aqua")
        discoveredRecipes.insert("ignis_ignis")
        discoveredRecipes.insert("aqua_ignis")
    }
    
    var allRecipes: [Recipe] {
        [
            // Basic recipes (always discovered)
            Recipe(id: "aqua_aqua", element1: "aqua", element2: "aqua", result: "glacies", discovered: true),
            Recipe(id: "ignis_ignis", element1: "ignis", element2: "ignis", result: "flamma", discovered: true),
            Recipe(id: "aqua_ignis", element1: "aqua", element2: "ignis", result: "vapor", discovered: true),
            
            // Terra and Aer variations
            Recipe(id: "terra_terra", element1: "terra", element2: "terra", result: "terra", discovered: discoveredRecipes.contains("terra_terra") || false),
            Recipe(id: "glacies_terra", element1: "glacies", element2: "terra", result: "aer", discovered: discoveredRecipes.contains("glacies_terra")),
            Recipe(id: "flamma_terra", element1: "flamma", element2: "terra", result: "metallum", discovered: discoveredRecipes.contains("flamma_terra")),
            
            // Advanced combinations
            Recipe(id: "glacies_flamma", element1: "glacies", element2: "flamma", result: "tempestas", discovered: discoveredRecipes.contains("glacies_flamma")),
            Recipe(id: "tempestas_aqua", element1: "tempestas", element2: "aqua", result: "aurum", discovered: discoveredRecipes.contains("tempestas_aqua")),
            Recipe(id: "metallum_aqua", element1: "metallum", element2: "aqua", result: "vita", discovered: discoveredRecipes.contains("metallum_aqua")),
            Recipe(id: "vita_mortem", element1: "vita", element2: "mortem", result: "mortem", discovered: discoveredRecipes.contains("vita_mortem") || false),
            Recipe(id: "aurum_mortem", element1: "aurum", element2: "mortem", result: "lapis", discovered: discoveredRecipes.contains("aurum_mortem")),
        ]
    }
}
