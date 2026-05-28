import SwiftUI
import Theme
import UIComponents

struct OverviewSnackbarStrip: View {
    enum Slot: Equatable {
        case subscriptionCta
        case signInCta
        case hidden
    }

    let slot: Slot
    let onTapSubscribe: () -> Void
    let onTapSignIn: () -> Void

    var body: some View {
        switch slot {
        case .subscriptionCta:
            ctaCard(
                iconSystem: "shield.lefthalf.filled",
                title: "Get a subscription",
                subtitle: "Choose your plan",
                action: onTapSubscribe
            )
        case .signInCta:
            ctaCard(
                iconSystem: "person.crop.circle",
                title: "Sign in",
                subtitle: "Connect your account",
                action: onTapSignIn
            )
        case .hidden:
            EmptyView()
        }
    }

    private func ctaCard(
        iconSystem: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: NymSpacing.medium) {
                ZStack {
                    RoundedRectangle(cornerRadius: NymSpacing.medium)
                        .fill(Color.Nym.brandPrimary)
                        .frame(width: 44, height: 44)
                    Image(systemName: iconSystem)
                        .foregroundStyle(Color.Nym.brandOnPrimary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .foregroundStyle(Color.Nym.textPrimary)
                    Text(subtitle)
                        .foregroundStyle(Color.Nym.brandPrimary)
                        .font(.subheadline)
                }
                Spacer()
            }
            .padding(NymSpacing.medium)
            .background(
                RoundedRectangle(cornerRadius: NymSpacing.large)
                    .fill(Color.Nym.surfaceElev)
            )
            .padding(.horizontal, NymSpacing.large)
        }
        .buttonStyle(.plain)
    }
}
