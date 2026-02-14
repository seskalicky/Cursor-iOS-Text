import SwiftUI

struct PositionFilterView: View {
    @Binding var selectedPosition: Position

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Position.allCases) { position in
                    Button {
                        selectedPosition = position
                    } label: {
                        Text(position.rawValue)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(selectedPosition == position ? position.color : Color.clear)
                            .foregroundStyle(selectedPosition == position ? .white : position.color)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(position.color, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
        }
    }
}
