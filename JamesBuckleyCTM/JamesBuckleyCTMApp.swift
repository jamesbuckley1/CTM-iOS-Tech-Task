//
//  JamesBuckleyCTMApp.swift
//  JamesBuckleyCTM
//
//  Created by James Buckley on 28/02/2026.
//

import SwiftUI
import CoreData

@main
struct JamesBuckleyCTMApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
