//
//  CookpadScraper.swift
//  CookingTechResearch
//

import Foundation
import Observation
import WebKit

@MainActor @Observable
final class CookpadScraper: NSObject {
    var state: ScrapeState = .idle
    
    // Developer POV additions: keep raw JSON and logs
    var rawJSON: String = ""
    var logs: [String] = []

    enum ScrapeState {
        case idle
        case loading
        case success(ScrapedRecipe)
        case error(String)
    }

    private var webView: WKWebView?
    private var continuation: CheckedContinuation<String, Error>?
    private var timeoutTask: Task<Void, Never>?
    private static let timeoutSeconds: UInt64 = 15

    func scrape(urlString: String) async {
        state = .loading
        rawJSON = ""
        logs = []
        log("Starting scrape for: \(urlString)")

        guard let url = URL(string: urlString),
              url.scheme == "http" || url.scheme == "https" else {
            let msg = "Invalid URL."
            log(msg)
            state = .error(msg)
            return
        }

        do {
            let jsonString = try await loadAndExtract(url: url)
            self.rawJSON = jsonString
            log("Successfully extracted raw JSON-LD.")
            
            var recipe = try await decode(json: jsonString)
            log("Successfully decoded to ScrapedRecipe model.")
            
            log("Processing and chunking recipe steps...")
            if let instructions = recipe.recipeInstructions {
                let chunked = RecipeStepProcessor.process(instructions: instructions)
                recipe.chunkedSteps = chunked
                let totalSubsteps = chunked.reduce(0) { $0 + $1.subSteps.count }
                log("Successfully chunked recipe steps into \(totalSubsteps) sub-steps.")
            } else {
                log("No instructions found to chunk.")
            }
            
            state = .success(recipe)
        } catch {
            let msg = error.localizedDescription
            log("Error occurred: \(msg)")
            state = .error(msg)
        }
    }
    
    func toggleSubStep(stepId: UUID, subStepId: UUID) {
        guard case .success(var recipe) = state,
              var chunked = recipe.chunkedSteps else { return }
        
        for i in 0..<chunked.count {
            if chunked[i].id == stepId {
                for j in 0..<chunked[i].subSteps.count {
                    if chunked[i].subSteps[j].id == subStepId {
                        chunked[i].subSteps[j].isCompleted.toggle()
                        log("Toggled sub-step: '\(chunked[i].subSteps[j].text)' to \(chunked[i].subSteps[j].isCompleted)")
                    }
                }
            }
        }
        recipe.chunkedSteps = chunked
        state = .success(recipe)
    }
    
    private func log(_ message: String) {
        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        logs.append("[\(timestamp)] \(message)")
    }

    private func loadAndExtract(url: URL) async throws -> String {
        log("Initializing offscreen WKWebView.")
        let config = WKWebViewConfiguration()
        let wv = WKWebView(frame: .zero, configuration: config)
        wv.navigationDelegate = self
        self.webView = wv

        let request = URLRequest(url: url)
        wv.load(request)
        log("Loading request...")

        let jsonString: String = try await withCheckedThrowingContinuation { cont in
            self.continuation = cont

            self.timeoutTask = Task {
                try? await Task.sleep(nanoseconds: Self.timeoutSeconds * 1_000_000_000)
                if self.continuation != nil {
                    self.continuation?.resume(throwing: NSError(domain: "Timeout", code: -1, userInfo: [NSLocalizedDescriptionKey: "Page load timed out."]))
                    self.continuation = nil
                }
            }
        }

        cleanup()
        return jsonString
    }

    private func cleanup() {
        timeoutTask?.cancel()
        timeoutTask = nil
        webView?.stopLoading()
        webView?.navigationDelegate = nil
        webView = nil
    }

    private static let extractionJS = """
    (function() {
        var scripts = document.querySelectorAll('script[type="application/ld+json"]');
        for (var i = 0; i < scripts.length; i++) {
            try {
                var data = JSON.parse(scripts[i].textContent);
                if (data['@graph']) {
                    for (var j = 0; j < data['@graph'].length; j++) {
                        if (data['@graph'][j]['@type'] === 'Recipe') {
                            return JSON.stringify(data['@graph'][j]);
                        }
                    }
                }
                if (data['@type'] === 'Recipe') {
                    return JSON.stringify(data);
                }
                if (Array.isArray(data)) {
                    for (var k = 0; k < data.length; k++) {
                        if (data[k]['@type'] === 'Recipe') {
                            return JSON.stringify(data[k]);
                        }
                    }
                }
            } catch(e) {}
        }
        return null;
    })();
    """

    private func decode(json: String) async throws -> ScrapedRecipe {
        guard let data = json.data(using: .utf8) else {
            throw NSError(domain: "Decoding", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid string encoding."])
        }

        let decoder = JSONDecoder()
        let scraped = try decoder.decode(ScrapedRecipe.self, from: data)

        guard scraped.name != nil else {
            throw NSError(domain: "Decoding", code: -1, userInfo: [NSLocalizedDescriptionKey: "No recipe name found in JSON."])
        }

        return scraped
    }
}

extension CookpadScraper: WKNavigationDelegate {
    nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Task { @MainActor in
            self.log("Page finished loading. Injecting extraction JS...")
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1s wait for dynamic content

            do {
                let result = try await webView.evaluateJavaScript(Self.extractionJS)
                if let jsonString = result as? String {
                    self.continuation?.resume(returning: jsonString)
                } else {
                    self.continuation?.resume(throwing: NSError(domain: "Extraction", code: -1, userInfo: [NSLocalizedDescriptionKey: "No JSON-LD found."]))
                }
            } catch {
                self.continuation?.resume(throwing: error)
            }
            self.continuation = nil
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        Task { @MainActor in
            self.continuation?.resume(throwing: error)
            self.continuation = nil
        }
    }

    nonisolated func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        Task { @MainActor in
            self.continuation?.resume(throwing: error)
            self.continuation = nil
        }
    }
}
