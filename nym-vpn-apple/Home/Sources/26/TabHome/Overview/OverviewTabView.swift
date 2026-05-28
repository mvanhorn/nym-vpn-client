import SwiftUI
import GatewayManager
import Theme
import UIComponents

struct OverviewTabView: View {
    @Bindable var viewModel: TabHomeViewModel
    @EnvironmentObject private var gatewayManager: GatewayManager

    var body: some View {
        ScrollView {
            VStack(spacing: NymSpacing.large) {
                OverviewSearchBar(
                    placeholder: "Search all locations",
                    onTap: { viewModel.openEntryGateways() }
                )

                OverviewSnackbarStrip(
                    slot: viewModel.snackbarSlot,
                    onTapSubscribe: { viewModel.openSubscriptionFlow() },
                    onTapSignIn: { viewModel.openSignInFlow() }
                )

                MapCardView(
                    nodes: gatewayManager.entry,
                    onExpand: { viewModel.openMapFull() },
                    onConnect: { viewModel.oneClick.connectButtonTapped() },
                    statusTitle: viewModel.connectionStatusTitle,
                    statusSubtitle: viewModel.connectionStatusSubtitle,
                    primaryActionTitle: viewModel.connectionPrimaryActionTitle,
                    isConnected: viewModel.isTunnelConnected
                )

                OverviewSelectedGatewaysCard(
                    entryTitle: viewModel.entryGatewayTitle,
                    entrySubtitle: viewModel.entryGatewaySubtitle,
                    exitTitle: viewModel.exitGatewayTitle,
                    exitSubtitle: viewModel.exitGatewaySubtitle,
                    onTapEntry: { viewModel.openEntryGateways() },
                    onTapExit: { viewModel.openExitGateways() }
                )

                OverviewRecentsRow(
                    items: OverviewRecentsRow.placeholderItems,
                    onTapAllLocations: { viewModel.openEntryGateways() }
                )

                OverviewFavoritesRow(
                    onTapAdd: { viewModel.showComingSoon() }
                )

                OverviewProfilesRow(
                    onTap: { viewModel.showComingSoon() }
                )

                OverviewConnectionStrip(
                    connectedDate: viewModel.connectionStatus.connectedDate,
                    statusTitle: viewModel.connectionStatusSubtitle,
                    isConnected: viewModel.isTunnelConnected,
                    onTap: { viewModel.openConnectionDetail() }
                )
                .padding(.bottom, NymSpacing.large)
            }
            .padding(.vertical, NymSpacing.large)
        }
        .background(Color.Nym.surfaceBg.ignoresSafeArea())
    }
}
