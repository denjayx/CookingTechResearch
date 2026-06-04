//
//  ImportRecipeTip.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import Foundation
import TipKit

struct ImportRecipeTip: Tip {
    var title: Text {
        Text("Import From Link")
    }
    
    var message: Text? {
        Text("Tap here to paste a recipe URL and extract ingredients and step-by-step instructions automatically.")
    }
    
    var image: Image? {
        Image(systemName: "link.badge.plus")
    }
}
