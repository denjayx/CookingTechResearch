//
//  CookingModeListeningTip.swift
//  CookingTechResearch
//
//  Tip #1 (Intro): No rules — shows immediately when cooking mode opens.
//  When dismissed, the caller donates to CookingModeNextTip.prerequisite
//  to unlock tip #2.
//

import Foundation
import TipKit

struct CookingModeListeningTip: Tip {
    var title: Text {
        Text("App ini mendengarkanmu 🎙")
    }

    var message: Text? {
        Text("Kamu bisa mengontrol semua langkah memasak hanya dengan suara — tanpa menyentuh layar sama sekali.")
    }

    var image: Image? {
        Image(systemName: "waveform.and.mic")
    }
}
