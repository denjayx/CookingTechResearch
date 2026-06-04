//
//  RecipeStepProcessor.swift
//  CookingTechResearch
//

import Foundation
import NaturalLanguage

struct RecipeStepProcessor {
    
    /// Processes a list of scraped instructions into chunked steps.
    static func process(instructions: [ScrapedRecipe.ScrapedInstruction]) -> [ChunkedStep] {
        var chunkedSteps: [ChunkedStep] = []
        
        for (index, instruction) in instructions.enumerated() {
            let originalText = instruction.text.trimmingCharacters(in: .whitespacesAndNewlines)
            let subStepsTexts = chunk(text: originalText)
            
            // Map the text parts to SubStep structures
            let subSteps = subStepsTexts.map { text in
                ChunkedStep.SubStep(text: text, isCompleted: false)
            }
            
            let chunked = ChunkedStep(
                stepNumber: index + 1,
                originalText: originalText,
                subSteps: subSteps
            )
            chunkedSteps.append(chunked)
        }
        
        return chunkedSteps
    }
    
    /// Chunks a single instruction string into sub-step strings.
    private static func chunk(text: String) -> [String] {
        guard !text.isEmpty else { return [] }
        
        // 1. Split text into sentences using NaturalLanguage tokenizer.
        let tokenizer = NLTokenizer(unit: .sentence)
        tokenizer.string = text
        
        var sentences: [String] = []
        tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { tokenRange, _ in
            sentences.append(String(text[tokenRange]))
            return true
        }
        
        // Fallback to simple split by period if tokenizer returned empty
        if sentences.isEmpty {
            sentences = text.components(separatedBy: ".")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        }
        
        var subSteps: [String] = []
        
        // 2. For each sentence, further split by common cooking conjunctions
        for sentence in sentences {
            let cleanSentence = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
            if cleanSentence.isEmpty { continue }
            
            let splits = splitByConjunctions(cleanSentence)
            subSteps.append(contentsOf: splits)
        }
        
        // If we somehow ended up with no steps, fall back to the original text
        if subSteps.isEmpty {
            subSteps = [text]
        }
        
        return subSteps
    }
    
    /// Splits an individual sentence on common cooking transition conjunctions.
    private static func splitByConjunctions(_ text: String) -> [String] {
        var tempText = text
        let delimiter = "||SUBSTEP_SPLIT||"
        
        // Regex patterns to identify step transition points in Indonesian cooking instructions.
        // We match:
        // - Comma-preceded or standalone sequence markers like "lalu", "kemudian", "setelah itu"
        // - Semicolons
        // - Newlines
        let pattern = "(?:,\\s*|\\s+)(?:lalu|kemudian|setelah\\s+itu)\\s+|;\\s*|\\n+"
        
        if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
            let range = NSRange(tempText.startIndex..<tempText.endIndex, in: tempText)
            tempText = regex.stringByReplacingMatches(in: tempText, options: [], range: range, withTemplate: delimiter)
        }
        
        // Split by our custom delimiter
        let parts = tempText.components(separatedBy: delimiter)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        // Clean and normalize each split part
        return parts.map { part in
            var cleanPart = part
            
            // Strip trailing punctuation (like commas or periods at the end of sub-steps)
            while let last = cleanPart.last, last.isPunctuation {
                cleanPart.removeLast()
            }
            cleanPart = cleanPart.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Capitalize the first letter of each sub-step
            if let first = cleanPart.first {
                cleanPart = first.uppercased() + cleanPart.dropFirst()
            }
            
            return cleanPart
        }
    }
}
