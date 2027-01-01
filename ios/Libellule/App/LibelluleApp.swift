//
//  LibelluleApp.swift
//  Libellule
//
//  Created by Jules on 17/07/2026.
//

import SwiftUI
import SwiftData

@main
struct LibelluleApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(Store.container)
    }
}
