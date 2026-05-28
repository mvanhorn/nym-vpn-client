import SwiftUI
import Theme
import UIComponents

struct OverviewConnectionStrip: View {
    let connectedDate: Date?
    let statusTitle: String
    let isConnected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: NymSpacing.medium) {
                ZStack {
                    Circle()
                        .fill(isConnected ? Color.Nym.brandPrimary.opacity(0.2) : Color.Nym.surfaceSunken)
                        .frame(width: 44, height: 44)
                    Image(systemName: isConnected ? "lock.shield.fill" : "lock.shield")
                        .foregroundStyle(isConnected ? Color.Nym.brandPrimary : Color.Nym.textSecondary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(statusTitle)
                        .foregroundStyle(Color.Nym.textPrimary)
                        .lineLimit(1)
                    if let connectedDate {
                        TimelineView(.periodic(from: connectedDate, by: 1)) { _ in
                            Text(elapsed(from: connectedDate))
                                .foregroundStyle(Color.Nym.textSecondary)
                                .font(.subheadline)
                        }
                    } else {
                        Text("00:00:00")
                            .foregroundStyle(Color.Nym.textSecondary)
                            .font(.subheadline)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.Nym.textSecondary)
                    .font(.system(size: 12, weight: .semibold))
            }
            .padding(NymSpacing.large)
            .background(
                RoundedRectangle(cornerRadius: NymSpacing.large)
                    .fill(Color.Nym.surfaceElev)
            )
            .padding(.horizontal, NymSpacing.large)
        }
        .buttonStyle(.plain)
    }

    private func elapsed(from start: Date) -> String {
        let interval = max(0, Int(Date().timeIntervalSince(start)))
        let h = interval / 3600
        let m = (interval % 3600) / 60
        let s = interval % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}
