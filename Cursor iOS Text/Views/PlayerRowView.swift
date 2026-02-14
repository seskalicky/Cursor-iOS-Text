import SwiftUI

struct PlayerRowView: View {
    let rank: Int
    let player: Player

    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.secondary)
                .frame(width: 30, alignment: .center)

            Text(player.position.rawValue)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 36, height: 24)
                .background(player.position.color)
                .clipShape(RoundedRectangle(cornerRadius: 4))

            VStack(alignment: .leading, spacing: 2) {
                Text(player.fullName)
                    .font(.body)
                    .fontWeight(.medium)
                Text(player.team)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("ADP")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(player.displayADP)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(player.adp != nil ? .primary : .secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
