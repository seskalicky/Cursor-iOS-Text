import Foundation

struct ADPAPIService {
    nonisolated static func fetchADP(
        format: String = "standard",
        teams: Int = 12,
        year: Int = 2025
    ) async throws -> ADPResponse {
        let urlString = "https://fantasyfootballcalculator.com/api/v1/adp/\(format)?teams=\(teams)&year=\(year)"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(ADPResponse.self, from: data)
        return response
    }
}
