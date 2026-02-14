import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Cursor_iOS_Text")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func saveCustomRankings(_ rankings: [(playerId: String, rank: Int)]) {
        let context = container.viewContext
        for entry in rankings {
            let ranking = PlayerRanking(context: context)
            ranking.playerId = entry.playerId
            ranking.customRank = Int32(entry.rank)
            ranking.lastUpdated = Date()
        }
        do {
            try context.save()
        } catch {
            let nsError = error as NSError
            print("Failed to save rankings: \(nsError), \(nsError.userInfo)")
        }
    }

    func fetchCustomRankings() -> [String: Int] {
        let context = container.viewContext
        let request = NSFetchRequest<PlayerRanking>(entityName: "PlayerRanking")
        do {
            let results = try context.fetch(request)
            var map: [String: Int] = [:]
            for ranking in results {
                if let playerId = ranking.playerId {
                    map[playerId] = Int(ranking.customRank)
                }
            }
            return map
        } catch {
            print("Failed to fetch rankings: \(error)")
            return [:]
        }
    }

    func clearCustomRankings() {
        let context = container.viewContext
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "PlayerRanking")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        do {
            try context.execute(deleteRequest)
            try context.save()
        } catch {
            print("Failed to clear rankings: \(error)")
        }
    }
}
