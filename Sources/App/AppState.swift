import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var project: ProjectModel?
    @Published var editorState = EditorState()
    @Published var buildState = BuildState()
    @Published var settings = AppSettings()
    @Published var sidebarSelection: SidebarSection = .files
    @Published var showPreview = true
    @Published var showBuildPanel = false
    @Published var showInspector = false
    @Published var showNewProject = false
    @Published var showQuickOpen = false
    @Published var showGoToLine = false
    @Published var outlineItems: [OutlineItem] = []
    @Published var labels: [LabelItem] = []
    @Published var citations: [CitationItem] = []
    @Published var statusMessage: String?

    let projectManager = ProjectManager()
    let compileEngine = CompileEngine()
    private let outlineParser = OutlineParser()
    private var cancellables = Set<AnyCancellable>()
    private var autoSaveTimer: Timer?
    private var eventMonitor: Any?

    init() {
        setupObservers()
        restartAutoSave()
    }

    deinit {
        autoSaveTimer?.invalidate()
        if let monitor = eventMonitor { NSEvent.removeMonitor(monitor) }
    }

    private func setupObservers() {
        editorState.$activeTabID
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .sink { [weak self] _ in self?.updateOutline() }
            .store(in: &cancellables)

        settings.$autoSaveInterval
            .dropFirst()
            .sink { [weak self] _ in self?.restartAutoSave() }
            .store(in: &cancellables)
    }

    private func restartAutoSave() {
        autoSaveTimer?.invalidate()
        autoSaveTimer = nil
        let interval = settings.autoSaveInterval
        guard interval > 0 else { return }
        autoSaveTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.editorState.saveAllTabs()
        }
    }

    // MARK: - Project

    func openProject() {
        guard let url = projectManager.openProjectPanel() else { return }
        openProjectAt(url)
    }

    func openProjectAt(_ url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            statusMessage = "Project folder not found: \(url.lastPathComponent)"
            return
        }
        project = ProjectModel(rootURL: url, engine: settings.defaultEngine, bibTool: settings.defaultBibTool)
        settings.addRecentProject(url)

        if let mainFileURL = project?.mainFileURL {
            editorState.openFile(at: mainFileURL)
        }
        parseBibliography()
        statusMessage = "Opened \(url.lastPathComponent)"
    }

    // MARK: - Build

    func compile() {
        guard let project = project else {
            statusMessage = "No project open"
            return
        }
        editorState.saveAllTabs()
        showBuildPanel = true
        compileEngine.compile(project: project, buildState: buildState)
    }

    func stopCompile() {
        compileEngine.cancel()
        DispatchQueue.main.async {
            self.buildState.isCompiling = false
            self.statusMessage = "Compilation stopped"
        }
    }

    func cleanBuild() {
        guard let project = project else { return }
        let fm = FileManager.default
        let extensions = [
            "aux", "log", "out", "toc", "lof", "lot", "bbl", "blg",
            "idx", "ind", "ilg", "fls", "fdb_latexmk", "synctex.gz",
            "synctex", "nav", "snm", "vrb", "run.xml", "bcf", "auxlock"
        ]

        var removedCount = 0
        if let enumerator = fm.enumerator(at: project.rootURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) {
            while let url = enumerator.nextObject() as? URL {
                if extensions.contains(url.pathExtension.lowercased()) {
                    try? fm.removeItem(at: url)
                    removedCount += 1
                }
            }
        }

        buildState.reset()
        buildState.diagnostics = []
        statusMessage = "Cleaned \(removedCount) build artifacts"
    }

    // MARK: - Navigation

    func navigateToNextError() {
        let errors = buildState.diagnostics.filter { $0.severity == .error }
        guard !errors.isEmpty else { return }

        let currentLine = editorState.activeTab?.cursorPosition.line ?? 0
        let nextError = errors.first { ($0.line ?? 0) > currentLine } ?? errors.first
        if let error = nextError {
            navigateToDiagnostic(error)
        }
    }

    func navigateToPreviousError() {
        let errors = buildState.diagnostics.filter { $0.severity == .error }
        guard !errors.isEmpty else { return }

        let currentLine = editorState.activeTab?.cursorPosition.line ?? Int.max
        let prevError = errors.last { ($0.line ?? Int.max) < currentLine } ?? errors.last
        if let error = prevError {
            navigateToDiagnostic(error)
        }
    }

    func navigateToDiagnostic(_ diagnostic: Diagnostic) {
        if let file = diagnostic.file, let project = project {
            let fileURL = project.rootURL.appendingPathComponent(file)
            if FileManager.default.fileExists(atPath: fileURL.path) {
                editorState.openFile(at: fileURL)
            }
        }
        if let line = diagnostic.line {
            editorState.navigateToLine(line)
        }
        showBuildPanel = true
    }

    // MARK: - Save

    func saveCurrentFile() {
        editorState.saveActiveTab()
        if settings.autoCompileOnSave {
            compile()
        }
    }

    func saveAllFiles() {
        editorState.saveAllTabs()
    }

    // MARK: - Parsing

    func updateOutline() {
        guard let tab = editorState.activeTab, tab.isTeX else {
            outlineItems = []
            labels = []
            return
        }

        let content = tab.content
        let url = tab.url

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let items = self.outlineParser.parse(content: content, fileURL: url)
            let parsedLabels = self.outlineParser.parseLabels(content: content, fileURL: url)

            DispatchQueue.main.async {
                self.outlineItems = items
                self.labels = parsedLabels
            }
        }
    }

    func parseBibliography() {
        guard let project = project else { return }

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            var allCitations: [CitationItem] = []
            let fm = FileManager.default

            if let enumerator = fm.enumerator(at: project.rootURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) {
                while let url = enumerator.nextObject() as? URL {
                    if url.pathExtension.lowercased() == "bib",
                       let content = try? String(contentsOf: url, encoding: .utf8) {
                        let items = self.outlineParser.parseCitations(content: content, fileURL: url)
                        allCitations.append(contentsOf: items)
                    }
                }
            }

            DispatchQueue.main.async {
                self.citations = allCitations
            }
        }
    }
}
