import SwiftUI
import ConnectionTypes
import Theme

struct MapFullView: View {
    let nodes: [GatewayNode]
    let onSelectCity: (String, String, [GatewayNode]) -> Void

    var body: some View {
        GatewayMapView(nodes: nodes, onSelectCity: onSelectCity)
            .ignoresSafeArea(.container, edges: .bottom)
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .background(Color.Nym.surfaceBg.ignoresSafeArea())
    }
}
