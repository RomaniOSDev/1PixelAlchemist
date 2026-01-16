//
//  EndlessMode.swift
//  1PixelAlchemist
//
//  Endless mode with increasing difficulty
//

import Foundation
import Combine

struct EndlessGameSession: Codable {
    var score: Int = 0
    var wave: Int = 1
    var targetElement: Element?
    var movesRemaining: Int = 15
    var gridSize: Int = 4
    var isActive: Bool = false
}

class EndlessModeManager: ObservableObject {
    static let shared = EndlessModeManager()
    
    @Published var currentSession: EndlessGameSession = EndlessGameSession()
    @Published var highScore: Int = 0
    @Published var bestWave: Int = 0
    
    private let userDefaults = UserDefaults.standard
    private var baseElements: [Element] = [.aqua, .ignis]
    
    private init() {
        loadHighScores()
    }
    
    func startNewSession() {
        currentSession = EndlessGameSession(
            score: 0,
            wave: 1,
            targetElement: generateTargetForWave(1),
            movesRemaining: 15,
            gridSize: 4,
            isActive: true
        )
    }
    
    func completeWave(score: Int) {
        guard currentSession.isActive else { return }
        
        currentSession.score += score
        currentSession.wave += 1
        
        // Increase difficulty
        let newMoves = max(10, 15 - (currentSession.wave / 2))
        let newGridSize = min(6, 4 + (currentSession.wave / 3))
        
        currentSession.movesRemaining = newMoves
        currentSession.gridSize = newGridSize
        currentSession.targetElement = generateTargetForWave(currentSession.wave)
        
        // Update best records
        if currentSession.score > highScore {
            highScore = currentSession.score
        }
        if currentSession.wave > bestWave {
            bestWave = currentSession.wave
        }
        
        saveHighScores()
    }
    
    func endSession() {
        currentSession.isActive = false
        saveHighScores()
    }
    
    func useMove() {
        guard currentSession.isActive else { return }
        currentSession.movesRemaining -= 1
        
        if currentSession.movesRemaining <= 0 {
            endSession()
        }
    }
    
    private func generateTargetForWave(_ wave: Int) -> Element {
        let elementDatabase = ElementDatabase.shared
        let allElements = elementDatabase.allElements
        
        // First few waves: basic elements (level 0-1)
        if wave <= 3 {
            return allElements.filter { $0.level <= 1 }.randomElement() ?? .aqua
        }
        // Middle waves: intermediate (level 2-3)
        else if wave <= 7 {
            return allElements.filter { $0.level <= 3 }.randomElement() ?? .glacies
        }
        // Advanced waves: all elements (level 4+)
        else {
            return allElements.randomElement() ?? .aurum
        }
    }
    
    private func saveHighScores() {
        userDefaults.set(highScore, forKey: "endless_highScore")
        userDefaults.set(bestWave, forKey: "endless_bestWave")
    }
    
    private func loadHighScores() {
        highScore = userDefaults.integer(forKey: "endless_highScore")
        bestWave = userDefaults.integer(forKey: "endless_bestWave")
    }
}
