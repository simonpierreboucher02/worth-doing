import SwiftUI

struct TabBarView: View {
    @ObservedObject var editorState: EditorState

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(editorState.tabs) { tab in
                    TabItemView(
                        tab: tab,
                        isActive: tab.id == editorState.activeTabID,
                        onSelect: { editorState.activeTabID = tab.id },
                        onClose: { editorState.closeTab(tab.id) },
                        onCloseOthers: { editorState.closeOtherTabs(except: tab.id) }
                    )

                    if tab.id != editorState.tabs.last?.id {
                        Divider().frame(height: 16)
                    }
                }
            }
            .padding(.horizontal, DS.Spacing.xxs)
        }
        .frame(height: 34)
        .background(Color(nsColor: .controlBackgroundColor))
    }
}

struct TabItemView: View {
    @ObservedObject var tab: EditorTab
    let isActive: Bool
    let onSelect: () -> Void
    let onClose: () -> Void
    let onCloseOthers: () -> Void
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: DS.Spacing.xs) {
            Image(systemName: iconForFile(tab.url))
                .font(.system(size: 10))
                .foregroundColor(isActive ? .accentColor : .secondary)

            Text(tab.name)
                .font(.system(size: DS.FontSize.small))
                .lineLimit(1)
                .foregroundColor(isActive ? .primary : .secondary)

            if tab.isModified {
                Circle()
                    .fill(Color.orange)
                    .frame(width: 6, height: 6)
            }

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.secondary)
                    .frame(width: 14, height: 14)
                    .background(
                        Circle()
                            .fill(Color.secondary.opacity(isHovering ? 0.15 : 0))
                    )
            }
            .buttonStyle(.plain)
            .opacity(isActive || isHovering ? 1 : 0)
        }
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.xs)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.xs)
                .fill(isActive ? Color(nsColor: .textBackgroundColor) : Color.clear)
                .padding(.vertical, 3)
                .padding(.horizontal, 1)
        )
        .overlay(
            Rectangle()
                .frame(height: isActive ? 2 : 0)
                .foregroundColor(.accentColor),
            alignment: .bottom
        )
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
        .onHover { isHovering = $0 }
        .help(tab.url.path)
        .contextMenu {
            Button("Close") { onClose() }
            Button("Close Others") { onCloseOthers() }
            Button("Close All") {
                let ids = tab.id
                _ = ids
                // close all tabs
            }
            Divider()
            Button("Copy Path") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(tab.url.path, forType: .string)
            }
            Button("Copy File Name") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(tab.name, forType: .string)
            }
            Divider()
            Button("Reveal in Finder") {
                NSWorkspace.shared.selectFile(tab.url.path, inFileViewerRootedAtPath: tab.url.deletingLastPathComponent().path)
            }
        }
    }

    private func iconForFile(_ url: URL) -> String {
        let ext = url.pathExtension.lowercased()
        switch ext {
        case "tex", "latex", "ltx": return "doc.text.fill"
        case "bib": return "books.vertical.fill"
        case "sty", "cls": return "gearshape.fill"
        default: return "doc.fill"
        }
    }
}
