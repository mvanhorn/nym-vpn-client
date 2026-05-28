import SwiftUI
import Settings
import Theme
import UIComponents

struct ProfileTabView: View {
    @Bindable var viewModel: TabHomeViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: NymSpacing.large) {
                SubscriptionStatusCard(
                    planName: viewModel.profilePlanName,
                    expiresOn: viewModel.profilePlanExpiry,
                    onTapManage: { viewModel.openSubscriptionFlow() }
                )

                VStack(spacing: NymSpacing.medium) {
                    PlaceholderRow(
                        title: "Account & devices",
                        systemImage: "person.text.rectangle",
                        action: { viewModel.push(setting: .accountAndDevices) }
                    )
                    PlaceholderRow(
                        title: "Appearance",
                        systemImage: "paintpalette",
                        action: { viewModel.push(setting: .appearance) }
                    )
                    PlaceholderRow(
                        title: "Theme",
                        systemImage: "circle.lefthalf.filled",
                        action: { viewModel.push(setting: .displayTheme) }
                    )
                    PlaceholderRow(
                        title: "Logs",
                        systemImage: "doc.text",
                        action: { viewModel.push(setting: .logs) }
                    )
                    PlaceholderRow(
                        title: "Support",
                        systemImage: "questionmark.circle",
                        action: { viewModel.push(setting: .support) }
                    )
                    PlaceholderRow(
                        title: "Legal",
                        systemImage: "doc.plaintext",
                        action: { viewModel.push(setting: .legal) }
                    )
                    PlaceholderRow(
                        title: "System status",
                        systemImage: "checkmark.shield",
                        action: { viewModel.push(setting: .systemStatus) }
                    )
                }
                .padding(.horizontal, NymSpacing.large)
            }
            .padding(.vertical, NymSpacing.large)
        }
        .background(Color.Nym.surfaceBg.ignoresSafeArea())
    }
}
