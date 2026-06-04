//
//  MainRecipeView.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import SwiftUI
import TipKit

enum NavigationDestinations: Hashable {
    case importPreview(url: String)
    case processing
    case recipeResult
}

struct MainRecipeView: View {
    @State private var searchText = ""
    @State private var showImportAlert = false
    @State private var recipeURLText = ""
    
    // State to restrict dashboard interaction during onboarding
    @State private var isOnboardingActive = true
    
    // Path for modern navigation stack
    @State private var path: [NavigationDestinations] = []
    
    // Instantiate TipKit tip for importing recipes
    private let importTip = ImportRecipeTip()
    
    // Instantiate TipKit tip for input field
    private let inputTip = RecipeInputTip()
    
    // Dummy recipe database
    private let dummyRecipes = [
        DummyRecipe(
            name: "Creamy Tuscan Garlic Chicken",
            description: "Tender chicken breasts simmered in a rich garlic, spinach, and sun-dried tomato cream sauce.",
            prepTime: "15 mins",
            cookTime: "20 mins",
            author: "Chef Giovanna",
            imageName: "cooktop.fill",
            imageColor: .orange
        ),
        DummyRecipe(
            name: "Authentic Tonkotsu Ramen",
            description: "Rich pork bone broth simmered for hours, served with fresh noodles, soft-boiled egg, and chashu.",
            prepTime: "30 mins",
            cookTime: "4 hours",
            author: "Kenji Sato",
            imageName: "bowl.fill",
            imageColor: .red
        ),
        DummyRecipe(
            name: "Fluffy Lemon Blueberry Pancakes",
            description: "Light and airy pancakes bursting with fresh blueberries and a hint of zesty lemon.",
            prepTime: "10 mins",
            cookTime: "15 mins",
            author: "Sarah Baker",
            imageName: "birthday.cake.fill",
            imageColor: .blue
        )
    ]
    
    // Filter dummy recipes based on search
    var filteredRecipes: [DummyRecipe] {
        if searchText.isEmpty {
            return dummyRecipes
        } else {
            return dummyRecipes.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        let searchBinding = Binding<String>(
            get: { self.searchText },
            set: { newValue in
                if !isOnboardingActive {
                    self.searchText = newValue
                }
            }
        )
        
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 24) {
                    
                    
                    // Quick Action Buttons
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Actions")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 4)
                        
                        HStack(spacing: 16) {
                            // Import Recipe Button (Primary Action)
                            Button(action: {
                                recipeURLText = ""
                                showImportAlert = true
                            }) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Image(systemName: "square.and.arrow.down.fill")
                                        .font(.title2)
                                        .foregroundColor(.accentColor)
                                    Text("Import Recipe")
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text("From website links")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(Color.primary.opacity(0.12), lineWidth: 1.2)
                                )
                            }
                            .popoverTip(importTip, arrowEdge: .top)
                            
                            // Write Recipe Button (Secondary Action - Locked during onboarding)
                            Button(action: {
                                print("Write recipe tapped")
                            }) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Image(systemName: "square.and.pencil")
                                        .font(.title2)
                                        .foregroundColor(isOnboardingActive ? .secondary : .accentColor)
                                    Text("Write Recipe")
                                        .font(.headline)
                                        .foregroundColor(isOnboardingActive ? .secondary : .primary)
                                    Text("Create from scratch")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(Color.primary.opacity(isOnboardingActive ? 0.05 : 0.12), lineWidth: 1.2)
                                )
                            }
                            .disabled(isOnboardingActive)
                            .opacity(isOnboardingActive ? 0.45 : 1.0)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Newest Recipes Section - Locked during onboarding
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Newest Recipes")
                            .font(.title3)
                            .fontWeight(.bold)
                            .padding(.horizontal, 4)
                        
                        if filteredRecipes.isEmpty {
                            ContentUnavailableView(
                                "No Recipes Found",
                                systemImage: "magnifyingglass",
                                description: Text("Try searching for something else.")
                            )
                            .padding(.vertical, 40)
                        } else {
                            LazyVStack(spacing: 16) {
                                ForEach(filteredRecipes) { recipe in
                                    DummyRecipeCardView(recipe: recipe)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .disabled(isOnboardingActive)
                    .opacity(isOnboardingActive ? 0.6 : 1.0)
                }
                .padding(.vertical)
            }
            .navigationTitle("Cooking Tech")
            .background(Color(uiColor: .systemGroupedBackground))
            .searchable(text: searchBinding, prompt: "Search recipes...")
            
            // Asynchronously monitor Tip status to unlock when closed via "x" button
            .task {
                // If the tip was already invalidated before this view appeared, unlock immediately
                if case .invalidated = importTip.status {
                    isOnboardingActive = false
                }
                
                for await status in importTip.statusUpdates {
                    if case .invalidated = status {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            isOnboardingActive = false
                        }
                    }
                }
            }
            
            // Custom Sheet with Link Input Dialog and Guide Tip
            .sheet(isPresented: $showImportAlert) {
                VStack(spacing: 24) {
                    HStack {
                        Text("Import Recipe")
                            .font(.title2)
                            .fontWeight(.bold)
                        Spacer()
                    }
                    
                    Text("Enter a recipe URL (e.g. Cookpad) to extract ingredients and instructions automatically.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    TextField("https://cookpad.com/us/recipes/...", text: $recipeURLText)
                        .padding()
                        .background(Color(uiColor: .secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .popoverTip(inputTip, arrowEdge: .top)
                    
                    Spacer()
                    
                    VStack(spacing: 12) {
                        Button(action: {
                            let urlToUse = recipeURLText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "https://cookpad.com/us" : recipeURLText
                            print("Importing recipe from: \(urlToUse)")
                            importTip.invalidate(reason: .actionPerformed)
                            inputTip.invalidate(reason: .actionPerformed)
                            showImportAlert = false
                            path.append(.importPreview(url: urlToUse))
                        }) {
                            Text("Import")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)
                        
                        Button(role: .cancel) {
                            showImportAlert = false
                            importTip.invalidate(reason: .actionPerformed)
                            inputTip.invalidate(reason: .actionPerformed)
                        } label: {
                            Text("Cancel")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.large)
                    }
                }
                .padding(24)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .interactiveDismissDisabled(isOnboardingActive)
            }
            .navigationDestination(for: NavigationDestinations.self) { destination in
                switch destination {
                case .importPreview(let url):
                    RecipeImportPreviewView(url: url, path: $path)
                case .processing:
                    RecipeProcessingView(path: $path)
                case .recipeResult:
                    RecipeDetailResultView(path: $path)
                }
            }
        }
    }
}

// Dummy Recipe Representation
struct DummyRecipe: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let prepTime: String
    let cookTime: String
    let author: String
    let imageName: String
    let imageColor: Color
}

// Brutally Native Recipe Card View
struct DummyRecipeCardView: View {
    let recipe: DummyRecipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(recipe.imageColor.opacity(0.12))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: recipe.imageName)
                        .font(.title2)
                        .foregroundStyle(recipe.imageColor)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipe.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    Text("By \(recipe.author)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            
            Text(recipe.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            
            Divider()
            
            HStack(spacing: 16) {
                Label(recipe.prepTime, systemImage: "clock")
                Spacer()
                Label(recipe.cookTime, systemImage: "flame")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            .fontWeight(.medium)
        }
        .padding()
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    MainRecipeView()
        .task {
            // Configure TipKit for preview testing
            try? Tips.resetDatastore()
            try? Tips.configure([
                .displayFrequency(.immediate),
                .datastoreLocation(.applicationDefault)
            ])
        }
}
