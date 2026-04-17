import Foundation

class EditorTab: Identifiable, ObservableObject {
    let id: UUID
    let url: URL
    @Published var content: String
    @Published var isModified: Bool
    @Published var cursorPosition: CursorPosition
    @Published var scrollOffset: CGFloat

    var name: String { url.lastPathComponent }

    var fileExtension: String { url.pathExtension.lowercased() }

    var isTeX: Bool { ["tex", "latex", "ltx"].contains(fileExtension) }

    var isBib: Bool { fileExtension == "bib" }

    var isSty: Bool { ["sty", "cls", "bst"].contains(fileExtension) }

    init(url: URL, content: String) {
        self.id = UUID()
        self.url = url
        self.content = content
        self.isModified = false
        self.cursorPosition = CursorPosition()
        self.scrollOffset = 0
    }

    func save() throws {
        try content.write(to: url, atomically: true, encoding: .utf8)
        DispatchQueue.main.async {
            self.isModified = false
        }
    }

    func reload() throws {
        let newContent = try String(contentsOf: url, encoding: .utf8)
        DispatchQueue.main.async {
            self.content = newContent
            self.isModified = false
        }
    }
}

struct CursorPosition {
    var line: Int = 1
    var column: Int = 1
    var offset: Int = 0

    var displayString: String {
        "Ln \(line), Col \(column)"
    }
}
