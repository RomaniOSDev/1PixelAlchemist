//
//  GameStatistics.swift
//  1PixelAlchemist
//
//  Statistics tracking system
//

import Foundation
import Combine

class GameStatistics: ObservableObject {
    static let shared = GameStatistics()
    
    @Published var totalElementsCreated: Int = 0
    @Published var levelsCompleted: Int = 0
    @Published var totalPlayTime: TimeInterval = 0
    @Published var elementsCreatedCount: [String: Int] = [:] // Element ID -> Count
    @Published var averageStars: Double = 0.0
    @Published var totalMoves: Int = 0
    @Published var chainReactions: Int = 0
    @Published var longestChain: Int = 0
    
    private var sessionStartTime: Date?
    private let userDefaults = UserDefaults.standard
    
    private init() {
        loadStatistics()
    }
    
    func startSession() {
        sessionStartTime = Date()
    }
    
    func endSession() {
        if let start = sessionStartTime {
            totalPlayTime += Date().timeIntervalSince(start)
            sessionStartTime = nil
            saveStatistics()
        }
    }
    
    func recordElementCreated(_ element: Element) {
        totalElementsCreated += 1
        elementsCreatedCount[element.id, default: 0] += 1
        saveStatistics()
    }
    
    func recordLevelCompleted(stars: Int) {
        levelsCompleted += 1
        
        // Update average stars
        let totalStars = averageStars * Double(levelsCompleted - 1) + Double(stars)
        averageStars = totalStars / Double(levelsCompleted)
        
        saveStatistics()
    }
    
    func recordMoves(_ moves: Int) {
        totalMoves += moves
        saveStatistics()
    }
    
    func recordChainReaction(length: Int) {
        chainReactions += 1
        if length > longestChain {
            longestChain = length
        }
        saveStatistics()
    }
    
    func getTopCreatedElements(limit: Int = 5) -> [(Element, Int)] {
        let elementDatabase = ElementDatabase.shared
        return elementsCreatedCount
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .compactMap { (id, count) in
                guard let element = elementDatabase.element(id: id) else { return nil }
                return (element, count)
            }
    }
    
    func resetStatistics() {
        totalElementsCreated = 0
        levelsCompleted = 0
        totalPlayTime = 0
        elementsCreatedCount = [:]
        averageStars = 0.0
        totalMoves = 0
        chainReactions = 0
        longestChain = 0
        saveStatistics()
    }
    
    // MARK: - Persistence
    
    private func saveStatistics() {
        userDefaults.set(totalElementsCreated, forKey: "stats_totalElements")
        userDefaults.set(levelsCompleted, forKey: "stats_levelsCompleted")
        userDefaults.set(totalPlayTime, forKey: "stats_totalPlayTime")
        userDefaults.set(elementsCreatedCount, forKey: "stats_elementsCount")
        userDefaults.set(averageStars, forKey: "stats_averageStars")
        userDefaults.set(totalMoves, forKey: "stats_totalMoves")
        userDefaults.set(chainReactions, forKey: "stats_chainReactions")
        userDefaults.set(longestChain, forKey: "stats_longestChain")
    }
    
    private func loadStatistics() {
        totalElementsCreated = userDefaults.integer(forKey: "stats_totalElements")
        levelsCompleted = userDefaults.integer(forKey: "stats_levelsCompleted")
        totalPlayTime = userDefaults.double(forKey: "stats_totalPlayTime")
        
        if let dict = userDefaults.dictionary(forKey: "stats_elementsCount") as? [String: Int] {
            elementsCreatedCount = dict
        }
        
        averageStars = userDefaults.double(forKey: "stats_averageStars")
        totalMoves = userDefaults.integer(forKey: "stats_totalMoves")
        chainReactions = userDefaults.integer(forKey: "stats_chainReactions")
        longestChain = userDefaults.integer(forKey: "stats_longestChain")
    }
}
