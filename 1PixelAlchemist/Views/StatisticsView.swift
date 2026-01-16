//
//  StatisticsView.swift
//  1PixelAlchemist
//
//  Statistics and progress screen
//

import SwiftUI

struct StatisticsView: View {
    @StateObject private var statistics = GameStatistics.shared
    
    var body: some View {
        ZStack {
            Color.paLabTable
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Title
                    Text("Statistics")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.paIgnis)
                        .padding(.top, 40)
                    
                    // Overall stats
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Overall Progress")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        StatRow(title: "Elements Created", value: "\(statistics.totalElementsCreated)")
                        StatRow(title: "Levels Completed", value: "\(statistics.levelsCompleted)")
                        StatRow(title: "Average Stars", value: String(format: "%.1f", statistics.averageStars))
                        StatRow(title: "Total Moves", value: "\(statistics.totalMoves)")
                        StatRow(title: "Chain Reactions", value: "\(statistics.chainReactions)")
                        StatRow(title: "Longest Chain", value: "\(statistics.longestChain)")
                        StatRow(title: "Play Time", value: formatTime(statistics.totalPlayTime))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.paLabTable.opacity(0.6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.paAqua, lineWidth: 1)
                            )
                    )
                    .padding(.horizontal)
                    
                    // Top created elements
                    if !statistics.elementsCreatedCount.isEmpty {
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Top Created Elements")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            ForEach(Array(statistics.getTopCreatedElements(limit: 5).enumerated()), id: \.offset) { index, item in
                                HStack {
                                    Text("#\(index + 1)")
                                        .font(.caption)
                                        .foregroundColor(.paIgnis)
                                        .frame(width: 30)
                                    
                                    if let emoji = item.0.emoji {
                                        Text(emoji)
                                            .font(.title3)
                                    }
                                    
                                    Text(item.0.name)
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Text("\(item.1)")
                                        .fontWeight(.bold)
                                        .foregroundColor(.paAqua)
                                }
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.paLabTable.opacity(0.6))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.paAqua, lineWidth: 1)
                                )
                        )
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct StatRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.white.opacity(0.8))
            Spacer()
            Text(value)
                .fontWeight(.bold)
                .foregroundColor(.paAqua)
        }
    }
}

#Preview {
    NavigationStack {
        StatisticsView()
    }
}
