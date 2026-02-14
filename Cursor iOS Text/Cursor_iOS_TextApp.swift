import SwiftUI
import CoreData

@main
struct Cursor_iOS_TextApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            DraftBoardView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
