//
//  AlchemyBookView.swift
//  1PixelAlchemist
//
//  Encyclopedia of discovered recipes
//

import SwiftUI

struct AlchemyBookView: View {
    @StateObject private var elementDatabase = ElementDatabase.shared
    
    var body: some View {
        ZStack {
            Color.paLabTable
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Title
                    Text("Alchemy Book")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.paIgnis)
                        .padding(.top, 40)
                    
                    // Recipe list
                    VStack(spacing: 20) {
                        ForEach(elementDatabase.allRecipes) { recipe in
                            RecipeCardView(recipe: recipe)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                    
                    // Element descriptions section
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Elements")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.paIgnis)
                            .padding(.horizontal, 20)
                        
                        ForEach(elementDatabase.allElements, id: \.id) { element in
                            // Show basic elements or discovered elements
                            if element.level == 0 || elementDatabase.discoveredRecipes.contains(where: { recipeId in
                                elementDatabase.allRecipes.contains(where: { recipe in
                                    recipe.element1 == element.id || recipe.element2 == element.id || recipe.result == element.id
                                })
                            }) {
                                ElementDescriptionView(element: element)
                                    .padding(.horizontal, 20)
                            }
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct RecipeCardView: View {
    let recipe: Recipe
    
    var body: some View {
        HStack(spacing: 20) {
            // Element 1
            if let elem1 = recipe.element1Ref {
                ElementIconView(element: elem1)
            }
            
            // Plus sign
            Text("+")
                .font(.title2)
                .foregroundColor(.white.opacity(0.7))
            
            // Element 2
            if let elem2 = recipe.element2Ref {
                ElementIconView(element: elem2)
            }
            
            // Arrow
            Image(systemName: "arrow.right")
                .font(.title3)
                .foregroundColor(.paIgnis)
            
            // Result
            if let result = recipe.resultRef {
                ElementIconView(element: result)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(recipe.discovered ? Color.paLabTable.opacity(0.6) : Color.gray.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(recipe.discovered ? Color.paAqua : Color.gray.opacity(0.3), lineWidth: 1)
                )
        )
        .opacity(recipe.discovered ? 1.0 : 0.5)
    }
}

struct ElementIconView: View {
    let element: Element
    
    var body: some View {
        VStack(spacing: 4) {
            Circle()
                .fill(element.color.uiColor)
                .frame(width: 50, height: 50)
                .overlay(
                    Group {
                        if let emoji = element.emoji {
                            Text(emoji)
                                .font(.title3)
                        }
                    }
                )
            
            Text(element.name)
                .font(.caption)
                .foregroundColor(.white)
        }
    }
}

#Preview {
    NavigationStack {
        AlchemyBookView()
    }
}
