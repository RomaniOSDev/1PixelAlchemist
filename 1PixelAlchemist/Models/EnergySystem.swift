//
//  EnergySystem.swift
//  1PixelAlchemist
//
//  Energy/Mana system for element placement
//

import Foundation
import Combine

class EnergySystem: ObservableObject {
    static let shared = EnergySystem()
    
    @Published var currentEnergy: Int = 10
    @Published var maxEnergy: Int = 10
    @Published var energyRegenRate: Double = 1.0 // Energy per second
    @Published var lastRegenTime: Date = Date()
    
    private var regenTimer: Timer?
    
    private init() {
        startEnergyRegen()
    }
    
    func startEnergyRegen() {
        regenTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.regenerateEnergy()
        }
    }
    
    func stopEnergyRegen() {
        regenTimer?.invalidate()
        regenTimer = nil
    }
    
    private func regenerateEnergy() {
        let now = Date()
        let timePassed = now.timeIntervalSince(lastRegenTime)
        let energyToAdd = Int(timePassed * energyRegenRate)
        
        if energyToAdd > 0 {
            currentEnergy = min(maxEnergy, currentEnergy + energyToAdd)
            lastRegenTime = now
        }
    }
    
    func consumeEnergy(_ amount: Int) -> Bool {
        guard currentEnergy >= amount else { return false }
        currentEnergy -= amount
        return true
    }
    
    func addEnergy(_ amount: Int) {
        currentEnergy = min(maxEnergy, currentEnergy + amount)
    }
    
    func setMaxEnergy(_ value: Int) {
        maxEnergy = value
        currentEnergy = min(currentEnergy, maxEnergy)
    }
    
    // Energy costs for different actions
    struct Costs {
        static let placeElement: Int = 2
        static let useHint: Int = 1
        static let activateSpecial: Int = 5
    }
}
