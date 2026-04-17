import SwiftUI

struct FileTreeView: View {
    let items: [FileTreeItem]
    let onSelect: (FileTreeItem) -> Void
    let onSetMainFile: ((FileTreeItem) -> Void)?
    let mainFileURL: URL?

    var body: some View {
        List {
            ForEach(items) { item in
                FileTreeRow(
                    item: item,
                    onSelect: onSelect,
                    onSetMainFile: onSetMainFile,
                    mainFileURL: mainFileURL
                )
            }
        }
        .listStyle(.sidebar)
    }
}

struct FileTreeRow: View {
    let item: FileTreeItem
    let onSelect: (FileTreeItem) -> Void
    let onSetMainFile: ((FileTreeItem) -> Void)?
    let mainFileURL: URL?
    @State private var isExpanded: Bool = true

    var isMainFile: Bool {
        item.url == mainFileURL
    }

    var body: some View {
        if item.isDirectory {
            DisclosureGroup(isExpanded: $isExpanded) {
                if let children = item.children {
                    ForEach(children) { child in
                        FileTreeRow(
                            item: child,
                            onSelect: onSelect,
                            onSetMainFile: onSetMainFile,
                            mainFileURL: mainFileURL
                        )
                    }
                }
            } label: {
                Label(item.name, systemImage: isExpanded ? "folder.fill" : "folder")
                    .foregroundColor(.accentColor)
                    .font(.system(size: 13))
            }
        } else {
            HStack(spacing: 6) {
                Image(systemName: item.icon)
                    .font(.system(size: 12))
                    .foregroundColor(colorForItem(item))

                Text(item.name)
                    .font(.system(size: 13))
                    .lineLimit(1)
                    .truncationMode(.middle)

                if isMainFile {
                    Text("main")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.accentColor)
                        .cornerRadius(3)
                }

                Spacer()
            }
            .contentShape(Rectangle())
            .onTapGesture { onSelect(item) }
            .contextMenu {
                if item.isTeXFile {
                    Button("Set as Main File") {
                        onSetMainFile?(item)
                    }
                }
                Divider()
                Button("Copy Path") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(item.url.path, forType: .string)
                }
                Button("Reveal in Finder") {
                    NSWorkspace.shared.selectFile(item.url.path, inFileViewerRootedAtPath: item.url.deletingLastPathComponent().path)
                }
            }
        }
    }

    private func colorForItem(_ item: FileTreeItem) -> Color {
        if item.isTeXFile { return .green }
        if item.isBibFile { return .orange }
        if item.isStyleFile { return .purple }
        if item.isImageFile { return .pink }
        if item.fileExtension == "pdf" { return .red }
        return .secondary
    }
}
