import SwiftUI

struct QuickOpenView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var filteredFiles: [FileTreeItem] = []

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Quick Open — type a file name", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 16))
                    .onSubmit { openFirstResult() }
                    .onChange(of: searchText) { _, newValue in
                        filterFiles(query: newValue)
                    }
            }
            .padding(16)

            Divider()

            if filteredFiles.isEmpty && !searchText.isEmpty {
                VStack {
                    Text("No matching files")
                        .foregroundColor(.secondary)
                        .padding()
                }
                .frame(maxHeight: 300)
            } else {
                ScrollView {
                    LazyVStack(spacing: 1) {
                        ForEach(filteredFiles) { item in
                            HStack(spacing: 8) {
                                Image(systemName: item.icon)
                                    .font(.system(size: 12))
                                    .foregroundColor(colorForItem(item))
                                    .frame(width: 18)

                                VStack(alignment: .leading, spacing: 1) {
                                    Text(item.name)
                                        .font(.system(size: 13))
                                        .lineLimit(1)

                                    if let project = appState.project {
                                        let relativePath = item.url.path.replacingOccurrences(of: project.rootURL.path + "/", with: "")
                                        Text(relativePath)
                                            .font(.system(size: 10))
                                            .foregroundColor(.secondary)
                                            .lineLimit(1)
                                    }
                                }

                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                appState.editorState.openFile(at: item.url)
                                dismiss()
                            }
                        }
                    }
                }
                .frame(maxHeight: 300)
            }
        }
        .frame(width: 500)
        .onAppear { filterFiles(query: "") }
    }

    private func filterFiles(query: String) {
        guard let project = appState.project else {
            filteredFiles = []
            return
        }

        let allFiles = collectAllFiles(from: project.files)

        if query.isEmpty {
            filteredFiles = Array(allFiles.prefix(20))
        } else {
            let lower = query.lowercased()
            filteredFiles = allFiles.filter {
                $0.name.lowercased().contains(lower)
            }
        }
    }

    private func collectAllFiles(from items: [FileTreeItem]) -> [FileTreeItem] {
        var result: [FileTreeItem] = []
        for item in items {
            if !item.isDirectory {
                result.append(item)
            }
            if let children = item.children {
                result.append(contentsOf: collectAllFiles(from: children))
            }
        }
        return result
    }

    private func openFirstResult() {
        guard let first = filteredFiles.first else { return }
        appState.editorState.openFile(at: first.url)
        dismiss()
    }

    private func colorForItem(_ item: FileTreeItem) -> Color {
        if item.isTeXFile { return .green }
        if item.isBibFile { return .orange }
        if item.isStyleFile { return .purple }
        return .secondary
    }
}
