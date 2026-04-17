import Foundation
import UniformTypeIdentifiers

struct FileTreeItem: Identifiable, Hashable {
    let id: UUID
    let url: URL
    let name: String
    let isDirectory: Bool
    var children: [FileTreeItem]?

    init(url: URL, isDirectory: Bool, children: [FileTreeItem]? = nil) {
        self.id = UUID()
        self.url = url
        self.name = url.lastPathComponent
        self.isDirectory = isDirectory
        self.children = children
    }

    var fileExtension: String {
        url.pathExtension.lowercased()
    }

    var isTeXFile: Bool {
        ["tex", "latex", "ltx"].contains(fileExtension)
    }

    var isBibFile: Bool {
        fileExtension == "bib"
    }

    var isStyleFile: Bool {
        ["sty", "cls", "bst"].contains(fileExtension)
    }

    var isImageFile: Bool {
        ["png", "jpg", "jpeg", "pdf", "eps", "svg", "tiff"].contains(fileExtension)
    }

    var isOutputFile: Bool {
        ["aux", "log", "out", "toc", "lof", "lot", "bbl", "blg", "idx", "ind", "ilg", "synctex", "synctex.gz", "fls", "fdb_latexmk", "nav", "snm", "vrb"].contains(fileExtension)
    }

    var icon: String {
        if isDirectory { return "folder.fill" }
        if isTeXFile { return "doc.text.fill" }
        if isBibFile { return "books.vertical.fill" }
        if isStyleFile { return "gearshape.fill" }
        if isImageFile { return "photo.fill" }
        if fileExtension == "pdf" { return "doc.richtext.fill" }
        if isOutputFile { return "doc.badge.gearshape" }
        return "doc.fill"
    }

    var iconColor: String {
        if isDirectory { return "blue" }
        if isTeXFile { return "green" }
        if isBibFile { return "orange" }
        if isStyleFile { return "purple" }
        if isImageFile { return "pink" }
        if fileExtension == "pdf" { return "red" }
        return "secondary"
    }

    static func == (lhs: FileTreeItem, rhs: FileTreeItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
