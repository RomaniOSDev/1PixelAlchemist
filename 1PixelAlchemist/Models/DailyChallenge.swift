//
//  DailyChallenge.swift
//  1PixelAlchemist
//
//  Daily challenge system
//

import Foundation
import Combine

struct DailyChallenge: Identifiable, Codable {
    let id: String
    let date: Date
    let challengeType: ChallengeType
    let targetValue: Int
    let reward: String
    var progress: Int = 0
    var completed: Bool = false
    
    enum ChallengeType: String, Codable {
        case createElements // Create X elements
        case createSpecificElement // Create specific element X times
        case completeLevels // Complete X levels
        case chainReaction // Create chain reaction of X length
        case movesEfficient // Complete level with X moves left
        
        var description: String {
            switch self {
            case .createElements:
                return "Create %d elements"
            case .createSpecificElement:
                return "Create %d of specific element"
            case .completeLevels:
                return "Complete %d levels"
            case .chainReaction:
                return "Create chain reaction of %d"
            case .movesEfficient:
                return "Complete level with %d+ moves left"
            }
        }
    }
}

class DailyChallengeManager: ObservableObject {
    static let shared = DailyChallengeManager()
    
    @Published var todayChallenge: DailyChallenge?
    @Published var completedChallenges: [String] = []
    
    private let userDefaults = UserDefaults.standard
    private let calendar = Calendar.current
    
    private init() {
        loadOrCreateDailyChallenge()
    }
    
    func loadOrCreateDailyChallenge() {
        // Check if we have a challenge for today
        if let savedDate = userDefaults.object(forKey: "daily_challenge_date") as? Date,
           calendar.isDateInToday(savedDate) {
            // Load existing challenge
            if let data = userDefaults.data(forKey: "daily_challenge"),
               let challenge = try? JSONDecoder().decode(DailyChallenge.self, from: data) {
                todayChallenge = challenge
                return
            }
        }
        
        // Create new daily challenge
        createNewChallenge()
    }
    
    private func createNewChallenge() {
        let types: [DailyChallenge.ChallengeType] = [.createElements, .completeLevels, .chainReaction]
        let randomType = types.randomElement() ?? .createElements
        
        var targetValue: Int
        var reward: String
        
        switch randomType {
        case .createElements:
            targetValue = Int.random(in: 20...50)
            reward = "Bonus Elements"
        case .completeLevels:
            targetValue = Int.random(in: 3...5)
            reward = "Extra Hints"
        case .chainReaction:
            targetValue = Int.random(in: 3...5)
            reward = "Special Recipe"
        default:
            targetValue = 10
            reward = "Reward"
        }
        
        let challenge = DailyChallenge(
            id: UUID().uuidString,
            date: Date(),
            challengeType: randomType,
            targetValue: targetValue,
            reward: reward,
            progress: 0,
            completed: false
        )
        
        todayChallenge = challenge
        saveChallenge()
    }
    
    func updateProgress(_ value: Int, for type: DailyChallenge.ChallengeType) {
        guard var challenge = todayChallenge,
              challenge.challengeType == type,
              !challenge.completed else { return }
        
        challenge = DailyChallenge(
            id: challenge.id,
            date: challenge.date,
            challengeType: challenge.challengeType,
            targetValue: challenge.targetValue,
            reward: challenge.reward,
            progress: min(challenge.progress + value, challenge.targetValue),
            completed: challenge.progress + value >= challenge.targetValue
        )
        
        todayChallenge = challenge
        
        if challenge.completed {
            claimReward()
        }
        
        saveChallenge()
    }
    
    private func claimReward() {
        guard let challenge = todayChallenge else { return }
        completedChallenges.append(challenge.id)
        // Grant reward (could expand to actual rewards later)
    }
    
    private func saveChallenge() {
        guard let challenge = todayChallenge else { return }
        
        userDefaults.set(challenge.date, forKey: "daily_challenge_date")
        if let data = try? JSONEncoder().encode(challenge) {
            userDefaults.set(data, forKey: "daily_challenge")
        }
    }
    
    func isChallengeAvailable() -> Bool {
        return todayChallenge != nil && !todayChallenge!.completed
    }
}
