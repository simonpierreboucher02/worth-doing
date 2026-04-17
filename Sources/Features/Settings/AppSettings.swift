import Foundation
import SwiftUI

class AppSettings: ObservableObject {
    @Published var defaultEngine: LaTeXEngine {
        didSet { save() }
    }
    @Published var defaultBibTool: BibliographyTool {
        didSet { save() }
    }
    @Published var autoCompileOnSave: Bool {
        didSet { save() }
    }
    @Published var editorFontSize: CGFloat {
        didSet { save() }
    }
    @Published var tabWidth: Int {
        didSet { save() }
    }
    @Published var useSpaces: Bool {
        didSet { save() }
    }
    @Published var wordWrap: Bool {
        didSet { save() }
    }
    @Published var showLineNumbers: Bool {
        didSet { save() }
    }
    @Published var showInvisibles: Bool {
        didSet { save() }
    }
    @Published var editorFontName: String {
        didSet { save() }
    }
    @Published var autoSaveInterval: TimeInterval {
        didSet { save() }
    }
    @Published var recentProjects: [URL] {
        didSet { save() }
    }

    private static let settingsURL: URL = {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("LaTeXStudio", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("settings.json")
    }()

    init() {
        self.defaultEngine = .pdflatex
        self.defaultBibTool = .bibtex
        self.autoCompileOnSave = false
        self.editorFontSize = 14
        self.tabWidth = 4
        self.useSpaces = true
        self.wordWrap = true
        self.showLineNumbers = true
        self.showInvisibles = false
        self.editorFontName = "Menlo"
        self.autoSaveInterval = 30
        self.recentProjects = []
        loadFromDisk()
    }

    private func loadFromDisk() {
        guard let data = try? Data(contentsOf: Self.settingsURL),
              let dict = try? JSONDecoder().decode(SettingsData.self, from: data) else { return }
        defaultEngine = dict.defaultEngine
        defaultBibTool = dict.defaultBibTool
        autoCompileOnSave = dict.autoCompileOnSave
        editorFontSize = dict.editorFontSize
        tabWidth = dict.tabWidth
        useSpaces = dict.useSpaces
        wordWrap = dict.wordWrap
        showLineNumbers = dict.showLineNumbers
        showInvisibles = dict.showInvisibles
        editorFontName = dict.editorFontName
        autoSaveInterval = dict.autoSaveInterval
        recentProjects = dict.recentProjectPaths.compactMap { URL(fileURLWithPath: $0) }
    }

    func save() {
        let data = SettingsData(
            defaultEngine: defaultEngine,
            defaultBibTool: defaultBibTool,
            autoCompileOnSave: autoCompileOnSave,
            editorFontSize: editorFontSize,
            tabWidth: tabWidth,
            useSpaces: useSpaces,
            wordWrap: wordWrap,
            showLineNumbers: showLineNumbers,
            showInvisibles: showInvisibles,
            editorFontName: editorFontName,
            autoSaveInterval: autoSaveInterval,
            recentProjectPaths: recentProjects.map { $0.path }
        )
        if let encoded = try? JSONEncoder().encode(data) {
            try? encoded.write(to: Self.settingsURL, options: .atomic)
        }
    }

    func addRecentProject(_ url: URL) {
        recentProjects.removeAll { $0 == url }
        recentProjects.insert(url, at: 0)
        if recentProjects.count > 20 {
            recentProjects = Array(recentProjects.prefix(20))
        }
    }
}

private struct SettingsData: Codable {
    let defaultEngine: LaTeXEngine
    let defaultBibTool: BibliographyTool
    let autoCompileOnSave: Bool
    let editorFontSize: CGFloat
    let tabWidth: Int
    let useSpaces: Bool
    let wordWrap: Bool
    let showLineNumbers: Bool
    let showInvisibles: Bool
    let editorFontName: String
    let autoSaveInterval: TimeInterval
    let recentProjectPaths: [String]
}
