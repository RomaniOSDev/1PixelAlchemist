//
//  ContentView.swift
//  1PixelAlchemist
//
//  Main entry point and navigation hub with beautiful design
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var rotationAngle: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var floatingOffset: CGFloat = 0
    @State private var sparkleOpacity: Double = 0
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    // Animated background
                    AnimatedBackground()
                    
                    // Scrollable content
                    ScrollView {
                        VStack(spacing: min(30, geometry.size.height * 0.04)) {
                            // App title with animations
                            VStack(spacing: 12) {
                                // Alchemical symbol decoration
                                HStack(spacing: 15) {
                                    FloatingElement(emoji: "💧", delay: 0)
                                    FloatingElement(emoji: "🔥", delay: 0.3)
                                    FloatingElement(emoji: "⚡", delay: 0.6)
                                }
                                .padding(.bottom, 8)
                                
                                // Main title - adaptive size
                                Text("Pixel Alchemist")
                                    .font(.system(size: min(50, geometry.size.width * 0.13), weight: .bold, design: .rounded))
                                    .minimumScaleFactor(0.7)
                                    .lineLimit(1)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.paIgnis, .paAqua, .paIgnis],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .shadow(color: .paIgnis.opacity(0.5), radius: 20, x: 0, y: 0)
                                    .scaleEffect(pulseScale)
                                    .onAppear {
                                        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                                            pulseScale = 1.05
                                        }
                                    }
                                
                                // Subtitle
                                Text("Master the elements")
                                    .font(.system(size: min(18, geometry.size.width * 0.045), weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.8))
                                    .padding(.horizontal, min(20, geometry.size.width * 0.05))
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(Color.paLabTable.opacity(0.6))
                                            .overlay(
                                                Capsule()
                                                    .stroke(
                                                        LinearGradient(
                                                            colors: [.paAqua.opacity(0.5), .paIgnis.opacity(0.5)],
                                                            startPoint: .leading,
                                                            endPoint: .trailing
                                                        ),
                                                        lineWidth: 1
                                                    )
                                            )
                                    )
                            }
                            .padding(.top, min(geometry.safeAreaInsets.top + 20, 60))
                            .padding(.bottom, 10)
                            
                            Spacer(minLength: min(30, geometry.size.height * 0.05))
                            
                            // Menu buttons with animations
                            VStack(spacing: 16) {
                                NavigationLink(destination: LevelMapView()) {
                                    MenuButton(
                                        title: "Play",
                                        icon: "gamecontroller.fill",
                                        color: .paAqua,
                                        delay: 0,
                                        geometry: geometry
                                    )
                                }
                                .buttonStyle(PressedButtonStyle())
                                
                                NavigationLink(destination: AlchemyBookView()) {
                                    MenuButton(
                                        title: "Alchemy Book",
                                        icon: "book.fill",
                                        color: .paIgnis,
                                        delay: 0.1,
                                        geometry: geometry
                                    )
                                }
                                .buttonStyle(PressedButtonStyle())
                                
                                NavigationLink(destination: DailyChallengeView()) {
                                    MenuButton(
                                        title: "Daily Challenge",
                                        icon: "calendar",
                                        color: .paIgnis,
                                        delay: 0.2,
                                        geometry: geometry
                                    )
                                }
                                .buttonStyle(PressedButtonStyle())
                                
                                NavigationLink(destination: StatisticsView()) {
                                    MenuButton(
                                        title: "Statistics",
                                        icon: "chart.bar.fill",
                                        color: .paAqua,
                                        delay: 0.3,
                                        geometry: geometry
                                    )
                                }
                                .buttonStyle(PressedButtonStyle())
                                
                                NavigationLink(destination: SettingsView()) {
                                    MenuButton(
                                        title: "Settings",
                                        icon: "gearshape.fill",
                                        color: .white.opacity(0.8),
                                        delay: 0.4,
                                        geometry: geometry
                                    )
                                }
                                .buttonStyle(PressedButtonStyle())
                            }
                            .padding(.horizontal, min(40, geometry.size.width * 0.1))
                            
                            Spacer(minLength: min(30, geometry.size.height * 0.05))
                            
                            // Footer decoration
                            HStack(spacing: 15) {
                                ForEach(["✨", "🔮", "⚗️"], id: \.self) { emoji in
                                    Text(emoji)
                                        .font(.system(size: min(24, geometry.size.width * 0.06)))
                                        .opacity(sparkleOpacity)
                                        .animation(
                                            .easeInOut(duration: 1.5)
                                            .repeatForever(autoreverses: true)
                                            .delay(Double.random(in: 0...1)),
                                            value: sparkleOpacity
                                        )
                                }
                            }
                            .padding(.bottom, min(geometry.safeAreaInsets.bottom + 20, 50))
                            .onAppear {
                                sparkleOpacity = 0.6
                            }
                        }
                        .frame(minHeight: geometry.size.height)
                    }
                }
            }
        }
    }
}

// Animated background with floating elements
struct AnimatedBackground: View {
    @State private var animationOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Base color
            Color.paLabTable
                .ignoresSafeArea()
            
            // Gradient overlay
            LinearGradient(
                colors: [
                    Color.paLabTable,
                    Color.paLabTable.opacity(0.8),
                    Color.paLabTable
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Floating geometric patterns
            GeometryReader { geometry in
                // Circles
                ForEach(0..<5, id: \.self) { index in
                    Circle()
                        .stroke(
                            Color.paAqua.opacity(0.1),
                            lineWidth: 2
                        )
                        .frame(width: CGFloat.random(in: 100...200))
                        .position(
                            x: CGFloat.random(in: 0...geometry.size.width),
                            y: CGFloat.random(in: 0...geometry.size.height) + animationOffset
                        )
                        .blur(radius: 1)
                        .animation(
                            .linear(duration: Double.random(in: 10...20))
                            .repeatForever(autoreverses: false),
                            value: animationOffset
                        )
                }
                
                // Sparkles
                ForEach(0..<8, id: \.self) { index in
                    Circle()
                        .fill(Color.paIgnis.opacity(0.2))
                        .frame(width: 4, height: 4)
                        .position(
                            x: CGFloat.random(in: 0...geometry.size.width),
                            y: CGFloat.random(in: 0...geometry.size.height) + animationOffset * 0.5
                        )
                        .blur(radius: 2)
                }
            }
            .onAppear {
                animationOffset = 1000
            }
        }
    }
}

// Floating element animation
struct FloatingElement: View {
    let emoji: String
    let delay: Double
    @State private var offset: CGFloat = 0
    @State private var rotation: Double = 0
    
    var body: some View {
        Text(emoji)
            .font(.system(size: min(30, UIScreen.main.bounds.width * 0.08)))
            .offset(y: offset)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 2.0 + delay)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    offset = -15
                }
                
                withAnimation(
                    .linear(duration: 4.0)
                    .repeatForever(autoreverses: false)
                    .delay(delay)
                ) {
                    rotation = 360
                }
            }
    }
}

// Enhanced menu button
struct MenuButton: View {
    let title: String
    let icon: String
    let color: Color
    let delay: Double
    let geometry: GeometryProxy
    @State private var isHovered = false
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        HStack(spacing: min(20, geometry.size.width * 0.05)) {
            // Icon with glow
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: min(50, geometry.size.width * 0.12), height: min(50, geometry.size.width * 0.12))
                    .blur(radius: 8)
                
                Image(systemName: icon)
                    .font(.system(size: min(20, geometry.size.width * 0.05)))
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(.system(size: min(20, geometry.size.width * 0.05), weight: .semibold, design: .rounded))
                .minimumScaleFactor(0.8)
                .lineLimit(1)
                .foregroundColor(.white)
            
            Spacer()
            
            // Arrow indicator
            Image(systemName: "chevron.right")
                .font(.system(size: min(14, geometry.size.width * 0.035)))
                .foregroundColor(color.opacity(0.6))
        }
        .padding(min(20, geometry.size.width * 0.05))
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: min(20, geometry.size.width * 0.05))
                .fill(Color.paLabTable.opacity(0.7))
                .overlay(
                    RoundedRectangle(cornerRadius: min(20, geometry.size.width * 0.05))
                        .stroke(
                            LinearGradient(
                                colors: [color.opacity(0.6), color.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 2
                        )
                )
                .shadow(color: color.opacity(0.3), radius: 10, x: 0, y: 5)
        )
        .scaleEffect(scale)
        .opacity(isHovered ? 1.0 : 0.9)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(delay)) {
                scale = 1.0
            }
        }
    }
}

// Button press animation style
struct PressedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    ContentView()
}
