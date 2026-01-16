//
//  OnboardingView.swift
//  1PixelAlchemist
//
//  Three-screen onboarding flow
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    
    var body: some View {
        if hasCompletedOnboarding {
            ContentView()
        } else {
            ZStack {
                Color.paLabTable
                    .ignoresSafeArea()
                
                TabView(selection: $currentPage) {
                    // Page 1: Welcome
                    OnboardingPage(
                        emoji: "🔮",
                        title: "Welcome to Pixel Alchemist",
                        description: "Master the art of alchemy by combining elements and creating powerful substances. Your journey begins here!",
                        color: .paIgnis,
                        pageIndex: 0,
                        currentPage: $currentPage
                    )
                    .tag(0)
                    
                    // Page 2: How to Play
                    OnboardingPage(
                        emoji: "⚗️",
                        title: "Mix & Merge Elements",
                        description: "Combine two elements of the same type to create new, more powerful substances. Use strategy and plan your moves carefully.",
                        color: .paAqua,
                        pageIndex: 1,
                        currentPage: $currentPage
                    )
                    .tag(1)
                    
                    // Page 3: Start Playing
                    OnboardingPage(
                        emoji: "✨",
                        title: "Begin Your Quest",
                        description: "Complete levels, unlock new elements, and discover the secrets of alchemy. The Philosopher's Stone awaits!",
                        color: .paIgnis,
                        pageIndex: 2,
                        currentPage: $currentPage,
                        isLastPage: true,
                        onComplete: {
                            hasCompletedOnboarding = true
                        }
                    )
                    .tag(2)
                }
                .tabViewStyle(.page)
                .indexViewStyle(.page(backgroundDisplayMode: .always))
            }
        }
    }
}

struct OnboardingPage: View {
    let emoji: String
    let title: String
    let description: String
    let color: Color
    let pageIndex: Int
    @Binding var currentPage: Int
    var isLastPage: Bool = false
    var onComplete: (() -> Void)? = nil
    
    @State private var animate = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated emoji
            Text(emoji)
                .font(.system(size: 120))
                .scaleEffect(animate ? 1.1 : 1.0)
                .rotationEffect(.degrees(animate ? 10 : -10))
                .animation(
                    .easeInOut(duration: 2.0)
                    .repeatForever(autoreverses: true),
                    value: animate
                )
                .onAppear {
                    animate = true
                }
            
            // Title
            Text(title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [color, color.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            // Description
            Text(description)
                .font(.system(size: 18, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(8)
                .padding(.horizontal, 50)
            
            Spacer()
            
            // Action button
            if isLastPage {
                Button(action: {
                    onComplete?()
                }) {
                    HStack(spacing: 12) {
                        Text("Get Started")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                        
                        Image(systemName: "arrow.right")
                            .font(.title3)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [color, color.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: color.opacity(0.5), radius: 15, x: 0, y: 5)
                    )
                }
                .padding(.bottom, 60)
            } else {
                // Skip button
                Button(action: {
                    withAnimation {
                        currentPage += 1
                    }
                }) {
                    Text("Next")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(color)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .stroke(color, lineWidth: 2)
                                .background(
                                    Capsule()
                                        .fill(Color.paLabTable.opacity(0.6))
                                )
                        )
                }
                .padding(.bottom, 60)
            }
        }
        .padding()
    }
}

#Preview {
    OnboardingView()
}
