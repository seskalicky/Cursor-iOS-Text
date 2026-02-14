import Foundation

struct Player: Identifiable, Equatable {
    let id: String
    let firstName: String
    let lastName: String
    let fullName: String
    let position: Position
    let team: String
    var adp: Double?
    var customRank: Int?

    var displayADP: String {
        guard let adp else { return "—" }
        return String(format: "%.1f", adp)
    }

    var sortKey: Double {
        if let customRank {
            return Double(customRank)
        }
        return adp ?? 9999.0
    }
}

struct SleeperPlayer: Decodable {
    let playerId: String
    let firstName: String?
    let lastName: String?
    let fullName: String?
    let position: String?
    let team: String?
    let active: Bool?
    let searchFullName: String?

    enum CodingKeys: String, CodingKey {
        case playerId = "player_id"
        case firstName = "first_name"
        case lastName = "last_name"
        case fullName = "full_name"
        case position
        case team
        case active
        case searchFullName = "search_full_name"
    }
}
