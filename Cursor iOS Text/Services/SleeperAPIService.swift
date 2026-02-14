import Foundation

struct SleeperAPIService {
    private static let playersURL = "https://api.sleeper.app/v1/players/nfl"
    private static let cacheFileName = "sleeper_players_cache.json"
    private static let cacheTTL: TimeInterval = 24 * 60 * 60 // 24 hours

    nonisolated static func fetchPlayers() async throws -> [String: SleeperPlayer] {
        if let cached = loadFromCache() {
            return cached
        }

        guard let url = URL(string: playersURL) else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let players = try JSONDecoder().decode([String: SleeperPlayer].self, from: data)

        saveToCache(data)

        return players
    }

    private nonisolated static func cacheFileURL() -> URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent(cacheFileName)
    }

    private nonisolated static func loadFromCache() -> [String: SleeperPlayer]? {
        guard let fileURL = cacheFileURL(),
              FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }

        guard let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path),
              let modDate = attributes[.modificationDate] as? Date,
              Date().timeIntervalSince(modDate) < cacheTTL else {
            return nil
        }

        guard let data = try? Data(contentsOf: fileURL),
              let players = try? JSONDecoder().decode([String: SleeperPlayer].self, from: data) else {
            return nil
        }

        return players
    }

    private nonisolated static func saveToCache(_ data: Data) {
        guard let fileURL = cacheFileURL() else { return }
        try? data.write(to: fileURL)
    }
}
