# TabHome — Alternative Home View (Design)

Date: 2026-05-28
Status: Approved — implementation pending
Author: Rokas (via Claude)

## Summary

Build a tab-based alternative home view (`TabHomeView`) alongside the existing `AppFeatureView`, modelled loosely on NordVPN's home layout. Selection between the two is gated by a Santas developer toggle, so the new surface ships dark to QA without disturbing the production drawer-centric home.

## Goals

- Reuse `OneClickViewModel`, `ConnectionStatusViewModel`, and existing services rather than duplicating connect/gateway/algo logic.
- Reuse `Colors26` tokens and the `UIComponents/26` component set throughout — no new colors or icons (SF symbols only).
- Reuse the existing `SettingLink` enum and `SettingsFlowCoordinator` registrations for navigation into settings flows.
- Reuse the existing `GatewayMapView` from `Home/Sources/Servers/Map/` (commit 55b5afba6, 2026-04-27) in a new compact mode.
- Render placeholder buttons / chips for features not yet implemented (Recents, Favorites, Profiles, QUIC, LAN bypass), surfacing taps as neutral "Coming soon" snackbars.

## Non-goals

- Real persistence for Recents / Favorites / Profiles.
- Logic for the Profiles "Random / Anti-censorship / Best" presets.
- Custom-styled tab bar (use native `TabView` first, restyle in a follow-up if needed).
- iPad layout tuning. macOS layout mirrors iOS small-screen branch where helpful.
- Removing `AppFeatureView`. Both surfaces coexist behind the toggle.

## Architecture

### Module layout (new)

```
Home/Sources/26/TabHome/
  TabHomeView.swift            // NavigationStack + TabView
  TabHomeViewModel.swift       // tab selection, path, snackbar publisher, map expand
  TabHomeLink.swift            // route enum (.mapFull, .connectionDetail, plus pass-through to SettingLink)
  Overview/
    OverviewTabView.swift
    OverviewSearchBar.swift
    OverviewSnackbarStrip.swift
    OverviewMapCard.swift
    OverviewSelectedGatewaysCard.swift
    OverviewRecentsRow.swift       // placeholder data
    OverviewFavoritesRow.swift     // placeholder data
    OverviewProfilesRow.swift      // placeholder buttons
    OverviewConnectionStrip.swift  // small ArcProgress + status + HH:MM:SS
  Tunnel/
    TunnelSettingsTabView.swift
    TunnelSettingRow.swift
  Profile/
    ProfileTabView.swift
    SubscriptionStatusCard.swift
  Map/
    MapCardView.swift              // 200pt compact wrapper
    MapFullView.swift              // full-screen pushed view
  Components/
    SectionHeader.swift
    PlaceholderRow.swift
```

### View model wiring

`TabHomeViewModel` is `@Observable`. It does **not** own the OneClick connect/gateway logic — it embeds the existing VMs:

```swift
@Observable
public final class TabHomeViewModel {
    public var path: NavigationPath = .init()
    public var selectedTab: TabHomeTab = .overview
    public var isMapExpanded: Bool = false

    let oneClick: OneClickViewModel
    let connectionStatus: ConnectionStatusViewModel

    // services
    let connectionManager: ConnectionManager
    let gatewayManager: GatewayManager
    let credentialsManager: CredentialsManager
    #if os(iOS)
    let purchasesManager: PurchasesManager
    #endif

    public init(
        oneClick: OneClickViewModel,
        connectionStatus: ConnectionStatusViewModel,
        connectionManager: ConnectionManager,
        gatewayManager: GatewayManager,
        credentialsManager: CredentialsManager,
        // ...
    ) { ... }
}
```

`AppFeatureViewModel.init` already constructs both `OneClickViewModel` and `ConnectionStatusViewModel`. We extract that construction into a shared factory (private extension on `OneClickViewModel`/`ConnectionStatusViewModel` or a small `HomeViewModelFactory`), so both `AppFeatureViewModel` and `TabHomeViewModel` get identical instances from the same input set.

The `NavigationStack(path:)` Binding pattern follows [[apple-navigationstack-binding-feedback-loop]] — use `@Bindable var viewModel = viewModel` + `$viewModel.path`. Never compute a fresh `Binding(get:set:)` per body call.

### Route enum

```swift
public enum TabHomeLink: Hashable {
    case mapFull
    case connectionDetail
    case setting(SettingLink)
    case entryGateways
    case exitGateways
}
```

`TabHomeView`'s `.navigationDestination(for: TabHomeLink.self)` dispatches:
- `.mapFull` → `MapFullView(viewModel:)`
- `.connectionDetail` → existing connection-status view (or a dedicated detail view that wraps `ConnectionStatusBackdrop`)
- `.setting(let link)` → delegate to the existing `SettingsFlowCoordinator` render function for `SettingLink`
- `.entryGateways` / `.exitGateways` → existing `GatewaysView` (same target as OneClick row taps)

### App-level switch

New setting:

```swift
// AppSettings package
case useTabHome   // Bool, default false
```

`NymVPNApp` (iOS) and `NymVPNDaemonApp` (macOS) read `@AppStorage(AppSettingKey.useTabHome.rawValue)` at the root and branch:

```swift
if useTabHome {
    TabHomeView(viewModel: tabHomeViewModel)
} else {
    AppFeatureView(viewModel: appFeatureViewModel)
}
```

Both VMs are constructed from the same dependencies and held in the app root, so flipping the toggle does not leak state between runs (the not-shown VM is simply discarded; flipping back rebuilds).

### Santas entry

`SantasView` gets a new toggle row:

```swift
Toggle("Tab home (experimental)", isOn: $useTabHome)
```

`useTabHome` is bound via `@AppStorage(AppSettingKey.useTabHome.rawValue)` mirroring how other Santas toggles work.

## Tab 1 — Overview

`ScrollView` over `Color.Nym.background`, 16pt horizontal padding, `NymSpacing.medium` between cards.

### 1. Search box
`NymSearchField` (from `UIComponents/26/Search`). Placeholder: localized "search.allLocations". Tapping the field pushes `TabHomeLink.entryGateways` (same target as the OneClick entry-gateway row).

### 2. Snackbar strip
One slot directly under the search box. Priority order:
1. `SnackbarManager.shared.current` (any live snackbar)
2. Subscription CTA — `purchasesManager.isSubscribed == false` → "Get a subscription" + "Choose your plan" subtitle
3. Sign-in CTA — `!isCredentialImported` → "Sign in" + "Connect your account"

Implementation: a `OverviewSnackbarStrip` view that publishes one composed state per tick. Reuses snackbar styles (critical/confirmation/neutral/negative/warning) from `UIComponents/26/Snackbar`. The subscription / sign-in CTAs use `.neutral`.

Tap behaviour:
- Subscription CTA → existing plan-purchase flow (`SettingLink.accountWelcome(type: .purchase, ...)` or current entry point)
- Sign-in CTA → existing auth flow (push `TabHomeLink.setting(.addCredentials(...))`)

### 3. Map card (200pt)
`MapCardView`: rounded 16pt card, `Color.Nym.backgroundCard` fill, embedding `GatewayMapView` in a new `isCompact` mode. Expand icon (`arrow.up.left.and.arrow.down.right`) top-right inside a circular `Color.Nym.surface` background. Tap pushes `TabHomeLink.mapFull`.

Selected-gateway overlay at bottom of the card:
- Left: shield icon (`shield.slash` when disconnected, `shield` when connected), background tinted by status
- Middle: country / city label (`oneClick.exitInfo?.title ?? oneClick.entryInfo?.title`)
- Below: small status text ("Not secured" / "Secured" / "Connecting…")
- Below: primary button labeled "Secure my connection" / "Disconnect" / "Cancel" wired to `oneClick.connectDisconnectTap()`

### 4. Selected entry / exit card
Two rows reusing the OneClick `selectedRowCompact` formula:
- Entry row — flag + country/city + score bars; tap pushes `.entryGateways`
- Exit row — same, hidden when current algorithm is single-hop and config does not specify an exit explicitly

Card uses `Color.Nym.backgroundCard` 16pt rounded.

### 5. Recents (placeholder)
Horizontal `ScrollView`, chip cells: flag image + country name + "Fastest" subtitle. 3 stub entries (US, UK, CA — to mirror the screenshot). `SectionHeader` "Recents" left, "All locations >" trailing button that pushes `.entryGateways`.

### 6. Favorites (placeholder)
Same chip layout as Recents. Header "Favorites". Empty state allowed: when no favorites, show one tappable "Add a favorite" chip that enqueues a "Coming soon" snackbar.

### 7. Profiles (placeholder)
Three chip buttons in a horizontal row:
- "Random"
- "Anti-censorship"
- "Best"

Each tap enqueues `SnackbarManager.shared.enqueue(.neutral, message: "Coming soon")`.

### 8. Connection details strip (bottom)
Compact card pinned at the end of the overview scroll. Contents:
- Left: small `ArcProgress` (~44pt diameter, reuses the existing component)
- Middle: status pill text from `connectionStatus.statusText`
- Right: `TimelineView(.periodic(...))` rendering `HH:MM:SS` from `connectionManager.connectedDate`

Tap pushes `TabHomeLink.connectionDetail`.

## Tab 2 — Tunnel Settings

`List` with `.plain` style, `Color.Nym.background`. Rows (each is a `TunnelSettingRow`):

| Label              | Action                                                              |
|--------------------|---------------------------------------------------------------------|
| Custom DNS         | `path.append(.setting(.dns))`                                       |
| Anti-censorship    | `path.append(.setting(.censorship))`                                |
| Split tunneling    | `path.append(.setting(.splitTunnel))`                               |
| Mixnet tuning      | `path.append(.setting(.mixnetTuning))`                              |
| Proxy              | `path.append(.setting(.proxy))`                                     |
| QUIC               | Placeholder — neutral "Coming soon" snackbar                        |
| LAN bypass         | Placeholder — neutral "Coming soon" snackbar                        |

`TunnelSettingRow` is a thin wrapper around an icon + title + chevron + optional trailing toggle/value, styled with `Color.Nym.backgroundCard`.

Navigation destinations rely on the existing `SettingsFlowCoordinator` view function. We add a small dispatcher inside `TabHomeView`:

```swift
.navigationDestination(for: TabHomeLink.self) { link in
    switch link {
    case .setting(let s): SettingsFlowCoordinator.destination(for: s, env: ...)
    case .mapFull: MapFullView(viewModel: viewModel)
    ...
    }
}
```

`SettingsFlowCoordinator.destination(for:)` may need a small extraction from the existing private switch — that is a targeted improvement included in this work.

## Tab 3 — Profile + App Settings

`ScrollView` over `Color.Nym.background`.

### Subscription status card
`SubscriptionStatusCard`: reads from `purchasesManager` (iOS) or `credentialsManager` for plan + expiry. Shows:
- Account icon (`person.circle`)
- "Plan" label + plan name
- Expiry date subtitle
- Trailing button "Manage subscription" → pushes the existing plan/purchase flow

Layout uses `Color.Nym.backgroundCard` 16pt rounded.

### Settings rows
Reuse `SettingLink` targets:

| Row              | Destination                                |
|------------------|--------------------------------------------|
| Account & devices| `.setting(.accountAndDevices)`             |
| Appearance       | `.setting(.appearance)`                    |
| Theme            | `.setting(.displayTheme)`                  |
| Logs             | `.setting(.logs)`                          |
| Support          | `.setting(.support)`                       |
| Legal            | `.setting(.legal)`                         |
| System status    | `.setting(.systemStatus)`                  |

## Map

### GatewayMapView compact mode

`GatewayMapView` gains an `isCompact: Bool` initialiser parameter. When true:
- Hide popovers (`CityPopoverView`) on tap
- Reduce marker hit area
- Disable user-driven zoom/pan (or restrict to a small range)
- No selection callouts

`MapCardView` (200pt) wraps it, adds the expand-icon overlay and the bottom selected-gateway strip described above.

### MapFullView

`MapFullView`: full-screen `GatewayMapView` standard mode, plus a back-arrow nav bar (uses NavigationStack default back button). Reuses all existing controls (cluster popovers, zoom, selection callouts).

Both views read `gatewayManager` and selected entry/exit from `connectionManager.connectionConfig`.

## Tab bar

Native `TabView` with three tabs, tinted via `.tint(Color.Nym.primary)`:

| Tab       | SF symbol           |
|-----------|---------------------|
| Overview  | `globe`             |
| Tunnel    | `bolt.shield`       |
| Profile   | `person.circle`     |

Background colour for the tab bar set via `UITabBar.appearance().backgroundColor = UIColor(Color.Nym.background)` once in `TabHomeView.init` (iOS) — acceptable for the experiment behind the toggle.

## Snackbar integration

All in-tab feedback goes through `SnackbarManager.shared.enqueue(...)`. `TabHomeView` applies `.nymSnackbar(manager: .shared)` once at the root so live snackbars always overlay regardless of tab. The Overview snackbar strip subscribes separately so it can compose CTA states.

## Placeholders

`PlaceholderRow` and the placeholder chips share one behaviour: on tap, enqueue `.neutral` snackbar with "Coming soon" copy. No future-proofing for callbacks — when each feature lands, the placeholder is replaced with the real wiring.

## Localised strings

New keys added to `Localizable.xcstrings` (English-only stubs with `state: "new"` per [[apple-xcstrings-missing-key-renders-key]]):

- `tabHome.tab.overview`
- `tabHome.tab.tunnel`
- `tabHome.tab.profile`
- `tabHome.search.placeholder`
- `tabHome.recents.title`
- `tabHome.recents.allLocations`
- `tabHome.favorites.title`
- `tabHome.favorites.addOne`
- `tabHome.profiles.title`
- `tabHome.profiles.random`
- `tabHome.profiles.antiCensorship`
- `tabHome.profiles.best`
- `tabHome.connection.notSecured`
- `tabHome.connection.secured`
- `tabHome.connection.secureCta`
- `tabHome.snackbar.comingSoon`
- `tabHome.subscription.title`
- `tabHome.subscription.manage`
- `tabHome.subscription.cta`
- `tabHome.subscription.choosePlan`
- `santas.tabHome.toggle`

## Error handling

- Connect taps gated through the existing `OneClickViewModel.connectDisconnectTap()` — inherits subscription gate ([[26-connect-subscription-gate]]) and choose-plan race fix ([[apple-logout-planpurchase-race]]).
- Subscription / credential state reads use existing publishers; no new state caching.
- Map embed failures (compact-mode `GatewayMapView` failing to load tiles) surface no error UI in the card — the underlying view already handles its own placeholder state.

## Testing

- Manual: flip Santas toggle, verify root view swap, verify connect/disconnect parity with the drawer home for both `wireguard` and `mixnet5hop`.
- Manual: live tunnel transitions while in tab home (state surfaces in tab 1 strip + map overlay button).
- Manual: every placeholder tap fires a `.neutral` snackbar.
- Manual: every settings row push lands on the same destination as the existing Settings menu.
- Manual: map card expand → fullscreen → back → still on Overview, tab selection preserved.
- Unit: `TabHomeViewModel` tab selection, link push helpers. No tests for OneClick/ConnectionStatus VMs — covered by their existing test surface.

Verification mirrors [[apple-build-verify]] — build via top-level workspace, `NymVPNDaemon` macOS scheme, `CODE_SIGNING_ALLOWED=NO` for the iOS sim slice if widget provisioning fails.

## Out of scope (deferred)

- Custom-styled tab bar.
- Real Recents / Favorites persistence and selection logic.
- Real Profiles preset logic.
- macOS-specific layout tuning beyond the iOS small-screen branch fallback.
- iPad column / sidebar layout.
- Removing `AppFeatureView` after parity is reached — separate decision.
