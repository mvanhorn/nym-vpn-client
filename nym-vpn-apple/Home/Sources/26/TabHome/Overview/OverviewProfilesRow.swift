import SwiftUI
import Theme
import UIComponents

struct OverviewProfilesRow: View {
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: NymSpacing.small) {
            SectionHeader(title: "Profiles", trailing: nil)
            HStack(spacing: NymSpacing.medium) {
                chip(systemImage: "shuffle", title: "Random")
                chip(systemImage: "shield.lefthalf.filled", title: "Anti-censorship")
                chip(systemImage: "bolt.fill", title: "Best")
            }
            .padding(.horizontal, NymSpacing.large)
        }
    }

    private func chip(systemImage: String, title: String) -> some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                Image(systemName: systemImage)
                    .foregroundStyle(Color.Nym.brandPrimary)
                    .frame(height: 24)
                Text(title)
                    .foregroundStyle(Color.Nym.textPrimary)
                    .lineLimit(1)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: NymSpacing.large)
                    .fill(Color.Nym.surfaceElev)
            )
        }
        .buttonStyle(.plain)
    }
}
