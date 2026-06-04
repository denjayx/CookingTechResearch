//
//  SaveRecipeTip.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import Foundation
import TipKit

struct SaveRecipeTip: Tip {
    var title: Text {
        Text("Save Recipe")
    }
    
    var message: Text? {
        Text("Tap 'Save Recipe' at the bottom of the screen to start processing the link and save it to your local cookbook.")
    }
    
    var image: Image? {
        Image(systemName: "square.and.arrow.down.on.square")
    }
}
