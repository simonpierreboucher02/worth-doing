import SwiftUI
import AppKit

enum DS {

    enum Spacing {
        static let xxxs: CGFloat = 2
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 6
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
        static let xxxl: CGFloat = 32
    }

    enum FontSize {
        static let micro: CGFloat = 9
        static let tiny: CGFloat = 10
        static let small: CGFloat = 11
        static let body: CGFloat = 13
        static let title: CGFloat = 15
        static let heading: CGFloat = 18
        static let large: CGFloat = 22
    }

    enum Radius {
        static let xs: CGFloat = 3
        static let sm: CGFloat = 5
        static let md: CGFloat = 8
        static let lg: CGFloat = 12
    }

    enum Anim {
        static let fast = Animation.easeInOut(duration: 0.15)
        static let normal = Animation.easeInOut(duration: 0.25)
        static let slow = Animation.easeInOut(duration: 0.4)
    }

    static let gutterMinWidth: CGFloat = 50
    static let sidebarMinWidth: CGFloat = 200
    static let sidebarIdealWidth: CGFloat = 250
    static let sidebarMaxWidth: CGFloat = 400
    static let inspectorWidth: CGFloat = 260
    static let buildPanelMinHeight: CGFloat = 120
    static let buildPanelIdealHeight: CGFloat = 220
}

struct SectionHeader: View {
    let title: String
    let count: Int?

    init(_ title: String, count: Int? = nil) {
        self.title = title
        self.count = count
    }

    var body: some View {
        HStack(spacing: DS.Spacing.xs) {
            Text(title.uppercased())
                .font(.system(size: DS.FontSize.micro, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(0.8)
            if let count = count {
                Text("\(count)")
                    .font(.system(size: DS.FontSize.micro, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(Capsule().fill(Color.secondary.opacity(0.5)))
            }
            Spacer()
        }
    }
}

struct Badge: View {
    let count: Int
    let color: Color

    var body: some View {
        Text("\(count)")
            .font(.system(size: DS.FontSize.micro, weight: .bold, design: .monospaced))
            .foregroundColor(.white)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(Capsule().fill(color))
    }
}

struct ToolbarIconButton: View {
    let icon: String
    let label: String
    var isActive: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isActive ? .accentColor : .primary)
                .frame(width: 28, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: DS.Radius.sm)
                        .fill(isActive ? Color.accentColor.opacity(0.12) : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .help(label)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.4 : 1.0)
    }
}

struct PanelHeader: View {
    let title: String
    let icon: String?
    let trailing: (() -> AnyView)?

    init(_ title: String, icon: String? = nil, trailing: (() -> AnyView)? = nil) {
        self.title = title
        self.icon = icon
        self.trailing = trailing
    }

    var body: some View {
        HStack(spacing: DS.Spacing.xs) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: DS.FontSize.small))
                    .foregroundColor(.secondary)
            }
            Text(title)
                .font(.system(size: DS.FontSize.small, weight: .semibold))
                .foregroundColor(.secondary)
            Spacer()
            trailing?()
        }
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.sm)
        .background(Color(nsColor: .controlBackgroundColor))
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String?
    let action: (() -> Void)?
    let actionLabel: String?

    init(_ title: String, icon: String, subtitle: String? = nil, actionLabel: String? = nil, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.action = action
        self.actionLabel = actionLabel
    }

    var body: some View {
        VStack(spacing: DS.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 32, weight: .ultraLight))
                .foregroundColor(.secondary)
            Text(title)
                .font(.system(size: DS.FontSize.body))
                .foregroundColor(.secondary)
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: DS.FontSize.small))
                    .foregroundColor(.secondary.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            if let action = action, let label = actionLabel {
                Button(label, action: action)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(DS.Spacing.xxl)
    }
}
