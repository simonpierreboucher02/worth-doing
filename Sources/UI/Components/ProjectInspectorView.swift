import SwiftUI

struct ProjectInspectorView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            PanelHeader("Inspector", icon: "sidebar.right")
            Divider()

            if let project = appState.project {
                ScrollView {
                    VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                        projectInfoSection(project)
                        Divider()
                        buildSettingsSection(project)
                        Divider()
                        documentStatsSection
                        if !appState.labels.isEmpty {
                            Divider()
                            labelsSection
                        }
                        if !appState.citations.isEmpty {
                            Divider()
                            citationsSection
                        }
                    }
                    .padding(DS.Spacing.md)
                }
            } else {
                EmptyStateView("No project open", icon: "sidebar.right")
            }
        }
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.3))
    }

    private func projectInfoSection(_ project: ProjectModel) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            SectionHeader("Project")

            InspectorRow("Name", value: project.name)
            InspectorRow("Main File", value: project.mainFileURL?.lastPathComponent ?? "Not set", mono: true)
            InspectorRow("Path", value: project.rootURL.path, small: true)
        }
    }

    private func buildSettingsSection(_ project: ProjectModel) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            SectionHeader("Build")

            Picker("Engine", selection: Binding(
                get: { project.engine },
                set: { project.engine = $0; project.saveConfig() }
            )) {
                ForEach(LaTeXEngine.allCases) { engine in
                    Text(engine.displayName).tag(engine)
                }
            }
            .controlSize(.small)

            Picker("Bibliography", selection: Binding(
                get: { project.bibTool },
                set: { project.bibTool = $0; project.saveConfig() }
            )) {
                ForEach(BibliographyTool.allCases) { tool in
                    Text(tool.displayName).tag(tool)
                }
            }
            .controlSize(.small)

            if let lastSuccess = appState.buildState.lastCompileSuccess {
                HStack(spacing: DS.Spacing.xs) {
                    Image(systemName: lastSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(lastSuccess ? .green : .red)
                        .font(.system(size: DS.FontSize.small))
                    Text(lastSuccess ? "Build succeeded" : "Build failed")
                        .font(.system(size: DS.FontSize.small))
                    Spacer()
                    Text(String(format: "%.1fs", appState.buildState.elapsedTime))
                        .font(.system(size: DS.FontSize.tiny, design: .monospaced))
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    private var documentStatsSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            SectionHeader("Statistics")

            if let tab = appState.editorState.activeTab {
                let stats = computeStats(tab.content)
                HStack(spacing: DS.Spacing.md) {
                    StatBox(label: "Words", value: "\(stats.words)")
                    StatBox(label: "Lines", value: "\(stats.lines)")
                    StatBox(label: "Chars", value: "\(stats.characters)")
                }
                InspectorRow("Commands", value: "\(stats.commands)", mono: true)
            } else {
                Text("No file open")
                    .font(.system(size: DS.FontSize.small))
                    .foregroundColor(.secondary)
            }
        }
    }

    private var labelsSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            SectionHeader("Labels", count: appState.labels.count)

            ForEach(appState.labels) { label in
                HStack(spacing: DS.Spacing.xs) {
                    Image(systemName: "tag")
                        .font(.system(size: 9))
                        .foregroundColor(.accentColor)
                    Text(label.name)
                        .font(.system(size: DS.FontSize.tiny, design: .monospaced))
                        .foregroundColor(.accentColor)
                        .lineLimit(1)
                    Spacer()
                    Text("L\(label.line)")
                        .font(.system(size: DS.FontSize.micro, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if let url = label.fileURL {
                        appState.editorState.openFile(at: url)
                    }
                    appState.editorState.navigateToLine(label.line)
                }
            }
        }
    }

    private var citationsSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            SectionHeader("Citations", count: appState.citations.count)

            ForEach(appState.citations.prefix(30)) { citation in
                HStack(spacing: DS.Spacing.xs) {
                    Image(systemName: "book")
                        .font(.system(size: 9))
                        .foregroundColor(.orange)
                    Text(citation.key)
                        .font(.system(size: DS.FontSize.tiny, design: .monospaced))
                        .lineLimit(1)
                    Spacer()
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if let url = citation.fileURL {
                        appState.editorState.openFile(at: url)
                        appState.editorState.navigateToLine(citation.line)
                    }
                }
            }
        }
    }

    private func computeStats(_ text: String) -> (words: Int, characters: Int, lines: Int, commands: Int) {
        let words = text.split(whereSeparator: { $0.isWhitespace || $0.isNewline }).count
        let characters = text.count
        let lines = text.components(separatedBy: .newlines).count
        var commands = 0
        if let regex = try? NSRegularExpression(pattern: #"\\[a-zA-Z]+"#) {
            commands = regex.numberOfMatches(in: text, range: NSRange(location: 0, length: text.utf16.count))
        }
        return (words, characters, lines, commands)
    }
}

struct InspectorRow: View {
    let label: String
    let value: String
    let mono: Bool
    let small: Bool

    init(_ label: String, value: String, mono: Bool = false, small: Bool = false) {
        self.label = label
        self.value = value
        self.mono = mono
        self.small = small
    }

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.system(size: DS.FontSize.small))
                .foregroundColor(.secondary)
                .frame(width: 70, alignment: .trailing)
            Text(value)
                .font(.system(size: small ? DS.FontSize.micro : DS.FontSize.small, design: mono ? .monospaced : .default))
                .lineLimit(small ? 2 : 1)
                .foregroundColor(.primary)
        }
    }
}

struct StatBox: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: DS.Spacing.xxxs) {
            Text(value)
                .font(.system(size: DS.FontSize.title, weight: .medium, design: .monospaced))
                .foregroundColor(.primary)
            Text(label)
                .font(.system(size: DS.FontSize.micro))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DS.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.sm)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
    }
}
