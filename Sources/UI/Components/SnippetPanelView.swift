import SwiftUI

struct SnippetPanelView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedCategory: String?
    @State private var searchText: String = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: "text.snippet")
                    .foregroundColor(.secondary)
                TextField("Search snippets...", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
            }
            .padding(8)

            Divider()

            if searchText.isEmpty {
                List(selection: $selectedCategory) {
                    ForEach(SnippetLibrary.categories, id: \.self) { category in
                        Section(category) {
                            ForEach(SnippetLibrary.snippets(for: category)) { snippet in
                                snippetRow(snippet)
                            }
                        }
                    }
                }
                .listStyle(.sidebar)
            } else {
                List {
                    ForEach(SnippetLibrary.search(searchText)) { snippet in
                        snippetRow(snippet)
                    }
                }
                .listStyle(.sidebar)
            }
        }
    }

    private func snippetRow(_ snippet: Snippet) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(snippet.name)
                    .font(.system(size: 12, weight: .medium))
                Spacer()
                Text(snippet.id)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            Text(snippet.description)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
        .onTapGesture { insertSnippet(snippet) }
    }

    private func insertSnippet(_ snippet: Snippet) {
        guard let tab = appState.editorState.activeTab else { return }
        let insertion = snippet.content
        let pos = tab.cursorPosition.offset
        var content = tab.content
        let index = content.index(content.startIndex, offsetBy: min(pos, content.count))
        content.insert(contentsOf: insertion, at: index)
        tab.content = content
        tab.isModified = true
    }
}
