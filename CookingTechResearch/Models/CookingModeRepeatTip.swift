//
//  CookingModeRepeatTip.swift
//  CookingTechResearch
//
//  Tip #4: Shows on the "ulangi" repeat button.
//  Unlocks when caller donates to `prerequisite` after the user taps Prev.
//

import Foundation
import TipKit

struct CookingModeRepeatTip: Tip {
    /// Donate to this event after the user uses the Prev button (tip #3 done)
    static let prerequisite = Tips.Event(id: "cooking.tip.repeat.prerequisite")

    var rules: [Rule] {
        [#Rule(Self.prerequisite) { $0.donations.count >= 1 }]
    }

    var title: Text {
        Text("Minta instruksi diulang")
    }

    var message: Text? {
        Text("Katakan **\"Ulangi\"** dan instruksi langkah ini akan dibacakan ulang dari awal.")
    }

    var image: Image? {
        Image(systemName: "arrow.clockwise.circle.fill")
    }
}
