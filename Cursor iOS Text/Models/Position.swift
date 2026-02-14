import SwiftUI

enum Position: String, CaseIterable, Identifiable {
    case all = "All"
    case qb = "QB"
    case rb = "RB"
    case wr = "WR"
    case te = "TE"
    case k = "K"
    case def = "DEF"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .all: return .primary
        case .qb: return .red
        case .rb: return .blue
        case .wr: return .green
        case .te: return .orange
        case .k: return .purple
        case .def: return .brown
        }
    }

    static var fantasyPositions: [Position] {
        [.qb, .rb, .wr, .te, .k, .def]
    }
}
