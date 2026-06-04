//
//  CookingTechResearchApp.swift
//  CookingTechResearch
//
//  Created by Deni Wijaya on 19/05/26.
//

import SwiftUI
import TipKit

@main
struct CookingTechResearchApp: App {
    @State private var hasCompletedOnboarding = false

    init() {
        // Reset the TipKit datastore on launch to ensure onboarding tips show on every test run
        try? Tips.resetDatastore()
        
        // Configure TipKit for the app
        try? Tips.configure([
            .displayFrequency(.immediate),
            .datastoreLocation(.applicationDefault)
        ])
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
