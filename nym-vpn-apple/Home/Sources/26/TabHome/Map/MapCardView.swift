import SwiftUI
import ConnectionTypes
import GatewayManager
import Theme
import UIComponents

struct MapCardView: View {
    let nodes: [GatewayNode]
    let onExpand: () -> Void
    let onConnect: () -> Void
    let statusTitle: String
    let statusSubtitle: String
    let primaryActionTitle: String
    let isConnected: Bool

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
                GatewayMapView(nodes: nodes, isCompact: true) { _, _, _ in }
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: NymSpacing.large))

                Button(action: onExpand) {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .foregroundStyle(Color.Nym.textPrimary)
                        .padding(8)
                        .background(
                            Circle().fill(Color.Nym.surfaceElev.opacity(0.9))
                        )
                }
                .buttonStyle(.plain)
                .padding(NymSpacing.medium)
            }

            VStack(spacing: NymSpacing.small) {
                HStack(spacing: NymSpacing.medium) {
                    ZStack {
                        Circle()
                            .fill(isConnected ? Color.Nym.brandPrimary.opacity(0.2) : Color.Nym.connectionErrorTint)
                            .frame(width: 40, height: 40)
                        Image(systemName: isConnected ? "shield.fill" : "shield.slash.fill")
                            .foregroundStyle(isConnected ? Color.Nym.brandPrimary : Color.Nym.statusError)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Text(statusTitle)
                            .foregroundStyle(Color.Nym.textPrimary)
                            .lineLimit(1)
                        Text(statusSubtitle)
                            .font(.subheadline)
                            .foregroundStyle(isConnected ? Color.Nym.brandPrimary : Color.Nym.statusError)
                            .lineLimit(1)
                    }
                    Spacer()
                }
                Button(action: onConnect) {
                    Text(primaryActionTitle)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            Capsule().fill(Color.Nym.brandPrimary)
                        )
                        .foregroundStyle(Color.Nym.brandOnPrimary)
                }
                .buttonStyle(.plain)
            }
            .padding(NymSpacing.large)
        }
        .background(
            RoundedRectangle(cornerRadius: NymSpacing.large)
                .fill(Color.Nym.surfaceElev)
        )
        .padding(.horizontal, NymSpacing.large)
    }
}
