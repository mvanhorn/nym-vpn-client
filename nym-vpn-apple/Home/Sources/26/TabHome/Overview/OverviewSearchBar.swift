import SwiftUI
import Theme
import UIComponents

struct OverviewSearchBar: View {
    let placeholder: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: NymSpacing.small) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color.Nym.textSecondary)
                Text(placeholder)
                    .foregroundStyle(Color.Nym.textSecondary)
                Spacer()
            }
            .padding(.vertical, NymSpacing.medium)
            .padding(.horizontal, NymSpacing.large)
            .background(
                Capsule()
                    .stroke(Color.Nym.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, NymSpacing.large)
    }
}
