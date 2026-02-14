import Foundation
import Observation
import SwiftUI

@Observable
final class DraftBoardViewModel {
    var players: [Player] = []
    var filteredPlayers: [Player] = []
    var selectedPosition: Position = .all
    var searchText: String = ""
    var isLoading = false
    var errorMessage: String?

    private let persistence = PersistenceController.shared

    func loadPlayers() async {
        isLoading = true
        errorMessage = nil

        do {
            async let sleeperResult = SleeperAPIService.fetchPlayers()
            async let adpResult = ADPAPIService.fetchADP()

            let sleeperPlayers = try await sleeperResult
            let adpResponse = try await adpResult

            let adpLookup = buildADPLookup(adpResponse.players)
            let customRankings = persistence.fetchCustomRankings()

            var merged: [Player] = []
            let fantasyPositions = Set(["QB", "RB", "WR", "TE", "K", "DEF"])

            for (id, sleeper) in sleeperPlayers {
                guard sleeper.active == true,
                      let posString = sleeper.position,
                      fantasyPositions.contains(posString),
                      let position = positionFromString(posString),
                      let team = sleeper.team, !team.isEmpty else {
                    continue
                }

                let normalizedName = normalizeName(sleeper.fullName ?? "\(sleeper.firstName ?? "") \(sleeper.lastName ?? "")")
                let adpKey = "\(normalizedName)|\(posString)"
                let adp = adpLookup[adpKey]

                var player = Player(
                    id: id,
                    firstName: sleeper.firstName ?? "",
                    lastName: sleeper.lastName ?? "",
                    fullName: sleeper.fullName ?? "\(sleeper.firstName ?? "") \(sleeper.lastName ?? "")",
                    position: position,
                    team: team,
                    adp: adp
                )

                if let rank = customRankings[id] {
                    player.customRank = rank
                }

                merged.append(player)
            }

            merged.sort { $0.sortKey < $1.sortKey }
            players = merged
            applyFilters()
        } catch {
            errorMessage = "Failed to load players: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func applyFilters() {
        var result = players

        if selectedPosition != .all {
            result = result.filter { $0.position == selectedPosition }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.fullName.lowercased().contains(query) ||
                $0.team.lowercased().contains(query)
            }
        }

        filteredPlayers = result
    }

    func movePlayer(from source: IndexSet, to destination: Int) {
        filteredPlayers.move(fromOffsets: source, toOffset: destination)

        // Update custom ranks based on new order
        let rankings = filteredPlayers.enumerated().map { (index, player) in
            (playerId: player.id, rank: index + 1)
        }

        // Update in-memory players too
        for (index, player) in filteredPlayers.enumerated() {
            if let mainIndex = players.firstIndex(where: { $0.id == player.id }) {
                players[mainIndex].customRank = index + 1
            }
        }

        persistence.saveCustomRankings(rankings)
    }

    func resetRankings() {
        persistence.clearCustomRankings()
        for i in players.indices {
            players[i].customRank = nil
        }
        players.sort { $0.sortKey < $1.sortKey }
        applyFilters()
    }

    // MARK: - Private Helpers

    private func buildADPLookup(_ adpPlayers: [ADPPlayer]) -> [String: Double] {
        var lookup: [String: Double] = [:]
        for adpPlayer in adpPlayers {
            let key = "\(adpPlayer.normalizedName)|\(adpPlayer.position ?? "")"
            lookup[key] = adpPlayer.adp
        }
        return lookup
    }

    private func normalizeName(_ name: String) -> String {
        name.lowercased()
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: "-", with: " ")
            .trimmingCharacters(in: .whitespaces)
    }

    private func positionFromString(_ str: String) -> Position? {
        switch str {
        case "QB": return .qb
        case "RB": return .rb
        case "WR": return .wr
        case "TE": return .te
        case "K": return .k
        case "DEF": return .def
        default: return nil
        }
    }
}
