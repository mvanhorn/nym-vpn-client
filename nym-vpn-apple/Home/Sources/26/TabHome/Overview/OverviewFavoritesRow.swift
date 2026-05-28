import SwiftUI
import Theme
import UIComponents

struct OverviewFavoritesRow: View {
    let onTapAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: NymSpacing.small) {
            SectionHeader(title: "Favorites", trailing: nil)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: NymSpacing.medium) {
                    Button(action: onTapAdd) {
                        VStack(spacing: 6) {
                            Image(systemName: "plus")
                                .foregroundStyle(Color.Nym.brandPrimary)
                            Text("Add a favorite")
                                .foregroundStyle(Color.Nym.textPrimary)
                        }
                        .frame(width: 140, height: 80)
                        .background(
                            RoundedRectangle(cornerRadius: NymSpacing.large)
                                .stroke(Color.Nym.border, style: StrokeStyle(lineWidth: 1, dash: [4]))
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, NymSpacing.large)
            }
        }
    }
}
