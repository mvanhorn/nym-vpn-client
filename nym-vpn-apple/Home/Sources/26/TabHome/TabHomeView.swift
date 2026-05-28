import SwiftUI
import AppSettings
import ConfigurationManager
import ConnectionManager
import CredentialsManager
import ExternalLinkManager
import FeatureFlagsManager
import GatewayManager
import ImpactGenerator
import Routes
import Settings
import Theme
import UIComponents
#if os(iOS)
import PurchasesManager
#elseif os(macOS)
import GRPCManager
#endif

public struct TabHomeView: View {
    @EnvironmentObject private var appSettings: AppSettings
    @EnvironmentObject private var configurationManager: ConfigurationManager
    @EnvironmentObject private var connectionManager: ConnectionManager
    @EnvironmentObject private var credentialsManager: CredentialsManager
    @EnvironmentObject private var externalLinkManager: ExternalLinkManager
    @EnvironmentObject private var featureFlagsManager: FeatureFlagsManager
    @EnvironmentObject private var gatewayManager: GatewayManager
    @EnvironmentObject private var impactGenerator: ImpactGenerator
#if os(iOS)
    @EnvironmentObject private var purchasesManager: PurchasesManager
#elseif os(macOS)
    @EnvironmentObject private var grpcManager: GRPCManager
#endif

    @State private var viewModel: TabHomeViewModel

    public init(viewModel: TabHomeViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    public var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack(path: $viewModel.path) {
            TabView(selection: $viewModel.selectedTab) {
                OverviewTabView(viewModel: viewModel)
                    .tabItem { Label("Overview", systemImage: "globe") }
                    .tag(TabHomeTab.overview)
                TunnelSettingsTabView(viewModel: viewModel)
                    .tabItem { Label("Tunnel", systemImage: "bolt.shield") }
                    .tag(TabHomeTab.tunnel)
                ProfileTabView(viewModel: viewModel)
                    .tabItem { Label("Profile", systemImage: "person.circle") }
                    .tag(TabHomeTab.profile)
            }
            .tint(Color.Nym.brandPrimary)
            .navigationDestination(for: HomeLink.self) { link in
                homeLinkDestination(link: link, path: $viewModel.path)
            }
            .navigationDestination(for: TabHomeLink.self) { link in
                tabLinkDestination(link: link)
            }
#if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
#endif
        }
        .nymSnackbar(manager: viewModel.snackbarManager)
    }
}

private extension TabHomeView {
    @ViewBuilder
    func tabLinkDestination(link: TabHomeLink) -> some View {
        switch link {
        case .mapFull:
            MapFullView(nodes: gatewayManager.entry) { _, _, _ in }
        case .connectionDetail:
            Text("Connection details")
                .navigationTitle("Connection")
        }
    }

    @ViewBuilder
    func homeLinkDestination(link: HomeLink, path: Binding<NavigationPath>) -> some View {
        switch link {
        case .settings:
            settingsDestination(path: path)
        case .entryGateways:
            GatewaysView(
                viewModel: GatewaysViewModel(
                    type: .entry,
                    path: path,
                    appSettings: appSettings,
                    connectionManager: connectionManager,
                    gatewayManager: gatewayManager,
                    featureFlagsManager: featureFlagsManager
                )
            )
        case .exitGateways:
            GatewaysView(
                viewModel: GatewaysViewModel(
                    type: .exit,
                    path: path,
                    appSettings: appSettings,
                    connectionManager: connectionManager,
                    gatewayManager: gatewayManager,
                    featureFlagsManager: featureFlagsManager
                )
            )
        case let .gatewayDetails(gateway: gateway, hopType: hopType):
            ServerDetailsView(
                path: path,
                gateway: gateway,
                hopType: hopType,
                externalLinkManager: externalLinkManager
            )
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    func settingsDestination(path: Binding<NavigationPath>) -> some View {
#if os(iOS)
        SettingsView(
            viewModel: SettingsViewModel(
                path: path,
                appSettings: appSettings,
                configurationManager: configurationManager,
                connectionManager: connectionManager,
                credentialsManager: credentialsManager,
                externalLinkManager: externalLinkManager,
                featureFlagsManager: featureFlagsManager,
                impactGenerator: impactGenerator,
                purchasesManager: purchasesManager
            )
        )
#elseif os(macOS)
        SettingsView(
            viewModel: SettingsViewModel(
                isServing: $grpcManager.isServing,
                path: path,
                appSettings: appSettings,
                configurationManager: configurationManager,
                connectionManager: connectionManager,
                credentialsManager: credentialsManager,
                externalLinkManager: externalLinkManager,
                featureFlagsManager: featureFlagsManager,
                impactGenerator: impactGenerator
            )
        )
#endif
    }
}
