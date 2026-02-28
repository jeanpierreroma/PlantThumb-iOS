//
//  PlantThumbApp.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import SwiftUI
import SwiftData

@main
struct PlantThumbApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [VegetableRecord.self, PestRecord.self])
    }
}
