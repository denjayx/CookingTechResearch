//
//  LiquidGlassButtonStyle.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import SwiftUI

struct LiquidGlassButtonStyle: ButtonStyle {
    var isDarkBackground: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            // Liquid glass material background
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            // Soft white/light border to catch the light and define shape
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        (isDarkBackground ? Color.white : Color.primary).opacity(0.2),
                        lineWidth: 1.2
                    )
            )
            // Shadow to float above the content
            .shadow(
                color: Color.black.opacity(0.08),
                radius: 8,
                x: 0,
                y: 4
            )
            // Micro-interaction scaling and opacity on press
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
