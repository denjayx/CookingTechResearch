//
//  CookingModeNextTip.swift
//  CookingTechResearch
//
//  Tip #2: Shows on the → Next button.
//  Unlocks when caller donates to `prerequisite` after listening tip is dismissed.
//

import Foundation
import TipKit

struct CookingModeNextTip: Tip {
    /// Donate to this event after the listening intro tip is dismissed
    static let prerequisite = Tips.Event(id: "cooking.tip.next.prerequisite")

    var rules: [Rule] {
        [#Rule(Self.prerequisite) { $0.donations.count >= 1 }]
    }

    var title: Text {
        Text("Lanjut ke langkah berikutnya")
    }

    var message: Text? {
        Text("Katakan **\"Next\"** atau **\"Lanjut\"** — langkah berikutnya muncul otomatis tanpa menyentuh layar.")
    }

    var image: Image? {
        Image(systemName: "arrow.right.circle.fill")
    }
}
