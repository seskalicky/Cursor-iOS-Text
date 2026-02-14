import Foundation

struct ADPResponse: Decodable {
    let players: [ADPPlayer]
}

struct ADPPlayer: Decodable {
    let name: String
    let position: String?
    let team: String?
    let adp: Double
    let stdev: Double?

    var normalizedName: String {
        name.lowercased()
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: "-", with: " ")
            .trimmingCharacters(in: .whitespaces)
    }
}
