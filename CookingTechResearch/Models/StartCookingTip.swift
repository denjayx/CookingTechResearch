//
//  StartCookingTip.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import Foundation
import TipKit

struct StartCookingTip: Tip {
    var title: Text {
        Text("Start Cooking Hands-Free")
    }
    
    var message: Text? {
        Text("Tap 'Start Hands-Free Cooking' to launch the guided voice mode, letting you cook without touching your screen.")
    }
    
    var image: Image? {
        Image(systemName: "hand.raised.fill")
    }
}
