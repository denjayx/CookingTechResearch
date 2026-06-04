//
//  CookingModeMuteTip.swift
//  CookingTechResearch
//
//  Tip #5 (Final): Shows on the mute button.
//  Unlocks when caller donates to `prerequisite` after the user taps Ulangi.
//

import Foundation
import TipKit

struct CookingModeMuteTip: Tip {
    /// Donate to this event after the user uses the Repeat button (tip #4 done)
    static let prerequisite = Tips.Event(id: "cooking.tip.mute.prerequisite")

    var rules: [Rule] {
        [#Rule(Self.prerequisite) { $0.donations.count >= 1 }]
    }

    var title: Text {
        Text("Bisukan panduan suara")
    }

    var message: Text? {
        Text("Tap tombol ini untuk matikan suara instruksi. Kontrol suara kamu tetap aktif dan mendengarkan.")
    }

    var image: Image? {
        Image(systemName: "speaker.slash.circle.fill")
    }
}
