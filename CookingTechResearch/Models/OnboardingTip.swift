//
//  OnboardingTip.swift
//  CookingTechResearch
//
//  Created by Antigravity on 28/05/26.
//

import Foundation
import TipKit

struct OnboardingTip: Tip {
    var title: Text {
        Text("Try Voice Navigation")
    }
    
    var message: Text? {
        Text("Say \"Next\" or \"Go back\" to control steps hands-free while cooking.")
    }
    
    var image: Image? {
        Image(systemName: "mic.fill")
    }
}
