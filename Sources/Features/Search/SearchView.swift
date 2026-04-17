import SwiftUI

struct SearchResult: Identifiable {
    let id = UUID()
    let fileURL: URL
    let fileName: String
    let line: Int
    let lineContent: String
    let matchRange: Range<String.Index>
}

struct SearchView: View {
    @EnvironmentObject var appState: AppState
    @State private var searchText: String = ""
    @State private var replaceText: String = ""
    @State private var results: [SearchResult] = []
    @State private var isSearching = false
    @State private var caseSensitive = false
    @State private var showReplace = false

    var body: some View {
        VStack(spacing: 0) {
            searchBar
            Divider()
            resultsList
        }
    }

    private var searchBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)

                TextField("Search in project...", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                    .onSubmit { performSearch() }

                Button(action: { caseSensitive.toggle() }) {
                    Image(systemName: "textformat")
                        .font(.system(size: 10))
                        .foregroundColor(caseSensitive ? .accentColor : .secondary)
                }
                .buttonStyle(.plain)
                .help("Case sensitive")

                Button(action: { showReplace.toggle() }) {
                    Image(systemName: "arrow.2.squarepath")
                        .font(.system(size: 10))
                        .foregroundColor(showReplace ? .accentColor : .secondary)
                }
                .buttonStyle(.plain)
                .help("Find and Replace")
            }

            if showReplace {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.turn.down.right")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)

                    TextField("Replace...", text: $replaceText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                }
            }
        }
        .padding(10)
    }

    private var resultsList: some View {
        Group {
            if results.isEmpty && !searchText.isEmpty && !isSearching {
                VStack(spacing: 8) {
                    Text("No results")
                        .foregroundColor(.secondary)
                        .font(.system(size: 12))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if isSearching {
                VStack(spacing: 8) {
                    ProgressView()
                        .scaleEffect(0.7)
                    Text("Searching...")
                        .foregroundColor(.secondary)
                        .font(.system(size: 12))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 1) {
                        ForEach(results) { result in
                            SearchResultRow(result: result) {
                                appState.editorState.openFile(at: result.fileURL)
                                appState.editorState.navigateToLine(result.line)
                            }
                        }
                    }
                }
            }
        }
    }

    private func performSearch() {
        guard !searchText.isEmpty, let project = appState.project else { return }
        isSearching = true
        results = []

        DispatchQueue.global(qos: .userInitiated).async {
            let found = searchInProject(rootURL: project.rootURL, query: searchText, caseSensitive: caseSensitive)
            DispatchQueue.main.async {
                results = found
                isSearching = false
            }
        }
    }

    private func searchInProject(rootURL: URL, query: String, caseSensitive: Bool) -> [SearchResult] {
        var results: [SearchResult] = []
        let fm = FileManager.default
        let extensions = ["tex", "bib", "sty", "cls", "bst", "ltx"]

        guard let enumerator = fm.enumerator(at: rootURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else {
            return []
        }

        while let fileURL = enumerator.nextObject() as? URL {
            guard extensions.contains(fileURL.pathExtension.lowercased()) else { continue }
            guard let content = try? String(contentsOf: fileURL, encoding: .utf8) else { continue }

            let lines = content.components(separatedBy: .newlines)
            for (index, line) in lines.enumerated() {
                let searchIn = caseSensitive ? line : line.lowercased()
                let searchFor = caseSensitive ? query : query.lowercased()

                if let range = searchIn.range(of: searchFor) {
                    results.append(SearchResult(
                        fileURL: fileURL,
                        fileName: fileURL.lastPathComponent,
                        line: index + 1,
                        lineContent: line.trimmingCharacters(in: .whitespaces),
                        matchRange: range
                    ))
                }
            }
        }

        return results
    }
}

struct SearchResultRow: View {
    let result: SearchResult
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: "doc.text")
                    .font(.system(size: 9))
                    .foregroundColor(.secondary)
                Text(result.fileName)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.accentColor)
                Text(":\(result.line)")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.secondary)
            }

            Text(result.lineContent)
                .font(.system(size: 11, design: .monospaced))
                .lineLimit(2)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .background(Color(nsColor: .textBackgroundColor))
    }
}
