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
                Section(header: Text("Experiments")) {
                    NavigationLink(destination: ScraperExperimentView()) {
                        Label("Cookpad Importer", systemImage: "globe")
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
