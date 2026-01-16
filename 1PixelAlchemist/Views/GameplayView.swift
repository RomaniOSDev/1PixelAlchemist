//
//  GameplayView.swift
//  1PixelAlchemist
//
//  Main gameplay screen with grid and controls
//

import SwiftUI

struct GameplayView: View {
    let level: Level
    @StateObject private var gameBoard: GameBoard
    @StateObject private var hintSystem = HintSystem.shared
    @Environment(\.dismiss) var dismiss
    @State private var showWinAlert = false
    @State private var showLoseAlert = false
    @State private var highlightedCells: Set<String> = []
    
    @StateObject private var energySystem = EnergySystem.shared
    @StateObject private var specialManager = SpecialElementManager.shared
    @StateObject private var objectiveManager = LevelObjectiveManager.shared
    
    init(level: Level) {
        self.level = level
        let targetElement = ElementDatabase.shared.element(id: level.targetElement) ?? .aqua
        let obstacles = GridObstacle.generateForLevel(level)
        _gameBoard = StateObject(wrappedValue: GameBoard(
            gridSize: level.gridSize,
            maxMoves: level.maxMoves,
            targetElement: targetElement,
            obstacles: obstacles
        ))
    }
    
    var body: some View {
        ZStack {
            Color.paLabTable
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Top bar with target and moves
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    // Target element display
                    VStack {
                        Text("Target")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        if let target = gameBoard.targetElement.emoji {
                            Text(target)
                                .font(.title)
                        }
                        Text(gameBoard.targetElement.name)
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    // Moves counter
                    VStack {
                        Text("Moves")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        Text("\(gameBoard.movesRemaining)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(gameBoard.movesRemaining <= 3 ? .red : .white)
                    }
                    
                    // Hint button
                    Button(action: {
                        if hintSystem.useHint(for: gameBoard.grid, gridSize: gameBoard.gridSize) {
                            if let hint = hintSystem.currentHint {
                                let key1 = "\(hint.row1),\(hint.col1)"
                                let key2 = "\(hint.row2),\(hint.col2)"
                                highlightedCells = [key1, key2]
                                
                                // Auto-hide hint after 3 seconds
                                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                    highlightedCells.removeAll()
                                    hintSystem.hideHint()
                                }
                            }
                        }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "lightbulb.fill")
                                .font(.caption)
                            Text("\(hintSystem.hintsAvailable)")
                                .font(.caption)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(hintSystem.hintsAvailable > 0 ? .paIgnis : .gray)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.paLabTable.opacity(0.6))
                        .cornerRadius(8)
                    }
                    .disabled(hintSystem.hintsAvailable == 0)
                }
                .padding(.horizontal)
                
                // Energy bar
                HStack {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(.paIgnis)
                    Text("Energy")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text("\(energySystem.currentEnergy)/\(energySystem.maxEnergy)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.paIgnis)
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.paLabTable.opacity(0.3))
                                .frame(height: 8)
                            
                            Rectangle()
                                .fill(Color.paIgnis)
                                .frame(
                                    width: geometry.size.width * CGFloat(energySystem.currentEnergy) / CGFloat(energySystem.maxEnergy),
                                    height: 8
                                )
                        }
                    }
                    .frame(width: 100, height: 8)
                }
                .padding(.horizontal)
                
                // Combo multiplier
                if specialManager.comboMultiplier > 1.0 {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.paIgnis)
                        Text("Combo x\(String(format: "%.1f", specialManager.comboMultiplier))")
                            .font(.headline)
                            .foregroundColor(.paIgnis)
                        if specialManager.streakCount > 0 {
                            Text("Streak: \(specialManager.streakCount)")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 6)
                    .background(Color.paIgnis.opacity(0.2))
                    .cornerRadius(8)
                    .transition(.opacity)
                    .animation(.easeInOut, value: specialManager.comboMultiplier)
                }
                
                // Chain reaction indicator
                if gameBoard.chainReactionCount > 1 {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundColor(.paIgnis)
                        Text("Chain Reaction x\(gameBoard.chainReactionCount)!")
                            .font(.headline)
                            .foregroundColor(.paIgnis)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color.paIgnis.opacity(0.2))
                    .cornerRadius(8)
                    .transition(.opacity)
                    .animation(.easeInOut, value: gameBoard.chainReactionCount)
                }
                
                // Objectives display
                if !objectiveManager.currentObjectives.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(objectiveManager.currentObjectives.enumerated()), id: \.offset) { index, objective in
                            HStack {
                                Image(systemName: objective.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(objective.isCompleted ? .paIgnis : .white.opacity(0.5))
                                Text(String(format: objective.type.description, objective.targetValue))
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                if objective.targetValue > 1 {
                                    Text("\(objective.currentValue)/\(objective.targetValue)")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(.paAqua)
                                }
                            }
                        }
                    }
                    .padding(8)
                    .background(Color.paLabTable.opacity(0.6))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
                
                // Game grid
                VStack(spacing: 4) {
                    ForEach(0..<gameBoard.gridSize, id: \.self) { row in
                        HStack(spacing: 4) {
                            ForEach(0..<gameBoard.gridSize, id: \.self) { col in
                                let cellKey = "\(row),\(col)"
                                CellView(
                                    cell: gameBoard.grid[row][col],
                                    isHighlighted: highlightedCells.contains(cellKey),
                                    shouldAnimate: gameBoard.animateMerge && gameBoard.lastMergedElement?.id == gameBoard.grid[row][col].element?.id,
                                    hasObstacle: gameBoard.grid[row][col].obstacle != nil,
                                    hasSpecial: gameBoard.grid[row][col].specialElement != nil
                                )
                            }
                        }
                    }
                }
                .padding()
                .background(Color.paLabTable.opacity(0.8))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Element buttons
                HStack(spacing: 30) {
                    ElementButton(element: .aqua, energyCost: EnergySystem.Costs.placeElement) {
                        if energySystem.currentEnergy >= EnergySystem.Costs.placeElement {
                            _ = gameBoard.addElement(.aqua)
                        }
                    }
                    
                    ElementButton(element: .ignis, energyCost: EnergySystem.Costs.placeElement) {
                        if energySystem.currentEnergy >= EnergySystem.Costs.placeElement {
                            _ = gameBoard.addElement(.ignis)
                        }
                    }
                }
                .padding(.vertical)
                .disabled(energySystem.currentEnergy < EnergySystem.Costs.placeElement)
                
                Spacer()
            }
            .padding(.vertical)
        }
        .navigationBarHidden(true)
        .onAppear {
            hintSystem.resetHints()
            GameStatistics.shared.startSession()
            
            // Setup objectives for level
            objectiveManager.currentObjectives = objectiveManager.setupObjectives(for: level)
            
            // Initialize energy
            energySystem.setMaxEnergy(10 + level.id * 2)
            energySystem.addEnergy(energySystem.maxEnergy)
        }
        .onDisappear {
            GameStatistics.shared.endSession()
        }
        .onChange(of: gameBoard.gameWon) { won in
            if won || objectiveManager.areAllObjectivesCompleted() {
                showWinAlert = true
                let stars = calculateStars()
                LevelManager.shared.completeLevel(id: level.id, stars: stars)
                GameStatistics.shared.recordLevelCompleted(stars: stars)
                
                // Update daily challenge progress
                DailyChallengeManager.shared.updateProgress(1, for: .completeLevels)
                
                // Reset combo
                specialManager.resetCombo()
            }
        }
        .onChange(of: gameBoard.gameLost) { lost in
            if lost {
                showLoseAlert = true
            }
        }
        .alert("Victory!", isPresented: $showWinAlert) {
            Button("Continue") {
                dismiss()
            }
        } message: {
            Text("You created \(gameBoard.targetElement.name)!")
        }
        .alert("Game Over", isPresented: $showLoseAlert) {
            Button("Retry") {
                gameBoard.reset()
            }
            Button("Quit") {
                dismiss()
            }
        } message: {
            Text("No moves left. Try again!")
        }
    }
    
    private func calculateStars() -> Int {
        // Calculate stars based on moves used (more moves left = more stars)
        let movesUsed = level.maxMoves - gameBoard.movesRemaining
        let efficiency = Double(movesUsed) / Double(level.maxMoves)
        
        if efficiency < 0.5 {
            return 3
        } else if efficiency < 0.75 {
            return 2
        } else {
            return 1
        }
    }
}

struct CellView: View {
    let cell: GridCell
    var isHighlighted: Bool = false
    var shouldAnimate: Bool = false
    var hasObstacle: Bool = false
    var hasSpecial: Bool = false
    @State private var scale: CGFloat = 1.0
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(cell.isEmpty ? Color.paLabTable.opacity(0.3) : (cell.element?.color.uiColor ?? .gray))
                .aspectRatio(1, contentMode: .fit)
            
            // Obstacle overlay
            if hasObstacle, let obstacle = cell.obstacle {
                RoundedRectangle(cornerRadius: 8)
                    .fill(obstacle.type.color.opacity(0.8))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        Text(obstacle.type.emoji)
                            .font(.title3)
                    )
            }
            
            // Element content
            if let element = cell.element {
                if let emoji = element.emoji {
                    Text(emoji)
                        .font(.title2)
                        .scaleEffect(scale)
                        .rotationEffect(.degrees(rotation))
                } else {
                    Text(element.name.prefix(1))
                        .font(.caption)
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                        .scaleEffect(scale)
                }
            }
            
            // Special element indicator
            if hasSpecial, let special = cell.specialElement {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Text(special.emoji)
                            .font(.caption)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                            .padding(2)
                    }
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isHighlighted ? Color.paIgnis : Color.clear, lineWidth: 3)
        )
        .shadow(color: isHighlighted ? .paIgnis.opacity(0.8) : .clear, radius: 8)
        .onChange(of: shouldAnimate) { animate in
            if animate {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    scale = 1.3
                    rotation = 360
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        scale = 1.0
                        rotation = 0
                    }
                }
            }
        }
    }
}

struct ElementButton: View {
    let element: Element
    let energyCost: Int
    let action: () -> Void
    @StateObject private var energySystem = EnergySystem.shared
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Circle()
                    .fill(element.color.uiColor)
                    .frame(width: 60, height: 60)
                    .overlay(
                        Group {
                            if let emoji = element.emoji {
                                Text(emoji)
                                    .font(.title)
                            }
                        }
                    )
                    .opacity(energySystem.currentEnergy >= energyCost ? 1.0 : 0.5)
                
                Text(element.name)
                    .font(.caption)
                    .foregroundColor(.white)
                
                Text("\(energyCost)⚡")
                    .font(.caption2)
                    .foregroundColor(.paIgnis)
            }
        }
        .disabled(energySystem.currentEnergy < energyCost)
    }
}

#Preview {
    GameplayView(level: Level(
        id: 1,
        name: "Test",
        targetElement: "glacies",
        maxMoves: 10,
        gridSize: 4,
        unlocked: true,
        completed: false,
        stars: 0
    ))
}
