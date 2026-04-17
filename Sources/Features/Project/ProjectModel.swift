import Foundation

class ProjectModel: ObservableObject {
    @Published var rootURL: URL
    @Published var mainFileURL: URL?
    @Published var files: [FileTreeItem] = []
    @Published var engine: LaTeXEngine
    @Published var bibTool: BibliographyTool
    @Published var name: String

    private var configURL: URL {
        rootURL.appendingPathComponent(".latexstudio.json")
    }

    init(rootURL: URL, engine: LaTeXEngine = .pdflatex, bibTool: BibliographyTool = .bibtex) {
        self.rootURL = rootURL
        self.name = rootURL.lastPathComponent
        self.engine = engine
        self.bibTool = bibTool
        loadConfig()
        refreshFileTree()
    }

    func refreshFileTree() {
        files = Self.buildFileTree(at: rootURL)
        if mainFileURL == nil {
            mainFileURL = detectMainFile()
        }
    }

    private func detectMainFile() -> URL? {
        let candidates = collectTeXFiles(from: files)
        for candidate in candidates {
            if let content = try? String(contentsOf: candidate, encoding: .utf8),
               content.contains("\\documentclass") {
                return candidate
            }
        }
        return candidates.first
    }

    private func collectTeXFiles(from items: [FileTreeItem]) -> [URL] {
        var result: [URL] = []
        for item in items {
            if item.isTeXFile {
                result.append(item.url)
            }
            if let children = item.children {
                result.append(contentsOf: collectTeXFiles(from: children))
            }
        }
        return result
    }

    var pdfOutputURL: URL? {
        guard let mainFile = mainFileURL else { return nil }
        let baseName = mainFile.deletingPathExtension().lastPathComponent
        return rootURL.appendingPathComponent(baseName + ".pdf")
    }

    var hasBibFiles: Bool {
        containsFileType(in: files, extension: "bib")
    }

    private func containsFileType(in items: [FileTreeItem], extension ext: String) -> Bool {
        for item in items {
            if item.fileExtension == ext { return true }
            if let children = item.children, containsFileType(in: children, extension: ext) {
                return true
            }
        }
        return false
    }

    func saveConfig() {
        let config = ProjectConfig(
            mainFile: mainFileURL?.lastPathComponent,
            engine: engine.rawValue,
            bibTool: bibTool.rawValue
        )
        if let data = try? JSONEncoder().encode(config) {
            try? data.write(to: configURL, options: .atomic)
        }
    }

    private func loadConfig() {
        guard let data = try? Data(contentsOf: configURL),
              let config = try? JSONDecoder().decode(ProjectConfig.self, from: data) else { return }
        if let engineStr = config.engine, let eng = LaTeXEngine(rawValue: engineStr) {
            engine = eng
        }
        if let bibStr = config.bibTool, let bib = BibliographyTool(rawValue: bibStr) {
            bibTool = bib
        }
        if let mainFile = config.mainFile {
            mainFileURL = rootURL.appendingPathComponent(mainFile)
        }
    }

    static func buildFileTree(at url: URL) -> [FileTreeItem] {
        let fm = FileManager.default
        guard let contents = try? fm.contentsOfDirectory(at: url, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else {
            return []
        }

        var items: [FileTreeItem] = []
        for itemURL in contents.sorted(by: { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }) {
            let isDir = (try? itemURL.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if isDir {
                let children = buildFileTree(at: itemURL)
                items.append(FileTreeItem(url: itemURL, isDirectory: true, children: children))
            } else {
                items.append(FileTreeItem(url: itemURL, isDirectory: false))
            }
        }

        return items.sorted { lhs, rhs in
            if lhs.isDirectory != rhs.isDirectory { return lhs.isDirectory }
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
    }
}

private struct ProjectConfig: Codable {
    let mainFile: String?
    let engine: String?
    let bibTool: String?
}
