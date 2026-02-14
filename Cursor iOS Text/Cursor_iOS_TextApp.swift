//
//  Cursor_iOS_TextApp.swift
//  Cursor iOS Text
//
//  Created by Simon Skalicky on 15/2/2026.
//

import SwiftUI
import CoreData

@main
struct Cursor_iOS_TextApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
