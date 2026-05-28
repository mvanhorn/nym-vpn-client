import SwiftUI
import Theme
import UIComponents

struct SectionHeader: View {
    let title: String
    var trailing: (label: String, action: () -> Void)?

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(Color.Nym.textSecondary)
            Spacer()
            if let trailing {
                Button(action: trailing.action) {
                    HStack(spacing: 4) {
                        Text(trailing.label)
                            .foregroundStyle(Color.Nym.textSecondary)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.Nym.textSecondary)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, NymSpacing.large)
    }
}
