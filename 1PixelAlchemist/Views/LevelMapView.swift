//
//  LevelMapView.swift
//  1PixelAlchemist
//
//  Level selection map styled as ancient alchemical scroll
//

import SwiftUI

struct LevelMapView: View {
    @StateObject private var levelManager = LevelManager.shared
    
    var body: some View {
        ZStack {
            // Background - ancient scroll style
            Color.paLabTable
                .ignoresSafeArea()
            
            // Decorative scroll texture
            ScrollBackgroundView()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Title
                    Text("Alchemy Map")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.paIgnis)
                        .padding(.top, 40)
                    
                    // Level grid
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 20),
                        GridItem(.flexible(), spacing: 20),
                        GridItem(.flexible(), spacing: 20)
                    ], spacing: 30) {
                        ForEach(levelManager.levels) { level in
                            if level.unlocked {
                                NavigationLink(destination: GameplayView(level: level)) {
                                    LevelCardView(level: level)
                                }
                                .buttonStyle(PlainButtonStyle())
                            } else {
                                LevelCardView(level: level)
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 20)
                }
            }
        }
    }
}

struct LevelCardView: View {
    let level: Level
    
    var body: some View {
        ZStack {
            // Flask/reticle shape background
            RoundedRectangle(cornerRadius: 20)
                .fill(level.unlocked ? Color.paLabTable.opacity(0.6) : Color.gray.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(level.unlocked ? Color.paAqua : Color.gray, lineWidth: 2)
                )
            
            VStack(spacing: 8) {
                if level.unlocked {
                    if level.completed {
                        // Star for completed levels
                        Image(systemName: "star.fill")
                            .font(.title)
                            .foregroundColor(.paIgnis)
                    } else {
                        // Level number or icon
                        Text("\(level.id)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.paAqua)
                    }
                    
                    // Level name
                    Text(level.name)
                        .font(.caption)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    // Stars for completed
                    if level.completed && level.stars > 0 {
                        HStack(spacing: 4) {
                            ForEach(0..<level.stars, id: \.self) { _ in
                                Image(systemName: "star.fill")
                                    .font(.caption)
                                    .foregroundColor(.paIgnis)
                            }
                        }
                    }
                } else {
                    // Lock icon for locked levels
                    Image(systemName: "lock.fill")
                        .font(.title)
                        .foregroundColor(.paAqua.opacity(0.5))
                }
            }
            .padding(15)
        }
        .frame(height: 100)
        .opacity(level.unlocked ? 1.0 : 0.6)
    }
}

struct ScrollBackgroundView: View {
    var body: some View {
        ZStack {
            // Parchment-like texture overlay
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.paLabTable.opacity(0.8),
                            Color.paLabTable.opacity(0.6)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            // Decorative alchemical symbols (simple patterns)
            GeometryReader { geometry in
                ForEach(0..<5, id: \.self) { _ in
                    Circle()
                        .stroke(Color.paAqua.opacity(0.1), lineWidth: 1)
                        .frame(width: CGFloat.random(in: 50...150))
                        .position(
                            x: CGFloat.random(in: 0...geometry.size.width),
                            y: CGFloat.random(in: 0...geometry.size.height)
                        )
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        LevelMapView()
    }
}
