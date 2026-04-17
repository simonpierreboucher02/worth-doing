import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var goToLineText = ""

    var body: some View {
        VStack(spacing: 0) {
            mainToolbar
            Divider()
            workspaceArea
        }
        .sheet(isPresented: $appState.showNewProject) {
            NewProjectView()
                .environmentObject(appState)
        }
        .sheet(isPresented: $appState.showQuickOpen) {
            QuickOpenView()
                .environmentObject(appState)
        }
        .sheet(isPresented: $appState.showGoToLine) {
            goToLineSheet
        }
        .background(
            KeyboardShortcutHandler(appState: appState)
        )
    }

    // MARK: - Workspace

    private var workspaceArea: some View {
        HSplitView {
            SidebarView(selectedSection: $appState.sidebarSelection)
                .environmentObject(appState)
                .frame(minWidth: DS.sidebarMinWidth, idealWidth: DS.sidebarIdealWidth, maxWidth: DS.sidebarMaxWidth)

            centerAndPreview

            if appState.showInspector {
                ProjectInspectorView()
                    .environmentObject(appState)
                    .frame(width: DS.inspectorWidth)
            }
        }
    }

    @ViewBuilder
    private var centerAndPreview: some View {
        if appState.showPreview {
            HSplitView {
                editorAndBuild
                    .frame(minWidth: 300)
                PDFPreviewContainerView()
                    .environmentObject(appState)
                    .frame(minWidth: 250, idealWidth: 400)
            }
        } else {
            editorAndBuild
        }
    }

    private var editorAndBuild: some View {
        VStack(spacing: 0) {
            EditorContainerView()
                .environmentObject(appState)

            if appState.showBuildPanel {
                Divider()
                BuildPanelView()
                    .environmentObject(appState)
                    .frame(minHeight: DS.buildPanelMinHeight, idealHeight: DS.buildPanelIdealHeight, maxHeight: 350)
            }
        }
    }

    // MARK: - Toolbar

    private var mainToolbar: some View {
        HStack(spacing: DS.Spacing.sm) {
            projectGroup
            ToolbarDivider()
            fileGroup
            ToolbarDivider()
            buildGroup
            ToolbarDivider()
            panelGroup

            Spacer()

            buildStatusIndicator
        }
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.xs)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var projectGroup: some View {
        HStack(spacing: DS.Spacing.xxs) {
            ToolbarIconButton(icon: "folder", label: "Open Project (Cmd+O)") {
                appState.openProject()
            }
            ToolbarIconButton(icon: "plus.square", label: "New Project (Cmd+N)") {
                appState.showNewProject = true
            }
        }
    }

    private var fileGroup: some View {
        HStack(spacing: DS.Spacing.xxs) {
            ToolbarIconButton(icon: "square.and.arrow.down", label: "Save (Cmd+S)", isDisabled: appState.editorState.activeTab == nil) {
                appState.saveCurrentFile()
            }
            ToolbarIconButton(icon: "doc.text.magnifyingglass", label: "Quick Open (Cmd+P)", isDisabled: appState.project == nil) {
                appState.showQuickOpen = true
            }
        }
    }

    private var buildGroup: some View {
        HStack(spacing: DS.Spacing.xxs) {
            if appState.buildState.isCompiling {
                ToolbarIconButton(icon: "stop.fill", label: "Stop (Cmd+.)") {
                    appState.stopCompile()
                }
            } else {
                ToolbarIconButton(icon: "play.fill", label: "Compile (Cmd+B)", isDisabled: appState.project == nil) {
                    appState.compile()
                }
            }

            if let project = appState.project {
                Picker("", selection: Binding(
                    get: { project.engine },
                    set: { project.engine = $0; project.saveConfig() }
                )) {
                    ForEach(LaTeXEngine.allCases) { engine in
                        Text(engine.displayName).tag(engine)
                    }
                }
                .frame(width: 110)
                .labelsHidden()
                .controlSize(.small)
            }
        }
    }

    private var panelGroup: some View {
        HStack(spacing: DS.Spacing.xxs) {
            ToolbarIconButton(icon: "terminal", label: "Build Log (Cmd+Shift+J)", isActive: appState.showBuildPanel) {
                withAnimation(DS.Anim.fast) { appState.showBuildPanel.toggle() }
            }
            ToolbarIconButton(icon: "doc.richtext", label: "Preview (Cmd+Shift+P)", isActive: appState.showPreview) {
                withAnimation(DS.Anim.fast) { appState.showPreview.toggle() }
            }
            ToolbarIconButton(icon: "sidebar.right", label: "Inspector (Cmd+Shift+I)", isActive: appState.showInspector) {
                withAnimation(DS.Anim.fast) { appState.showInspector.toggle() }
            }
        }
    }

    @ViewBuilder
    private var buildStatusIndicator: some View {
        if appState.buildState.isCompiling {
            HStack(spacing: DS.Spacing.xs) {
                ProgressView()
                    .scaleEffect(0.5)
                    .frame(width: 14, height: 14)
                Text(appState.buildState.currentStep)
                    .font(.system(size: DS.FontSize.small))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        } else if let success = appState.buildState.lastCompileSuccess {
            HStack(spacing: DS.Spacing.xs) {
                Image(systemName: success ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(success ? .green : .red)
                    .font(.system(size: DS.FontSize.body))

                if appState.buildState.errorCount > 0 {
                    Badge(count: appState.buildState.errorCount, color: .red)
                }
                if appState.buildState.warningCount > 0 {
                    Badge(count: appState.buildState.warningCount, color: .orange)
                }

                Text(String(format: "%.1fs", appState.buildState.elapsedTime))
                    .font(.system(size: DS.FontSize.tiny, design: .monospaced))
                    .foregroundColor(.secondary)
            }
        }
    }

    // MARK: - Go to Line

    private var goToLineSheet: some View {
        VStack(spacing: DS.Spacing.lg) {
            Text("Go to Line")
                .font(.headline)
            TextField("Line number", text: $goToLineText)
                .textFieldStyle(.roundedBorder)
                .frame(width: 200)
                .onSubmit { submitGoToLine() }
            HStack {
                Button("Cancel") {
                    appState.showGoToLine = false
                    goToLineText = ""
                }
                .keyboardShortcut(.cancelAction)
                Button("Go") { submitGoToLine() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(Int(goToLineText) == nil)
            }
        }
        .padding(DS.Spacing.xxl)
    }

    private func submitGoToLine() {
        if let line = Int(goToLineText) {
            appState.editorState.navigateToLine(line)
        }
        appState.showGoToLine = false
        goToLineText = ""
    }
}

// MARK: - Helpers

struct ToolbarDivider: View {
    var body: some View {
        Divider()
            .frame(height: 18)
            .padding(.horizontal, DS.Spacing.xxs)
    }
}

struct KeyboardShortcutHandler: NSViewRepresentable {
    let appState: AppState

    func makeNSView(context: Context) -> KeyEventView {
        let view = KeyEventView()
        view.appState = appState
        return view
    }

    func updateNSView(_ nsView: KeyEventView, context: Context) {
        nsView.appState = appState
    }
}

class KeyEventView: NSView {
    var appState: AppState?

    override var acceptsFirstResponder: Bool { false }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            return self?.handleKey(event) ?? event
        }
    }

    private func handleKey(_ event: NSEvent) -> NSEvent? {
        guard let appState = appState, event.modifierFlags.contains(.command) else { return event }

        let shift = event.modifierFlags.contains(.shift)
        let key = event.charactersIgnoringModifiers ?? ""

        switch (key, shift) {
        case ("b", false):
            if !appState.buildState.isCompiling { appState.compile() }
            return nil
        case ("s", true):
            appState.saveAllFiles()
            return nil
        case ("s", false):
            appState.saveCurrentFile()
            return nil
        case ("p", true):
            appState.showPreview.toggle()
            return nil
        case ("p", false):
            if appState.project != nil { appState.showQuickOpen = true }
            return nil
        case ("g", false):
            appState.showGoToLine = true
            return nil
        case ("j", true):
            appState.showBuildPanel.toggle()
            return nil
        case ("i", true):
            appState.showInspector.toggle()
            return nil
        case (".", false):
            if appState.buildState.isCompiling { appState.stopCompile(); return nil }
            return event
        case ("w", false):
            if let tabID = appState.editorState.activeTabID {
                appState.editorState.closeTab(tabID)
                return nil
            }
            return event
        case ("'", false):
            appState.navigateToNextError()
            return nil
        case ("'", true):
            appState.navigateToPreviousError()
            return nil
        default:
            return event
        }
    }
}
