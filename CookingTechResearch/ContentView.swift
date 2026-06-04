//
//  ContentView.swift
//  CookingTechResearch
//
//  Created by Deni Wijaya on 19/05/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("App Flows")) {
                    NavigationLink(destination: MainRecipeView()) {
                        Label("Main Recipe App", systemImage: "fork.knife")
                    }
                    NavigationLink(destination: OnboardingView()) {
                        Label("Onboarding View", systemImage: "sparkles")
                    }
                }
                
                Section(header: Text("Experiments")) {
                    NavigationLink(destination: ScraperExperimentView()) {
                        Label("Cookpad Importer", systemImage: "globe")
                    }
                    NavigationLink(destination: RecipeEditExperimentView()) {
                        Label("Edit Recipe (Native Simulation)", systemImage: "pencil.and.outline")
                    }
                }
            }
            .navigationTitle("Research Lab")
        }
    }
}

#Preview {
    ContentView()
}
