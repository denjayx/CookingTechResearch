//
//  CookingModePrevTip.swift
//  CookingTechResearch
//
//  Tip #3: Shows on the ← Prev button.
//  Unlocks when caller donates to `prerequisite` after the user taps Next.
//

import Foundation
import TipKit

struct CookingModePrevTip: Tip {
    /// Donate to this event after the user uses the Next button (tip #2 done)
    static let prerequisite = Tips.Event(id: "cooking.tip.prev.prerequisite")

    var rules: [Rule] {
        [#Rule(Self.prerequisite) { $0.donations.count >= 1 }]
    }

    var title: Text {
        Text("Kembali ke langkah sebelumnya")
    }

    var message: Text? {
        Text("Katakan **\"Back\"** atau **\"Kembali\"** untuk mundur ke langkah yang sudah kamu lewati.")
    }

    var image: Image? {
        Image(systemName: "arrow.left.circle.fill")
    }
}
