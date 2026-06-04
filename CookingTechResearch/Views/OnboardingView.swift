//
//  OnboardingView.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import SwiftUI
import TipKit

struct OnboardingView: View {
    // Callback when onboarding is completed
    var onComplete: (() -> Void)? = nil
    
    // Instantiate the TipKit tip
    private let voiceTip = OnboardingTip()
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Spacer()
                
                // Brutally native icon design with micro-animation
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color.accentColor.opacity(0.12))
                            .frame(width: 140, height: 140)
                        
                        Image(systemName: "waveform.and.mic")
                            .font(.system(size: 64))
                            .foregroundStyle(Color.accentColor)
                            // Native iOS 17 micro-animation
                            .symbolEffect(.bounce, options: .repeating)
                    }
                    .padding(.bottom, 12)
                    
                    // Verbatim Copywriting: Title
                    Text("Cook Hands-Free")
                        .font(.system(.largeTitle, design: .rounded))
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    // Verbatim Copywriting: Description
                    Text("We'll guide you step by step using just your voice. Keep your screen clean and focus on the food.")
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 32)
                }
                
                Spacer()
                
                // Features summary to match Apple's native style sheets
                VStack(spacing: 20) {
                    FeatureRowView(
                        iconName: "mic.fill",
                        iconColor: .orange,
                        title: "Voice Navigation",
                        description: "Control cooking steps without touching your screen."
                    )
                    
                    FeatureRowView(
                        iconName: "hand.raised.fill",
                        iconColor: .blue,
                        title: "Mess-Free Experience",
                        description: "No grease, dough, or wet fingers on your device."
                    )
                }
                .padding(.horizontal, 36)
                
                Spacer()
                
                // CTA Button with Popover TipKit
                Button(action: {
                    print("Give it a try tapped")
                    if let onComplete = onComplete {
                        onComplete()
                    } else {
                        dismiss()
                    }
                }) {
                    Text("Give it a try")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
                // Attach the TipKit popover to the CTA
                .popoverTip(voiceTip, arrowEdge: .top)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// Brutally native helper view for Apple-style feature lists
struct FeatureRowView: View {
    let iconName: String
    let iconColor: Color
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: iconName)
                .font(.title2)
                .foregroundStyle(iconColor)
                .frame(width: 32, alignment: .center)
                .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}

#Preview {
    OnboardingView(onComplete: {})
        .task {
            // Configure TipKit for preview testing
            try? Tips.resetDatastore()
            try? Tips.configure([
                .displayFrequency(.immediate),
                .datastoreLocation(.applicationDefault)
            ])
        }
}
