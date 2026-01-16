//
//  HintSystem.swift
//  1PixelAlchemist
//
//  Hint system for gameplay assistance
//

import Foundation
import Combine

struct HintPosition {
    let row1: Int
    let col1: Int
    let row2: Int
    let col2: Int
    let isHorizontal: Bool
}

class HintSystem: ObservableObject {
    static let shared = HintSystem()
    
    @Published var hintsAvailable: Int = 3
    @Published var currentHint: HintPosition?
    @Published var showHint: Bool = false
    
    private let maxHintsPerLevel = 3
    
    func resetHints() {
        hintsAvailable = maxHintsPerLevel
        currentHint = nil
        showHint = false
    }
    
    func findHint(for grid: [[GridCell]], gridSize: Int) -> HintPosition? {
        // Find possible merges on the grid
        // Check horizontal merges
        for row in 0..<gridSize {
            for col in 0..<gridSize - 1 {
                if let element1 = grid[row][col].element,
                   let element2 = grid[row][col + 1].element,
                   element1.id == element2.id {
                    return HintPosition(row1: row, col1: col, row2: row, col2: col + 1, isHorizontal: true)
                }
            }
        }
        
        // Check vertical merges
        for row in 0..<gridSize - 1 {
            for col in 0..<gridSize {
                if let element1 = grid[row][col].element,
                   let element2 = grid[row + 1][col].element,
                   element1.id == element2.id {
                    return HintPosition(row1: row, col1: col, row2: row + 1, col2: col, isHorizontal: false)
                }
            }
        }
        
        return nil
    }
    
    func useHint(for grid: [[GridCell]], gridSize: Int) -> Bool {
        guard hintsAvailable > 0 else { return false }
        
        if let hint = findHint(for: grid, gridSize: gridSize) {
            currentHint = hint
            showHint = true
            hintsAvailable -= 1
            return true
        }
        
        return false
    }
    
    func hideHint() {
        showHint = false
    }
}
