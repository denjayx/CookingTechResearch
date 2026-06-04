//
//  RecipeInputTip.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import Foundation
import TipKit

struct RecipeInputTip: Tip {
    var title: Text {
        Text("Paste Recipe Link")
    }
    
    var message: Text? {
        Text("Paste a Cookpad link here. For this onboarding demo, we recommend sticking with the prefilled recipe link to see how it works!")
    }
    
    var image: Image? {
        Image(systemName: "pencil.and.outline")
    }
}
