//
//  GridObstacles.swift
//  1PixelAlchemist
//
//  Obstacles and modifiers for grid cells
//

import Foundation
import SwiftUI
import Combine

enum CellModifierType: String, Codable {
    case stone // Unmovable obstacle
    case teleporterIn // Teleporter entrance
    case teleporterOut // Teleporter exit
    case booster // Doubles merge result
    case weakener // Halves merge result
    case frozen // Frozen cell (temporary)
    
    var emoji: String {
        switch self {
        case .stone: return "🪨"
        case .teleporterIn: return "🌀"
        case .teleporterOut: return "💫"
        case .booster: return "✨"
        case .weakener: return "💀"
        case .frozen: return "🧊"
        }
    }
    
    var color: Color {
        switch self {
        case .stone: return Color(hex: "696969")
        case .teleporterIn: return .paAqua
        case .teleporterOut: return .paIgnis
        case .booster: return .yellow
        case .weakener: return Color(hex: "800080")
        case .frozen: return .paAqua.opacity(0.5)
        }
    }
}

struct GridObstacle: Identifiable, Codable {
    let id = UUID()
    let type: CellModifierType
    let row: Int
    let col: Int
    var linkedRow: Int? // For teleporters
    var linkedCol: Int? // For teleporters
    var durability: Int = 1 // For destructible obstacles
    
    var position: (row: Int, col: Int) {
        (row, col)
    }
    
    var linkedPosition: (row: Int, col: Int)? {
        if let linkedRow = linkedRow, let linkedCol = linkedCol {
            return (linkedRow, linkedCol)
        }
        return nil
    }
    
    init(type: CellModifierType, row: Int, col: Int, linkedRow: Int? = nil, linkedCol: Int? = nil, durability: Int = 1) {
        self.type = type
        self.row = row
        self.col = col
        self.linkedRow = linkedRow
        self.linkedCol = linkedCol
        self.durability = durability
    }
    
    static func generateForLevel(_ level: Level) -> [GridObstacle] {
        var obstacles: [GridObstacle] = []
        let gridSize = level.gridSize
        
        // Higher levels = more obstacles
        let obstacleCount = min(level.id / 3, gridSize * gridSize / 4)
        
        for _ in 0..<obstacleCount {
            let row = Int.random(in: 0..<gridSize)
            let col = Int.random(in: 0..<gridSize)
            
            // 60% stones, 20% teleporters, 20% boosters
            let roll = Double.random(in: 0...1)
            if roll < 0.6 {
                obstacles.append(GridObstacle(
                    type: .stone,
                    row: row,
                    col: col,
                    durability: level.id > 5 ? 2 : 1
                ))
            } else if roll < 0.8 {
                // Create teleporter pair
                let outRow = Int.random(in: 0..<gridSize)
                let outCol = Int.random(in: 0..<gridSize)
                obstacles.append(GridObstacle(
                    type: .teleporterIn,
                    row: row,
                    col: col,
                    linkedRow: outRow,
                    linkedCol: outCol
                ))
                obstacles.append(GridObstacle(
                    type: .teleporterOut,
                    row: outRow,
                    col: outCol,
                    linkedRow: row,
                    linkedCol: col
                ))
            } else {
                obstacles.append(GridObstacle(
                    type: .booster,
                    row: row,
                    col: col
                ))
            }
        }
        
        return obstacles
    }
}

class ObstacleManager: ObservableObject {
    static let shared = ObstacleManager()
    
    @Published var obstacles: [GridObstacle] = []
    
    private init() {}
    
    func hasObstacle(at position: (row: Int, col: Int), type: CellModifierType? = nil) -> Bool {
        return obstacles.contains { obstacle in
            obstacle.row == position.row &&
            obstacle.col == position.col &&
            (type == nil || obstacle.type == type)
        }
    }
    
    func getObstacle(at position: (row: Int, col: Int)) -> GridObstacle? {
        return obstacles.first { obstacle in
            obstacle.row == position.row &&
            obstacle.col == position.col
        }
    }
    
    func damageObstacle(at position: (row: Int, col: Int)) {
        if let index = obstacles.firstIndex(where: { $0.row == position.row && $0.col == position.col }) {
            obstacles[index].durability -= 1
            if obstacles[index].durability <= 0 {
                obstacles.remove(at: index)
            }
        }
    }
    
    func teleport(from position: (row: Int, col: Int)) -> (row: Int, col: Int)? {
        if let obstacle = obstacles.first(where: { $0.row == position.row && $0.col == position.col && $0.type == .teleporterIn }),
           let linkedRow = obstacle.linkedRow,
           let linkedCol = obstacle.linkedCol {
            return (linkedRow, linkedCol)
        }
        return nil
    }
}
