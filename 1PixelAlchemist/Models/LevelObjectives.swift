//
//  LevelObjectives.swift
//  1PixelAlchemist
//
//  Different level objective types
//

import Foundation
import Combine

enum LevelObjectiveType: String, Codable {
    case createTarget // Default: Create target element
    case clearElements // Remove all of specific element type
    case surviveTurns // Survive N turns without filling
    case collectElements // Create set of X different elements
    case comboChain // Create N chain reactions in a row
    case efficientMoves // Create target with moves remaining
    case destroyObstacles // Destroy all stone obstacles
    case blitzTimer // Complete in time limit
    
    var description: String {
        switch self {
        case .createTarget:
            return "Create target element"
        case .clearElements:
            return "Remove all marked elements"
        case .surviveTurns:
            return "Survive for %d turns"
        case .collectElements:
            return "Collect %d different elements"
        case .comboChain:
            return "Create %d chain reactions"
        case .efficientMoves:
            return "Complete with %d+ moves left"
        case .destroyObstacles:
            return "Destroy all obstacles"
        case .blitzTimer:
            return "Complete before time runs out"
        }
    }
}

struct LevelObjective: Codable {
    let type: LevelObjectiveType
    let targetValue: Int
    var currentValue: Int = 0
    var targetElementId: String? // For createTarget, clearElements
    
    var isCompleted: Bool {
        return currentValue >= targetValue
    }
}

class LevelObjectiveManager: ObservableObject {
    static let shared = LevelObjectiveManager()
    
    @Published var currentObjectives: [LevelObjective] = []
    
    func setupObjectives(for level: Level) -> [LevelObjective] {
        // Default: create target
        if level.id % 4 == 0 {
            // Every 4th level: special objective
            let specialTypes: [LevelObjectiveType] = [
                .clearElements,
                .surviveTurns,
                .collectElements,
                .comboChain
            ]
            
            if let type = specialTypes.randomElement() {
                return [LevelObjective(
                    type: type,
                    targetValue: calculateTargetValue(for: type, level: level),
                    targetElementId: type == .clearElements ? level.targetElement : nil
                )]
            }
        }
        
        // Default: create target element
        return [LevelObjective(
            type: .createTarget,
            targetValue: 1,
            targetElementId: level.targetElement
        )]
    }
    
    func updateObjective(type: LevelObjectiveType, value: Int) {
        if let index = currentObjectives.firstIndex(where: { $0.type == type }) {
            currentObjectives[index] = LevelObjective(
                type: currentObjectives[index].type,
                targetValue: currentObjectives[index].targetValue,
                currentValue: currentObjectives[index].currentValue + value,
                targetElementId: currentObjectives[index].targetElementId
            )
        }
    }
    
    func checkObjective(for elementId: String) {
        for index in currentObjectives.indices {
            switch currentObjectives[index].type {
            case .createTarget:
                if currentObjectives[index].targetElementId == elementId {
                    currentObjectives[index] = LevelObjective(
                        type: currentObjectives[index].type,
                        targetValue: currentObjectives[index].targetValue,
                        currentValue: 1,
                        targetElementId: currentObjectives[index].targetElementId
                    )
                }
            case .clearElements:
                if currentObjectives[index].targetElementId == elementId {
                    currentObjectives[index] = LevelObjective(
                        type: currentObjectives[index].type,
                        targetValue: currentObjectives[index].targetValue,
                        currentValue: max(0, currentObjectives[index].currentValue - 1),
                        targetElementId: currentObjectives[index].targetElementId
                    )
                }
            default:
                break
            }
        }
    }
    
    func areAllObjectivesCompleted() -> Bool {
        return currentObjectives.allSatisfy { $0.isCompleted }
    }
    
    private func calculateTargetValue(for type: LevelObjectiveType, level: Level) -> Int {
        switch type {
        case .surviveTurns:
            return 15 + level.id * 2
        case .collectElements:
            return min(5, 3 + level.id / 3)
        case .comboChain:
            return 3 + level.id / 5
        default:
            return 1
        }
    }
}
