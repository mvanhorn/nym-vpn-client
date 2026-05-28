import Combine
import Foundation
import SwiftUI
import AppSettings
import ConnectionManager
import CredentialsManager
import GatewayManager
import ImpactGenerator
import NetworkMonitor
import Routes
import Settings
import SnackbarManager
import TunnelStatus
#if os(macOS)
import GRPCManager
#endif

@Observable
@MainActor public final class TabHomeViewModel {
    public let appSettings: AppSettings
    public let credentialsManager: CredentialsManager
    public let snackbarManager: SnackbarManager
    public let connectionStatus: ConnectionStatusViewModel
    public let oneClick: OneClickViewModel

    public var path = NavigationPath()
    public var selectedTab: TabHomeTab = .overview

    let connectionManager: ConnectionManager
    let gatewayManager: GatewayManager

    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

#if os(iOS)
    public init(
        appSettings: AppSettings,
        credentialsManager: CredentialsManager,
        connectionManager: ConnectionManager,
        gatewayManager: GatewayManager,
        snackbarManager: SnackbarManager,
        impactGenerator: ImpactGenerator,
        networkMonitor: NetworkMonitor
    ) {
        self.appSettings = appSettings
        self.credentialsManager = credentialsManager
        self.snackbarManager = snackbarManager
        self.connectionManager = connectionManager
        self.gatewayManager = gatewayManager
        self.connectionStatus = ConnectionStatusViewModel(connectionManager: connectionManager)
        self.oneClick = OneClickViewModel(
            appSettings: appSettings,
            connectionManager: connectionManager,
            credentialsManager: credentialsManager,
            gatewayManager: gatewayManager,
            snackbarManager: snackbarManager,
            impactGenerator: impactGenerator,
            networkMonitor: networkMonitor
        )
    }
#elseif os(macOS)
    public init(
        appSettings: AppSettings,
        credentialsManager: CredentialsManager,
        connectionManager: ConnectionManager,
        gatewayManager: GatewayManager,
        snackbarManager: SnackbarManager,
        impactGenerator: ImpactGenerator,
        networkMonitor: NetworkMonitor,
        grpcManager: GRPCManager
    ) {
        self.appSettings = appSettings
        self.credentialsManager = credentialsManager
        self.snackbarManager = snackbarManager
        self.connectionManager = connectionManager
        self.gatewayManager = gatewayManager
        self.connectionStatus = ConnectionStatusViewModel(connectionManager: connectionManager)
        self.oneClick = OneClickViewModel(
            appSettings: appSettings,
            connectionManager: connectionManager,
            credentialsManager: credentialsManager,
            gatewayManager: gatewayManager,
            snackbarManager: snackbarManager,
            impactGenerator: impactGenerator,
            networkMonitor: networkMonitor,
            grpcManager: grpcManager
        )
    }
#endif

    public func selectTab(_ tab: TabHomeTab) {
        guard selectedTab != tab else { return }
        selectedTab = tab
    }

    public func push(_ link: TabHomeLink) {
        path.append(link)
    }

    public func push(_ link: HomeLink) {
        path.append(link)
    }

    public func push(setting: SettingLink) {
        // Mirror AppFeatureView's pattern — SettingLink destinations live
        // under SettingsView, so push HomeLink.settings first.
        path.append(HomeLink.settings)
        path.append(setting)
    }

    public func openEntryGateways() {
        push(HomeLink.entryGateways)
    }

    public func openExitGateways() {
        push(HomeLink.exitGateways)
    }

    public func openMapFull() {
        push(TabHomeLink.mapFull)
    }

    public func openConnectionDetail() {
        push(TabHomeLink.connectionDetail)
    }

    public func openSettings() {
        push(HomeLink.settings)
    }

    public func openSubscriptionFlow() {
        path.append(HomeLink.settings)
        path.append(SettingLink.generatePassphrase(displayPurchaseView: true))
    }

    public func openSignInFlow() {
        path.append(HomeLink.settings)
        path.append(SettingLink.addCredentials(navigationSource: .settings))
    }

    public func showComingSoon() {
        snackbarManager.enqueue(SnackbarItem(style: .neutral, title: "Coming soon"))
    }

    // MARK: - Gateway info pass-through

    var entryGatewayTitle: String {
        oneClick.entrySelectionPhase.selectedInfo?.title ?? "Best available"
    }

    var entryGatewaySubtitle: String {
        oneClick.entrySelectionPhase.selectedInfo?.subtitle ?? ""
    }

    var exitGatewayTitle: String? {
        oneClick.selectionPhase.selectedInfo?.title
    }

    var exitGatewaySubtitle: String? {
        oneClick.selectionPhase.selectedInfo?.subtitle
    }

    // MARK: - Connection status pass-through

    var tunnelStatus: TunnelStatus {
        connectionManager.currentTunnelStatus
    }

    var isTunnelConnected: Bool {
        tunnelStatus == .connected
    }

    var connectionPrimaryActionTitle: String {
        switch tunnelStatus {
        case .connected:
            return "Disconnect"
        case .connecting:
            return "Disconnect"
        case .disconnecting:
            return "Cancel"
        default:
            return "Secure my connection"
        }
    }

    var connectionStatusTitle: String {
        oneClick.entrySelectionPhase.selectedInfo?.title ?? "Not selected"
    }

    var connectionStatusSubtitle: String {
        switch tunnelStatus {
        case .connected:
            return "Secured"
        case .connecting:
            return "Connecting…"
        case .disconnecting:
            return "Disconnecting…"
        default:
            return "Not secured"
        }
    }

    // MARK: - Snackbar slot

    var snackbarSlot: OverviewSnackbarStrip.Slot {
        if !appSettings.isCredentialImported { return .signInCta }
        if let summary = credentialsManager.accountSummary, !summary.isActive {
            return .subscriptionCta
        }
        if credentialsManager.accountSummary == nil {
            return .subscriptionCta
        }
        return .hidden
    }

    // MARK: - Profile pass-through

    var profilePlanName: String {
        if let summary = credentialsManager.accountSummary, summary.isActive {
            return "Active plan"
        }
        return "Free plan"
    }

    var profilePlanExpiry: String? {
        credentialsManager.accountSummary?.formattedValidUntilDate
    }
}
