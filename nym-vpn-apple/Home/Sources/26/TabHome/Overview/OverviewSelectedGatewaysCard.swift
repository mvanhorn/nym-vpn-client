import SwiftUI
import Theme
import UIComponents

struct OverviewSelectedGatewaysCard: View {
    let entryTitle: String
    let entrySubtitle: String
    let exitTitle: String?
    let exitSubtitle: String?
    let onTapEntry: () -> Void
    let onTapExit: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            row(
                label: "Entry",
                title: entryTitle,
                subtitle: entrySubtitle,
                action: onTapEntry
            )
            if let exitTitle, let exitSubtitle {
                Divider()
                    .background(Color.Nym.border)
                row(
                    label: "Exit",
                    title: exitTitle,
                    subtitle: exitSubtitle,
                    action: onTapExit
                )
            }
        }
        .background(
            RoundedRectangle(cornerRadius: NymSpacing.large)
                .fill(Color.Nym.surfaceElev)
        )
        .padding(.horizontal, NymSpacing.large)
    }

    private func row(
        label: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: NymSpacing.medium) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(Color.Nym.textSecondary)
                    Text(title)
                        .foregroundStyle(Color.Nym.textPrimary)
                        .lineLimit(1)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Color.Nym.textSecondary)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.Nym.textSecondary)
                    .font(.system(size: 12, weight: .semibold))
            }
            .padding(NymSpacing.large)
        }
        .buttonStyle(.plain)
    }
}
