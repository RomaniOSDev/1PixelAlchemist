//
//  SpecialElements.swift
//  1PixelAlchemist
//
//  Special bonus elements with unique effects
//

import Foundation
import SwiftUI
import Combine

enum SpecialElementType: String, Codable {
    case lightning // Clears entire row/column
    case explosion // Removes 3x3 area
    case freeze // Freezes adjacent cells
    case multiplier // Doubles next merge result
    case stone // Blocks cell (obstacle)
    case poison // Slowly spreads and removes elements
    
    var emoji: String {
        switch self {
        case .lightning: return "⚡"
        case .explosion: return "💥"
        case .freeze: return "🧊"
        case .multiplier: return "⭐"
        case .stone: return "🪨"
        case .poison: return "☠️"
        }
    }
    
    var color: Color {
        switch self {
        case .lightning: return .paIgnis
        case .explosion: return .orange
        case .freeze: return .paAqua
        case .multiplier: return .yellow
        case .stone: return Color(hex: "696969")
        case .poison: return Color(hex: "800080")
        }
    }
}

struct SpecialElement: Identifiable {
    let id = UUID()
    let type: SpecialElementType
    let position: (row: Int, col: Int)?
    var activationCount: Int = 0
    var isActive: Bool = true
    
    static func createRandom(level: Int) -> SpecialElementType? {
        // Higher levels = more special elements
        let chance = min(0.15 + Double(level) * 0.02, 0.3)
        if Double.random(in: 0...1) < chance {
            let types: [SpecialElementType] = [.lightning, .explosion, .freeze, .multiplier]
            return types.randomElement()
        }
        return nil
    }
}

class SpecialElementManager: ObservableObject {
    static let shared = SpecialElementManager()
    
    @Published var activeSpecials: [SpecialElement] = []
    @Published var comboMultiplier: Double = 1.0
    @Published var streakCount: Int = 0
    
    private init() {}
    
    func activateLightning(at position: (row: Int, col: Int), grid: inout [[GridCell]], gridSize: Int) {
        // Clear entire row
        for col in 0..<gridSize {
            if grid[position.row][col].element?.id != "stone" {
                grid[position.row][col].element = nil
            }
        }
        // Clear entire column
        for row in 0..<gridSize {
            if grid[row][position.col].element?.id != "stone" {
                grid[row][position.col].element = nil
            }
        }
    }
    
    func activateExplosion(at position: (row: Int, col: Int), grid: inout [[GridCell]], gridSize: Int) {
        // Clear 3x3 area
        for rowOffset in -1...1 {
            for colOffset in -1...1 {
                let newRow = position.row + rowOffset
                let newCol = position.col + colOffset
                if newRow >= 0 && newRow < gridSize && newCol >= 0 && newCol < gridSize {
                    if grid[newRow][newCol].element?.id != "stone" {
                        grid[newRow][newCol].element = nil
                    }
                }
            }
        }
    }
    
    func activateFreeze(at position: (row: Int, col: Int), grid: inout [[GridCell]], gridSize: Int) {
        // Freeze adjacent cells (mark them, prevent movement for 2 turns)
        let adjacent = [
            (position.row - 1, position.col),
            (position.row + 1, position.col),
            (position.row, position.col - 1),
            (position.row, position.col + 1)
        ]
        
        for (row, col) in adjacent {
            if row >= 0 && row < gridSize && col >= 0 && col < gridSize {
                // Mark as frozen (could use special property)
                // For now, just prevent falling temporarily
            }
        }
    }
    
    func updateCombo(streak: Int) {
        streakCount = streak
        comboMultiplier = 1.0 + (Double(streak) * 0.1) // +10% per streak
        comboMultiplier = min(comboMultiplier, 3.0) // Max 3x
    }
    
    func resetCombo() {
        streakCount = 0
        comboMultiplier = 1.0
    }
}
