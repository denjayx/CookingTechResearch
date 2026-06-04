//
//  RecipeDetailResultView.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import SwiftUI
import TipKit

struct RecipeDetailResultView: View {
    @Binding var path: [NavigationDestinations]
    
    // Start Cooking Tip
    private let startCookingTip = StartCookingTip()
    
    // Controls full-screen cooking mode presentation
    @State private var isCookingModePresented = false
    
    // Scraped recipe mock data
    private let recipeTitle = "Crispy Honey Garlic Chicken"
    private let recipeDescription = "Tender pan-fried chicken thighs glazed with honey garlic sauce."
    
    private let ingredients = [
        "1.5 lbs chicken thighs (boneless, skinless)",
        "2 tbsp olive oil",
        "4 cloves garlic (minced)",
        "1/3 cup honey",
        "2 tbsp soy sauce (low sodium)",
        "1 tbsp apple cider vinegar",
        "Fresh parsley & sesame seeds for garnish"
    ]
    
    private let steps = [
        "Season chicken thighs with salt and pepper on both sides.",
        "Heat olive oil in a large skillet over medium-high heat. Sear chicken for 5-6 minutes on each side until fully cooked and golden brown.",
        "Reduce heat to medium. Add minced garlic to the skillet and sauté for 30 seconds until fragrant.",
        "Whisk honey, soy sauce, and apple cider vinegar in a small bowl, then pour into the skillet over the chicken.",
        "Simmer for 3-4 minutes until sauce thickens to a glossy glaze, coating the chicken thighs completely.",
        "Plate the chicken, garnish with fresh parsley and sesame seeds, and drizzle remaining honey garlic glaze on top."
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header Banner
                VStack(alignment: .leading, spacing: 10) {
                    Text(recipeTitle)
                        .font(.system(.title, design: .rounded))
                        .fontWeight(.bold)
                    
                    Text(recipeDescription)
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 20) {
                        Label("20 mins", systemImage: "clock")
                        Label("Easy", systemImage: "hand.tap")
                        Label("4 servings", systemImage: "person.2")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fontWeight(.semibold)
                    .padding(.top, 4)
                }
                .padding(.horizontal)
                
                // Ingredients Section Card
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Image(systemName: "list.bullet.clipboard.fill")
                            .foregroundColor(.orange)
                        Text("Ingredients")
                            .font(.headline)
                        Spacer()
                    }
                    
                    Divider()
                    
                    ForEach(ingredients, id: \.self) { ingredient in
                        HStack(alignment: .top, spacing: 10) {
                            Text("•")
                                .foregroundColor(.orange)
                                .fontWeight(.bold)
                            Text(ingredient)
                                .font(.subheadline)
                        }
                    }
                }
                .padding()
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal)
                
                // Voice Structured Steps
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "mic.fill")
                            .foregroundColor(.accentColor)
                        Text("Guided Steps")
                            .font(.headline)
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    ForEach(0..<steps.count, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(alignment: .top) {
                                Text("Step \(index + 1)")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.accentColor)
                                    .clipShape(Capsule())
                                    
                                Spacer()
                                
                                // Voice controls annotation
                                taxationLabel
                            }
                            
                            Text(steps[index])
                                .font(.subheadline)
                                .foregroundColor(.primary)
                                .lineSpacing(3)
                        }
                        .padding()
                        .background(Color(uiColor: .secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .padding(.horizontal)
                    }
                }
                
                // Bottom spacing for floating action group (Start Cooking + Maybe Later)
                Spacer(minLength: 130)
            }
            .padding(.vertical)
        }
        .navigationTitle("Recipe Saved")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .background(Color(uiColor: .systemGroupedBackground))
        // Floating action group — primary CTA + subtle escape hatch
        .overlay(alignment: .bottom) {
            VStack(spacing: 12) {
                // Primary: Start Cooking
                Button(action: {
                    startCookingTip.invalidate(reason: .actionPerformed)
                    isCookingModePresented = true
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "mic.and.signal.meter.fill")
                        Text("Start Hands-Free Cooking")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                .popoverTip(startCookingTip, arrowEdge: .bottom)
                
                // Secondary: Maybe Later — subtle, non-intrusive exit
                Button(action: {
                    path.removeAll()
                }) {
                    Text("Maybe Later")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .fullScreenCover(isPresented: $isCookingModePresented) {
            CookingModeView(isPresented: $isCookingModePresented)
        }
    }
    
    // Voice controls annotation helper
    private var taxationLabel: some View {
        HStack(spacing: 4) {
            Image(systemName: "waveform")
                .font(.caption2)
            Text("Say \"Next Step\"")
                .font(.caption2)
                .fontWeight(.semibold)
        }
        .foregroundColor(.secondary)
    }
}

#Preview {
    NavigationStack {
        RecipeDetailResultView(path: .constant([]))
    }
}
