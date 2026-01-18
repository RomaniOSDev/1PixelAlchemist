//
//  SettingsView.swift
//  1PixelAlchemist
//
//  Settings and achievements screen
//

import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @AppStorage("soundEnabled") private var soundEnabled = true
    @State private var achievements: [Achievement] = [
        Achievement(id: "novice", title: "Novice Alchemist", description: "Complete first level", unlocked: true),
        Achievement(id: "master", title: "Element Master", description: "Discover all recipes", unlocked: false)
    ]
    
    var body: some View {
        ZStack {
            Color.paLabTable
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Title
                    Text("Settings")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.paIgnis)
                        .padding(.top, 40)
                    
                    // Sound settings
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Audio")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Toggle("Sound Effects", isOn: $soundEnabled)
                            .tint(.paAqua)
                            .foregroundColor(.white)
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
                    
                    // Achievements
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Achievements")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        ForEach(achievements) { achievement in
                            AchievementRowView(achievement: achievement)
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
                    
                    // Legal & Rate section
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Legal & Support")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        SettingsButtonRow(
                            title: "Rate Us",
                            icon: "star.fill",
                            color: .paIgnis
                        ) {
                            rateApp()
                        }
                        
                        SettingsButtonRow(
                            title: "Privacy Policy",
                            icon: "lock.shield.fill",
                            color: .paAqua
                        ) {
                            openPrivacyPolicy()
                        }
                        
                        SettingsButtonRow(
                            title: "Terms of Service",
                            icon: "doc.text.fill",
                            color: .paAqua
                        ) {
                            openTerms()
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
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // Rate app function
    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
    
    // Open privacy policy
    private func openPrivacyPolicy() {
        if let url = URL(string: "https://www.termsfeed.com/live/0a6c2583-fe1d-4bcc-b71f-2abc3634d1ca") {
            UIApplication.shared.open(url)
        }
    }
    
    // Open terms of service
    private func openTerms() {
        if let url = URL(string: "https://www.termsfeed.com/live/37cf4c1d-b955-4dbc-acbb-97231a35fd71") {
            UIApplication.shared.open(url)
        }
    }
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    var unlocked: Bool
}

struct AchievementRowView: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 15) {
            // Achievement icon
            Image(systemName: achievement.unlocked ? "star.fill" : "star")
                .font(.title2)
                .foregroundColor(achievement.unlocked ? .paIgnis : .gray)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text(achievement.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
        .opacity(achievement.unlocked ? 1.0 : 0.6)
    }
}

struct SettingsButtonRow: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 30)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(.vertical, 8)
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
