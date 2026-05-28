import SwiftUI
import Theme
import UIComponents

struct OverviewRecentsRow: View {
    struct Item: Identifiable {
        let id = UUID()
        let countryCode: String
        let countryName: String
    }

    let items: [Item]
    let onTapAllLocations: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: NymSpacing.small) {
            SectionHeader(
                title: "Recents",
                trailing: (label: "All locations", action: onTapAllLocations)
            )
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: NymSpacing.medium) {
                    ForEach(items) { item in
                        chip(item: item)
                    }
                }
                .padding(.horizontal, NymSpacing.large)
            }
        }
    }

    private func chip(item: Item) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: "flag.fill")
                .foregroundStyle(Color.Nym.brandPrimary)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Color.Nym.surfaceSunken))
            Text(item.countryName)
                .foregroundStyle(Color.Nym.textPrimary)
                .lineLimit(1)
            Text("Fastest")
                .font(.caption)
                .foregroundStyle(Color.Nym.textSecondary)
        }
        .padding(NymSpacing.medium)
        .frame(width: 140, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: NymSpacing.large)
                .fill(Color.Nym.surfaceElev)
        )
    }
}

extension OverviewRecentsRow {
    static let placeholderItems: [Item] = [
        Item(countryCode: "US", countryName: "United States"),
        Item(countryCode: "GB", countryName: "United Kingdom"),
        Item(countryCode: "CA", countryName: "Canada")
    ]
}
