//
//  CookingModeView.swift
//  CookingTechResearch
//
//  Immersive, distraction-free cooking mode.
//
//  Sequential TipKit flow (each tip unlocks the next via Tips.Event donations):
//
//    #1 Listening intro  → arrowEdge: .bottom (tip appears ABOVE the listening indicator)
//    #2 Next →           → arrowEdge: .bottom (tip appears ABOVE the next button)
//    #3 ← Prev           → arrowEdge: .bottom (tip appears ABOVE the prev button)
//    #4 Ulangi           → arrowEdge: .bottom (tip appears ABOVE the repeat button)
//    #5 Mute             → arrowEdge: .top    (tip appears BELOW the mute button, it's at the top)
//
//  Top-bar elements (X close, lihat bahan) do not have tips.
//

import SwiftUI
import TipKit

struct CookingModeView: View {
    @Binding var isPresented: Bool

    // MARK: - Mock Recipe Steps
    private let steps = [
        "Season chicken thighs with salt and pepper on both sides.",
        "Heat olive oil in a large skillet over medium-high heat. Sear chicken for 5–6 minutes on each side until golden brown.",
        "Reduce heat to medium. Add minced garlic and sauté for 30 seconds until fragrant.",
        "Whisk honey, soy sauce, and apple cider vinegar, then pour over the chicken.",
        "Simmer for 3–4 minutes until sauce thickens to a glossy glaze.",
        "Plate, garnish with fresh parsley and sesame seeds, and serve immediately."
    ]

    // MARK: - View State
    @State private var currentStep = 0
    @State private var isMuted = false
    @State private var showIngredients = false

    // MARK: - Sequential TipKit Tips
    private let listeningTip = CookingModeListeningTip()
    private let nextTip      = CookingModeNextTip()
    private let prevTip      = CookingModePrevTip()
    private let repeatTip    = CookingModeRepeatTip()
    private let muteTip      = CookingModeMuteTip()

    var body: some View {
        ZStack {
            Color(uiColor: .systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Top Bar ──────────────────────────────────────────────
                HStack {
                    // Close — no tip (too early in the flow)
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .frame(width: 44, height: 44)
                            .background(Color(uiColor: .secondarySystemBackground))
                            .clipShape(Circle())
                    }

                    Spacer()

                    // Step counter + view ingredients
                    VStack(spacing: 2) {
                        Text("Step \(currentStep + 1)")
                            .font(.headline)
                            .fontWeight(.bold)

                        Button(action: { showIngredients = true }) {
                            Label("lihat bahan", systemImage: "list.bullet")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer()

                    // Mute — Tip #5: appears BELOW (arrowEdge: .top) because button is at top
                    Button(action: {
                        isMuted.toggle()
                        muteTip.invalidate(reason: .actionPerformed)
                    }) {
                        Image(systemName: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(isMuted ? .red : .secondary)
                            .frame(width: 44, height: 44)
                            .background(Color(uiColor: .secondarySystemBackground))
                            .clipShape(Circle())
                    }
                    .popoverTip(muteTip, arrowEdge: .top)   // tip drops BELOW the mute button
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                Spacer()

                // ── Instruction Area ─────────────────────────────────────
                VStack(spacing: 20) {
                    Text(steps[currentStep])
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 36)
                        .id(currentStep)
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentStep)

                    // Repeat / Ulangi — Tip #4: appears ABOVE (arrowEdge: .bottom)
                    Button(action: {
                        print("Repeating step \(currentStep + 1)")
                        // Unlock mute tip after user tries repeat
                        Task { await CookingModeMuteTip.prerequisite.donate() }
                        repeatTip.invalidate(reason: .actionPerformed)
                    }) {
                        Label("ulangi", systemImage: "arrow.clockwise")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .popoverTip(repeatTip, arrowEdge: .bottom)  // tip floats ABOVE the button
                }

                Spacer()

                // ── Listening Indicator — Tip #1: appears ABOVE (arrowEdge: .bottom) ──
                HStack(spacing: 8) {
                    Image(systemName: "mic.fill")
                        .foregroundStyle(.secondary)
                    Text("mendengarkan...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .popoverTip(listeningTip, arrowEdge: .bottom)  // tip floats ABOVE the indicator
                .padding(.bottom, 32)

                // ── Bottom Navigation ─────────────────────────────────────
                HStack {

                    // ← Prev — Tip #3: appears ABOVE (arrowEdge: .bottom)
                    Button(action: {
                        guard currentStep > 0 else { return }
                        withAnimation { currentStep -= 1 }
                        // Unlock repeat tip after user tries prev
                        Task { await CookingModeRepeatTip.prerequisite.donate() }
                        prevTip.invalidate(reason: .actionPerformed)
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(currentStep > 0 ? .primary : Color(uiColor: .tertiaryLabel))
                            .frame(width: 52, height: 52)
                            .background(Color(uiColor: .secondarySystemBackground))
                            .clipShape(Circle())
                    }
                    .disabled(currentStep == 0)
                    .popoverTip(prevTip, arrowEdge: .bottom)    // tip floats ABOVE the button

                    Spacer()

                    // Dot pagination
                    HStack(spacing: 7) {
                        ForEach(0..<steps.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentStep
                                      ? Color.primary
                                      : Color(uiColor: .tertiaryLabel))
                                .frame(width: index == currentStep ? 8 : 6,
                                       height: index == currentStep ? 8 : 6)
                                .animation(.spring(response: 0.3), value: currentStep)
                        }
                    }

                    Spacer()

                    // → Next — Tip #2: appears ABOVE (arrowEdge: .bottom)
                    Button(action: {
                        guard currentStep < steps.count - 1 else { return }
                        withAnimation { currentStep += 1 }
                        // Unlock prev tip after user tries next
                        Task { await CookingModePrevTip.prerequisite.donate() }
                        nextTip.invalidate(reason: .actionPerformed)
                    }) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(currentStep < steps.count - 1
                                             ? .primary
                                             : Color(uiColor: .tertiaryLabel))
                            .frame(width: 52, height: 52)
                            .background(Color(uiColor: .secondarySystemBackground))
                            .clipShape(Circle())
                    }
                    .disabled(currentStep == steps.count - 1)
                    .popoverTip(nextTip, arrowEdge: .bottom)    // tip floats ABOVE the button
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        // Monitor listening tip dismissal → donate to unlock tip #2
        .task {
            for await status in listeningTip.statusUpdates {
                if case .invalidated = status {
                    await CookingModeNextTip.prerequisite.donate()
                }
            }
        }
        // Ingredients quick-reference sheet
        .sheet(isPresented: $showIngredients) {
            IngredientsSheetView()
        }
    }
}

// MARK: - Ingredients Sheet
private struct IngredientsSheetView: View {
    @Environment(\.dismiss) private var dismiss

    private let ingredients = [
        "1.5 lbs chicken thighs (boneless, skinless)",
        "2 tbsp olive oil",
        "4 cloves garlic (minced)",
        "1/3 cup honey",
        "2 tbsp soy sauce (low sodium)",
        "1 tbsp apple cider vinegar",
        "Fresh parsley & sesame seeds for garnish"
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(ingredients, id: \.self) { ingredient in
                    HStack(alignment: .top, spacing: 10) {
                        Text("•")
                            .foregroundStyle(.orange)
                            .fontWeight(.bold)
                        Text(ingredient)
                            .font(.subheadline)
                    }
                }
            }
            .navigationTitle("Bahan-Bahan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Tutup") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    CookingModeView(isPresented: .constant(true))
        .task {
            try? Tips.resetDatastore()
            try? Tips.configure([
                .displayFrequency(.immediate),
                .datastoreLocation(.applicationDefault)
            ])
        }
}
