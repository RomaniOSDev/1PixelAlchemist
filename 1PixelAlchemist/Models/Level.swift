//
//  Level.swift
//  1PixelAlchemist
//
//  Level model for game progression
//

import Foundation
import Combine

struct Level: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let targetElement: String // Element ID to create
    let maxMoves: Int
    let gridSize: Int // e.g., 6 for 6x6 grid
    let unlocked: Bool
    let completed: Bool
    let stars: Int // 0-3 stars rating
    
    var targetElementRef: Element? {
        ElementDatabase.shared.element(id: targetElement)
    }
}

class LevelManager: ObservableObject {
    static let shared = LevelManager()
    
    @Published var levels: [Level] = []
    
    private init() {
        loadLevels()
    }
    
    func loadLevels() {
        // Create comprehensive level collection
        levels = [
            // Chapter 1: Basic Elements (Levels 1-10)
            Level(id: 1, name: "First Steps", targetElement: "glacies", maxMoves: 10, gridSize: 4, unlocked: true, completed: false, stars: 0),
            Level(id: 2, name: "Fire and Ice", targetElement: "flamma", maxMoves: 12, gridSize: 4, unlocked: false, completed: false, stars: 0),
            Level(id: 3, name: "Steam", targetElement: "vapor", maxMoves: 15, gridSize: 4, unlocked: false, completed: false, stars: 0),
            Level(id: 4, name: "Dual Mastery", targetElement: "glacies", maxMoves: 12, gridSize: 4, unlocked: false, completed: false, stars: 0),
            Level(id: 5, name: "Triple Flame", targetElement: "flamma", maxMoves: 14, gridSize: 4, unlocked: false, completed: false, stars: 0),
            Level(id: 6, name: "Cloud Formation", targetElement: "vapor", maxMoves: 16, gridSize: 4, unlocked: false, completed: false, stars: 0),
            Level(id: 7, name: "Ice Age", targetElement: "glacies", maxMoves: 18, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 8, name: "Inferno", targetElement: "flamma", maxMoves: 18, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 9, name: "Misty Path", targetElement: "vapor", maxMoves: 20, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 10, name: "Elemental Balance", targetElement: "vapor", maxMoves: 22, gridSize: 5, unlocked: false, completed: false, stars: 0),
            
            // Chapter 2: Advanced Combinations (Levels 11-25)
            Level(id: 11, name: "Storm", targetElement: "tempestas", maxMoves: 25, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 12, name: "Terra Formation", targetElement: "terra", maxMoves: 20, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 13, name: "Air Currents", targetElement: "aer", maxMoves: 20, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 14, name: "Perfect Storm", targetElement: "tempestas", maxMoves: 28, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 15, name: "Metal Forging", targetElement: "metallum", maxMoves: 25, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 16, name: "Ground Work", targetElement: "terra", maxMoves: 22, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 17, name: "Wind Mastery", targetElement: "aer", maxMoves: 24, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 18, name: "Tempest Challenge", targetElement: "tempestas", maxMoves: 30, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 19, name: "Steel Creation", targetElement: "metallum", maxMoves: 28, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 20, name: "Elemental Harmony", targetElement: "tempestas", maxMoves: 32, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 21, name: "Mountain Rise", targetElement: "terra", maxMoves: 25, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 22, name: "Hurricane Force", targetElement: "aer", maxMoves: 26, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 23, name: "Thunderstorm", targetElement: "tempestas", maxMoves: 35, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 24, name: "Metal Alloy", targetElement: "metallum", maxMoves: 30, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 25, name: "Master Storm", targetElement: "tempestas", maxMoves: 38, gridSize: 6, unlocked: false, completed: false, stars: 0),
            
            // Chapter 3: Precious Metals (Levels 26-40)
            Level(id: 26, name: "Golden Path", targetElement: "aurum", maxMoves: 35, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 27, name: "First Gold", targetElement: "aurum", maxMoves: 30, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 28, name: "Life Essence", targetElement: "vita", maxMoves: 28, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 29, name: "Precious Metal", targetElement: "aurum", maxMoves: 38, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 30, name: "Green Power", targetElement: "vita", maxMoves: 32, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 31, name: "Royal Gold", targetElement: "aurum", maxMoves: 40, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 32, name: "Nature's Gift", targetElement: "vita", maxMoves: 35, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 33, name: "Golden Treasure", targetElement: "aurum", maxMoves: 42, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 34, name: "Living Force", targetElement: "vita", maxMoves: 38, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 35, name: "Golden Crown", targetElement: "aurum", maxMoves: 45, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 36, name: "Eternal Life", targetElement: "vita", maxMoves: 40, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 37, name: "King's Ransom", targetElement: "aurum", maxMoves: 48, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 38, name: "Vitality Core", targetElement: "vita", maxMoves: 42, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 39, name: "Pure Gold", targetElement: "aurum", maxMoves: 50, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 40, name: "Life Mastery", targetElement: "vita", maxMoves: 45, gridSize: 6, unlocked: false, completed: false, stars: 0),
            
            // Chapter 4: Ultimate Elements (Levels 41-55)
            Level(id: 41, name: "Dark Shadow", targetElement: "mortem", maxMoves: 40, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 42, name: "The End", targetElement: "mortem", maxMoves: 45, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 43, name: "Final Passage", targetElement: "mortem", maxMoves: 48, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 44, name: "Eternal Rest", targetElement: "mortem", maxMoves: 50, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 45, name: "Death's Embrace", targetElement: "mortem", maxMoves: 52, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 46, name: "Ultimate Challenge", targetElement: "mortem", maxMoves: 55, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 47, name: "The Void", targetElement: "mortem", maxMoves: 58, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 48, name: "Beyond Life", targetElement: "mortem", maxMoves: 60, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 49, name: "Transcendence", targetElement: "mortem", maxMoves: 62, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 50, name: "Master of Death", targetElement: "mortem", maxMoves: 65, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 51, name: "Philosopher's Quest", targetElement: "lapis", maxMoves: 70, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 52, name: "Ultimate Secret", targetElement: "lapis", maxMoves: 75, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 53, name: "Perfect Stone", targetElement: "lapis", maxMoves: 80, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 54, name: "Alchemist's Dream", targetElement: "lapis", maxMoves: 85, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 55, name: "The Great Work", targetElement: "lapis", maxMoves: 90, gridSize: 6, unlocked: false, completed: false, stars: 0),
            
            // Chapter 5: Expert Challenges (Levels 56-75)
            Level(id: 56, name: "Elemental Master", targetElement: "lapis", maxMoves: 95, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 57, name: "Combination Mastery", targetElement: "aurum", maxMoves: 50, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 58, name: "Speed Trial", targetElement: "tempestas", maxMoves: 25, gridSize: 5, unlocked: false, completed: false, stars: 0),
            Level(id: 59, name: "Precision Craft", targetElement: "metallum", maxMoves: 30, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 60, name: "Ultimate Fusion", targetElement: "lapis", maxMoves: 100, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 61, name: "Tiny Grid Challenge", targetElement: "vapor", maxMoves: 15, gridSize: 3, unlocked: false, completed: false, stars: 0),
            Level(id: 62, name: "Grand Master", targetElement: "lapis", maxMoves: 110, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 63, name: "Elemental Symphony", targetElement: "aurum", maxMoves: 55, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 64, name: "The Final Test", targetElement: "lapis", maxMoves: 120, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 65, name: "Master Alchemist", targetElement: "lapis", maxMoves: 130, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 66, name: "Perfect Harmony", targetElement: "vita", maxMoves: 48, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 67, name: "Ultimate Creation", targetElement: "lapis", maxMoves: 140, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 68, name: "Elemental Perfection", targetElement: "lapis", maxMoves: 150, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 69, name: "Legendary Master", targetElement: "lapis", maxMoves: 160, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 70, name: "The Immortal Stone", targetElement: "lapis", maxMoves: 170, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 71, name: "Divine Alchemy", targetElement: "lapis", maxMoves: 180, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 72, name: "Eternal Quest", targetElement: "lapis", maxMoves: 190, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 73, name: "Ultimate Mastery", targetElement: "lapis", maxMoves: 200, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 74, name: "The Last Secret", targetElement: "lapis", maxMoves: 220, gridSize: 6, unlocked: false, completed: false, stars: 0),
            Level(id: 75, name: "God of Alchemy", targetElement: "lapis", maxMoves: 250, gridSize: 6, unlocked: false, completed: false, stars: 0)
        ]
    }
    
    func completeLevel(id: Int, stars: Int) {
        if let index = levels.firstIndex(where: { $0.id == id }) {
            levels[index] = Level(
                id: levels[index].id,
                name: levels[index].name,
                targetElement: levels[index].targetElement,
                maxMoves: levels[index].maxMoves,
                gridSize: levels[index].gridSize,
                unlocked: levels[index].unlocked,
                completed: true,
                stars: stars
            )
            
            // Unlock next level
            if index + 1 < levels.count {
                levels[index + 1] = Level(
                    id: levels[index + 1].id,
                    name: levels[index + 1].name,
                    targetElement: levels[index + 1].targetElement,
                    maxMoves: levels[index + 1].maxMoves,
                    gridSize: levels[index + 1].gridSize,
                    unlocked: true,
                    completed: levels[index + 1].completed,
                    stars: levels[index + 1].stars
                )
            }
        }
    }
}
