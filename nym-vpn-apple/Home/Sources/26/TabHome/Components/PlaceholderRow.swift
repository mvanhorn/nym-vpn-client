import SwiftUI
import Theme
import UIComponents

struct PlaceholderRow: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: NymSpacing.medium) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundStyle(Color.Nym.textSecondary)
                        .frame(width: 24)
                }
                Text(title)
                    .foregroundStyle(Color.Nym.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.Nym.textSecondary)
                    .font(.system(size: 12, weight: .semibold))
            }
            .padding(.vertical, 14)
            .padding(.horizontal, NymSpacing.large)
            .background(
                RoundedRectangle(cornerRadius: NymSpacing.large)
                    .fill(Color.Nym.surfaceElev)
            )
        }
        .buttonStyle(.plain)
    }
}
