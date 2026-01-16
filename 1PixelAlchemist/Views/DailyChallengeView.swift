//
//  DailyChallengeView.swift
//  1PixelAlchemist
//
//  Daily challenges screen
//

import SwiftUI

struct DailyChallengeView: View {
    @StateObject private var challengeManager = DailyChallengeManager.shared
    
    var body: some View {
        ZStack {
            Color.paLabTable
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Title
                    Text("Daily Challenge")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.paIgnis)
                        .padding(.top, 40)
                    
                    if let challenge = challengeManager.todayChallenge {
                        // Challenge card
                        VStack(spacing: 20) {
                            // Challenge info
                            VStack(spacing: 10) {
                                Text("Today's Challenge")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.8))
                                
                                Text(String(format: challenge.challengeType.description, challenge.targetValue))
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                            }
                            
                            // Progress bar
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Progress")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                    Spacer()
                                    Text("\(challenge.progress)/\(challenge.targetValue)")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(.paIgnis)
                                }
                                
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        Rectangle()
                                            .fill(Color.paLabTable.opacity(0.3))
                                            .frame(height: 20)
                                            .cornerRadius(10)
                                        
                                        Rectangle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [.paAqua, .paIgnis],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                            .frame(
                                                width: geometry.size.width * CGFloat(challenge.progress) / CGFloat(challenge.targetValue),
                                                height: 20
                                            )
                                            .cornerRadius(10)
                                            .animation(.easeInOut, value: challenge.progress)
                                    }
                                }
                                .frame(height: 20)
                            }
                            
                            // Reward
                            HStack {
                                Image(systemName: "gift.fill")
                                    .foregroundColor(.paIgnis)
                                Text("Reward: \(challenge.reward)")
                                    .foregroundColor(.white)
                            }
                            .padding(.top, 10)
                            
                            // Completion status
                            if challenge.completed {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.paIgnis)
                                    Text("Completed!")
                                        .fontWeight(.bold)
                                        .foregroundColor(.paIgnis)
                                }
                                .padding(.top, 10)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.paLabTable.opacity(0.6))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(challenge.completed ? Color.paIgnis : Color.paAqua, lineWidth: 2)
                                )
                        )
                        .padding(.horizontal)
                    } else {
                        Text("No challenge available")
                            .foregroundColor(.white.opacity(0.7))
                            .padding()
                    }
                    
                    // Info text
                    Text("Complete daily challenges to earn rewards and unlock special content!")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            challengeManager.loadOrCreateDailyChallenge()
        }
    }
}

#Preview {
    NavigationStack {
        DailyChallengeView()
    }
}
