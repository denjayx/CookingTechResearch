//
//  RecipeProcessingView.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import SwiftUI

struct RecipeProcessingView: View {
    @Binding var path: [NavigationDestinations]
    
    @State private var currentStageIndex = 0
    
    // Scraper processing stages
    private let stages = [
        "Fetching website markup...",
        "Extracting schema.org metadata...",
        "Isolating ingredient measurements...",
        "Formatting instruction paragraphs...",
        "Generating voice control keywords...",
        "Structuring cooking navigation steps..."
    ]
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Spinning Progress Circle
            ZStack {
                Circle()
                    .stroke(Color.accentColor.opacity(0.15), lineWidth: 6)
                    .frame(width: 90, height: 90)
                
                ProgressView()
                    .scaleEffect(1.8)
                    .tint(.accentColor)
            }
            
            VStack(spacing: 12) {
                Text("Processing Recipe")
                    .font(.title2)
                    .fontWeight(.bold)
                
                // Changing subtitle to simulate active scanning
                Text(stages[currentStageIndex])
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(height: 24)
                    .id(currentStageIndex) // Trigger transition animation on update
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            .padding(.horizontal, 40)
            
            Spacer()
            Spacer()
        }
        .navigationBarBackButtonHidden(true) // Prevent users from going back during transaction
        .background(Color(uiColor: .systemGroupedBackground))
        .onAppear {
            startStageTimer()
            startNavigationTimer()
        }
    }
    
    // Cycle through stage labels
    private func startStageTimer() {
        Timer.scheduledTimer(withTimeInterval: 0.55, repeats: true) { timer in
            withAnimation(.easeInOut(duration: 0.25)) {
                if currentStageIndex < stages.count - 1 {
                    currentStageIndex += 1
                } else {
                    timer.invalidate()
                }
            }
        }
    }
    
    // Route to result screen after simulation finishes
    private func startNavigationTimer() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            path.append(.recipeResult)
        }
    }
}

#Preview {
    RecipeProcessingView(path: .constant([]))
}
