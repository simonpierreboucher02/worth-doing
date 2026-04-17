import SwiftUI

struct OutlineView: View {
    let items: [OutlineItem]
    let onSelect: (OutlineItem) -> Void

    var body: some View {
        if items.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "list.bullet.indent")
                    .font(.system(size: 24, weight: .ultraLight))
                    .foregroundColor(.secondary)
                Text("No document structure")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            List {
                ForEach(items) { item in
                    OutlineRowView(item: item, onSelect: onSelect)
                }
            }
            .listStyle(.sidebar)
        }
    }
}

struct OutlineRowView: View {
    let item: OutlineItem
    let onSelect: (OutlineItem) -> Void

    var body: some View {
        if item.children.isEmpty {
            Button(action: { onSelect(item) }) {
                rowContent
            }
            .buttonStyle(.plain)
        } else {
            DisclosureGroup {
                ForEach(item.children) { child in
                    OutlineRowView(item: child, onSelect: onSelect)
                }
            } label: {
                Button(action: { onSelect(item) }) {
                    rowContent
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var rowContent: some View {
        HStack(spacing: 6) {
            Image(systemName: item.level.icon)
                .font(.system(size: 10))
                .foregroundColor(colorForLevel)
                .frame(width: 16)

            Text(item.title)
                .font(.system(size: fontSize))
                .fontWeight(weightForLevel)
                .lineLimit(1)

            Spacer()

            Text("L\(item.line)")
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(.tertiary)
        }
        .padding(.leading, indentation)
    }

    private var fontSize: CGFloat {
        switch item.level {
        case .part, .chapter: return 13
        case .section: return 12.5
        case .subsection: return 12
        default: return 11.5
        }
    }

    private var weightForLevel: Font.Weight {
        switch item.level {
        case .part, .chapter: return .semibold
        case .section: return .medium
        default: return .regular
        }
    }

    private var colorForLevel: Color {
        switch item.level {
        case .part: return .blue
        case .chapter: return .purple
        case .section: return .accentColor
        case .subsection: return .green
        default: return .secondary
        }
    }

    private var indentation: CGFloat {
        CGFloat(item.level.rawValue) * 4
    }
}
