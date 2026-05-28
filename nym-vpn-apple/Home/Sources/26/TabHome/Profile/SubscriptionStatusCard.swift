import SwiftUI
import Theme
import UIComponents

struct SubscriptionStatusCard: View {
    let planName: String
    let expiresOn: String?
    let onTapManage: () -> Void

    var body: some View {
        VStack(spacing: NymSpacing.medium) {
            HStack(spacing: NymSpacing.medium) {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(Color.Nym.brandPrimary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(planName)
                        .foregroundStyle(Color.Nym.textPrimary)
                    if let expiresOn {
                        Text("Expires \(expiresOn)")
                            .font(.subheadline)
                            .foregroundStyle(Color.Nym.textSecondary)
                    }
                }
                Spacer()
            }
            Button(action: onTapManage) {
                Text("Manage subscription")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, NymSpacing.medium)
                    .background(
                        Capsule().fill(Color.Nym.brandPrimary)
                    )
                    .foregroundStyle(Color.Nym.brandOnPrimary)
            }
            .buttonStyle(.plain)
        }
        .padding(NymSpacing.large)
        .background(
            RoundedRectangle(cornerRadius: NymSpacing.large)
                .fill(Color.Nym.surfaceElev)
        )
        .padding(.horizontal, NymSpacing.large)
    }
}
