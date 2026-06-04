//
//  RecipeImportPreviewView.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import SwiftUI
import WebKit
import TipKit

// A native SwiftUI wrapper for WKWebView to display the actual recipe website
struct WebView: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.allowsBackForwardNavigationGestures = true
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        uiView.load(request)
    }
}

struct RecipeImportPreviewView: View {
    let url: String
    @Binding var path: [NavigationDestinations]
    
    // Save Recipe Tip
    private let saveTip = SaveRecipeTip()
    
    // Safely parse and sanitize URL
    private var cleanURL: URL? {
        var urlString = url.trimmingCharacters(in: .whitespacesAndNewlines)
        if urlString.isEmpty {
            return URL(string: "https://cookpad.com/us")
        }
        if !urlString.lowercased().hasPrefix("http://") && !urlString.lowercased().hasPrefix("https://") {
            urlString = "https://" + urlString
        }
        return URL(string: urlString)
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            if let validURL = cleanURL {
                WebView(url: validURL)
                    .edgesIgnoringSafeArea(.bottom)
            } else {
                ContentUnavailableView(
                    "Invalid URL",
                    systemImage: "link",
                    description: Text("The recipe URL could not be opened.")
                )
            }
            
            // Floating "Save Recipe" CTA button
            Button(action: {
                // Invalidate tip on action
                saveTip.invalidate(reason: .actionPerformed)
                // Navigate to processing view
                path.append(.processing)
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.down.fill")
                    Text("Save Recipe")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .popoverTip(saveTip, arrowEdge: .bottom)
        }
        .navigationTitle("Link Preview")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        RecipeImportPreviewView(url: "https://cookpad.com/us", path: .constant([]))
    }
}

