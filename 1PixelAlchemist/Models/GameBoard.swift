//
//  GameBoard.swift
//  1PixelAlchemist
//
//  Game board model with falling and merging mechanics
//

import Foundation
import Combine
import SwiftUI

struct GridCell: Identifiable {
    let id = UUID()
    var element: Element?
    var obstacle: GridObstacle?
    var specialElement: SpecialElementType?
    var isFrozen: Bool = false
    var elementLevel: Int = 1 // For multi-layer elements
    
    var isEmpty: Bool { 
        element == nil && obstacle == nil && specialElement == nil
    }
    
    var isBlocked: Bool {
        obstacle?.type == .stone
    }
}

class GameBoard: ObservableObject {
    @Published var grid: [[GridCell]]
    @Published var movesRemaining: Int
    @Published var targetElement: Element
    @Published var gameWon: Bool = false
    @Published var gameLost: Bool = false
    @Published var chainReactionCount: Int = 0
    @Published var lastMergedElement: Element?
    @Published var animateMerge: Bool = false
    @Published var obstacles: [GridObstacle] = []
    @Published var timeRemaining: TimeInterval? // For Blitz mode
    @Published var tripleMergeAvailable: Bool = false
    
    let gridSize: Int
    private let maxMoves: Int
    private let elementDatabase = ElementDatabase.shared
    private let statistics = GameStatistics.shared
    private let specialManager = SpecialElementManager.shared
    private let obstacleManager = ObstacleManager.shared
    private let energySystem = EnergySystem.shared
    private let objectiveManager = LevelObjectiveManager.shared
    
    init(gridSize: Int, maxMoves: Int, targetElement: Element, obstacles: [GridObstacle] = []) {
        self.gridSize = gridSize
        self.maxMoves = maxMoves
        self.targetElement = targetElement
        self.movesRemaining = maxMoves
        self.obstacles = obstacles
        
        // Initialize empty grid
        grid = Array(repeating: Array(repeating: GridCell(), count: gridSize), count: gridSize)
        
        // Place obstacles on grid
        for obstacle in obstacles {
            if obstacle.row < gridSize && obstacle.col < gridSize {
                grid[obstacle.row][obstacle.col].obstacle = obstacle
            }
        }
    }
    
    // Add element at random empty position (top row priority)
    func addElement(_ element: Element) -> Bool {
        guard movesRemaining > 0 else { return false }
        
        // Check energy cost
        guard energySystem.consumeEnergy(EnergySystem.Costs.placeElement) else { return false }
        
        // Check for special element chance
        if let specialType = SpecialElement.createRandom(level: 1) {
            // Create special element instead
            return addSpecialElement(specialType, baseElement: element)
        }
        
        // Find empty cells in top rows first
        var emptyPositions: [(row: Int, col: Int)] = []
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if grid[row][col].isEmpty && !grid[row][col].isBlocked {
                    emptyPositions.append((row, col))
                }
            }
        }
        
        guard !emptyPositions.isEmpty else { return false }
        
        // Prefer top rows
        let topRowPositions = emptyPositions.filter { $0.row < 2 }
        let selectedPosition = topRowPositions.isEmpty ? emptyPositions.randomElement()! : topRowPositions.randomElement()!
        
        // Check for teleporter
        if let teleportPos = obstacleManager.teleport(from: selectedPosition) {
            grid[teleportPos.row][teleportPos.col].element = element
        } else {
            grid[selectedPosition.row][selectedPosition.col].element = element
        }
        
        movesRemaining -= 1
        
        // Trigger falling and merging
        processTurn()
        
        return true
    }
    
    // Add special element
    func addSpecialElement(_ specialType: SpecialElementType, baseElement: Element) -> Bool {
        var emptyPositions: [(row: Int, col: Int)] = []
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if grid[row][col].isEmpty && !grid[row][col].isBlocked {
                    emptyPositions.append((row, col))
                }
            }
        }
        
        guard !emptyPositions.isEmpty else { return false }
        let selectedPosition = emptyPositions.randomElement()!
        
        grid[selectedPosition.row][selectedPosition.col].element = baseElement
        grid[selectedPosition.row][selectedPosition.col].specialElement = specialType
        
        return true
    }
    
    // Activate special element
    func activateSpecial(at position: (row: Int, col: Int)) {
        guard let specialType = grid[position.row][position.col].specialElement else { return }
        
        switch specialType {
        case .lightning:
            specialManager.activateLightning(at: position, grid: &grid, gridSize: gridSize)
        case .explosion:
            specialManager.activateExplosion(at: position, grid: &grid, gridSize: gridSize)
        case .freeze:
            specialManager.activateFreeze(at: position, grid: &grid, gridSize: gridSize)
        case .multiplier:
            specialManager.comboMultiplier *= 2.0
        default:
            break
        }
        
        grid[position.row][position.col].specialElement = nil
        fallElements()
    }
    
    // Process turn: falling, merging, and checking win/lose
    private func processTurn() {
        // Make elements fall
        fallElements()
        
        // Merge adjacent same elements
        var merged = false
        var chainLength = 0
        repeat {
            merged = mergeAdjacent()
            if merged {
                chainLength += 1
                fallElements()
                
                // Update combo based on chain length
                specialManager.updateCombo(streak: chainLength)
                
                // Record chain reaction
                if chainLength > 1 {
                    chainReactionCount = chainLength
                    statistics.recordChainReaction(length: chainLength)
                    
                    // Update daily challenge progress for chain reactions
                    if chainLength >= 3 {
                        DailyChallengeManager.shared.updateProgress(1, for: .chainReaction)
                    }
                }
            }
        } while merged
        
        // Reset combo if no chain reaction
        if chainLength == 0 {
            specialManager.resetCombo()
        }
        
        // Check win condition
        checkWinCondition()
        
        // Check lose condition
        if movesRemaining == 0 && !gameWon {
            checkLoseCondition()
        }
        
        // Record moves
        statistics.recordMoves(1)
    }
    
    // Make elements fall down
    private func fallElements() {
        for col in 0..<gridSize {
            var cells: [(element: Element?, special: SpecialElementType?, level: Int, frozen: Bool)] = []
            
            // Collect all cells from bottom to top
            for row in (0..<gridSize).reversed() {
                if !grid[row][col].isBlocked {
                    cells.append((
                        element: grid[row][col].element,
                        special: grid[row][col].specialElement,
                        level: grid[row][col].elementLevel,
                        frozen: grid[row][col].isFrozen
                    ))
                }
            }
            
            // Clear column (keep obstacles)
            for row in 0..<gridSize {
                if !grid[row][col].isBlocked {
                    grid[row][col].element = nil
                    grid[row][col].specialElement = nil
                    grid[row][col].elementLevel = 1
                    grid[row][col].isFrozen = false
                }
            }
            
            // Place elements from bottom, skipping blocked cells
            var cellIndex = 0
            for row in (0..<gridSize).reversed() {
                if !grid[row][col].isBlocked && cellIndex < cells.count {
                    grid[row][col].element = cells[cellIndex].element
                    grid[row][col].specialElement = cells[cellIndex].special
                    grid[row][col].elementLevel = cells[cellIndex].level
                    grid[row][col].isFrozen = cells[cellIndex].frozen
                    cellIndex += 1
                }
            }
        }
    }
    
    // Merge adjacent identical elements
    private func mergeAdjacent() -> Bool {
        var didMerge = false
        var mergedCells = Set<String>() // Track merged cells to avoid double-merging
        var newGrid = grid
        
        // Check for horizontal merges
        for row in 0..<gridSize {
            var col = 0
            while col < gridSize - 1 {
                let cellKey1 = "\(row),\(col)"
                let cellKey2 = "\(row),\(col + 1)"
                
                if mergedCells.contains(cellKey1) || mergedCells.contains(cellKey2) {
                    col += 1
                    continue
                }
                
                if let element1 = grid[row][col].element,
                   let element2 = grid[row][col + 1].element,
                   element1.id == element2.id {
                    
                    // Check for triple merge (three in a row)
                    if col + 2 < gridSize,
                       let element3 = grid[row][col + 2].element,
                       element1.id == element2.id && element2.id == element3.id {
                        // Triple merge!
                        if let combined = elementDatabase.combine(element1, element2) {
                            // Boost result
                            newGrid[row][col].element = combined
                            newGrid[row][col + 1].element = nil
                            newGrid[row][col + 2].element = nil
                            mergedCells.insert(cellKey1)
                            mergedCells.insert(cellKey2)
                            mergedCells.insert("\(row),\(col + 2)")
                            didMerge = true
                            
                            // Record element
                            if let combo = newGrid[row][col].element {
                                lastMergedElement = combo
                                animateMerge = true
                                statistics.recordElementCreated(combo)
                                objectiveManager.checkObjective(for: combo.id)
                            }
                            
                            col += 3
                            continue
                        }
                    }
                    
                    // Try to combine
                    if let combined = elementDatabase.combine(element1, element2) {
                        // Check for booster cell
                        let boosterBonus = obstacleManager.hasObstacle(at: (row, col), type: .booster) ? 1 : 0
                        
                        newGrid[row][col].element = combined
                        newGrid[row][col + 1].element = nil
                        mergedCells.insert(cellKey1)
                        mergedCells.insert(cellKey2)
                        didMerge = true
                        
                        // Record element creation
                        lastMergedElement = combined
                        animateMerge = true
                        statistics.recordElementCreated(combined)
                        
                        // Update daily challenge progress
                        DailyChallengeManager.shared.updateProgress(1, for: .createElements)
                        objectiveManager.checkObjective(for: combined.id)
                        
                        col += 2 // Skip both cells
                        continue
                    }
                }
                col += 1
            }
        }
        
        // Check for vertical merges
        for row in 0..<gridSize - 1 {
            for col in 0..<gridSize {
                let cellKey1 = "\(row),\(col)"
                let cellKey2 = "\(row + 1),\(col)"
                
                if mergedCells.contains(cellKey1) || mergedCells.contains(cellKey2) {
                    continue
                }
                
                if let element1 = grid[row][col].element,
                   let element2 = grid[row + 1][col].element,
                   element1.id == element2.id {
                    
                    // Try to combine
                    if let combined = elementDatabase.combine(element1, element2) {
                        newGrid[row][col].element = combined
                        newGrid[row + 1][col].element = nil
                        mergedCells.insert(cellKey1)
                        mergedCells.insert(cellKey2)
                        didMerge = true
                        
                        // Record element creation
                        lastMergedElement = combined
                        animateMerge = true
                        statistics.recordElementCreated(combined)
                        
                        // Update daily challenge progress
                        DailyChallengeManager.shared.updateProgress(1, for: .createElements)
                    }
                }
            }
        }
        
        if didMerge {
            grid = newGrid
        }
        
        return didMerge
    }
    
    // Check if target element is on board
    private func checkWinCondition() {
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if let element = grid[row][col].element,
                   element.id == targetElement.id {
                    gameWon = true
                    return
                }
            }
        }
    }
    
    // Check if game is lost (no moves, no target)
    private func checkLoseCondition() {
        if movesRemaining == 0 && !gameWon {
            gameLost = true
        }
    }
    
    // Reset game
    func reset() {
        grid = Array(repeating: Array(repeating: GridCell(), count: gridSize), count: gridSize)
        movesRemaining = maxMoves
        gameWon = false
        gameLost = false
        chainReactionCount = 0
        lastMergedElement = nil
        animateMerge = false
    }
}
