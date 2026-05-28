import SwiftUI
import Settings
import Theme
import UIComponents

struct TunnelSettingsTabView: View {
    @Bindable var viewModel: TabHomeViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: NymSpacing.medium) {
                TunnelSettingRow(
                    title: "Custom DNS",
                    systemImage: "network",
                    action: { viewModel.push(setting: .dns) }
                )
                TunnelSettingRow(
                    title: "Anti-censorship",
                    systemImage: "lock.shield",
                    action: { viewModel.push(setting: .censorship) }
                )
#if os(macOS)
                TunnelSettingRow(
                    title: "Split tunneling",
                    systemImage: "arrow.triangle.branch",
                    action: { viewModel.push(setting: .splitTunnel) }
                )
#else
                PlaceholderRow(
                    title: "Split tunneling",
                    systemImage: "arrow.triangle.branch",
                    action: { viewModel.showComingSoon() }
                )
#endif
                TunnelSettingRow(
                    title: "Mixnet tuning",
                    systemImage: "slider.horizontal.3",
                    action: { viewModel.push(setting: .mixnetTuning) }
                )
#if os(macOS)
                TunnelSettingRow(
                    title: "Proxy",
                    systemImage: "arrow.left.arrow.right",
                    action: { viewModel.push(setting: .proxy) }
                )
#else
                PlaceholderRow(
                    title: "Proxy",
                    systemImage: "arrow.left.arrow.right",
                    action: { viewModel.showComingSoon() }
                )
#endif
                PlaceholderRow(
                    title: "QUIC",
                    systemImage: "bolt.horizontal",
                    action: { viewModel.showComingSoon() }
                )
                PlaceholderRow(
                    title: "LAN bypass",
                    systemImage: "wifi",
                    action: { viewModel.showComingSoon() }
                )
            }
            .padding(NymSpacing.large)
        }
        .background(Color.Nym.surfaceBg.ignoresSafeArea())
    }
}
