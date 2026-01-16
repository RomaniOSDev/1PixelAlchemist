//
//  ElementDescriptionView.swift
//  1PixelAlchemist
//
//  Element description card for encyclopedia
//

import SwiftUI

struct ElementDescriptionView: View {
    let element: Element
    
    var body: some View {
        HStack(spacing: 15) {
            // Element icon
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
            
            VStack(alignment: .leading, spacing: 4) {
                Text(element.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(element.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.paLabTable.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.paAqua.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

#Preview {
    ZStack {
        Color.paLabTable.ignoresSafeArea()
        ElementDescriptionView(element: .aqua)
    }
}
