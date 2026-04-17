import SwiftUI

struct EditorContainerView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            if !appState.editorState.tabs.isEmpty {
                TabBarView(editorState: appState.editorState)
                Divider()
            }

            if let tab = appState.editorState.activeTab {
                editorForTab(tab)
                    .id(tab.id)
            } else {
                welcomeView
            }

            Divider()
            statusBar
        }
    }

    @ViewBuilder
    private func editorForTab(_ tab: EditorTab) -> some View {
        LaTeXEditorView(
            text: Binding(
                get: { tab.content },
                set: { newValue in
                    tab.content = newValue
                    tab.isModified = true
                }
            ),
            cursorPosition: Binding(
                get: { tab.cursorPosition },
                set: { tab.cursorPosition = $0 }
            ),
            font: editorFont,
            wordWrap: appState.settings.wordWrap,
            showLineNumbers: appState.settings.showLineNumbers,
            fileType: tab.isBib ? .bibtex : .latex,
            onTextChange: { _ in
                tab.isModified = true
                appState.updateOutline()
            }
        )
    }

    private var editorFont: NSFont {
        if let font = NSFont(name: appState.settings.editorFontName, size: appState.settings.editorFontSize) {
            return font
        }
        return NSFont.monospacedSystemFont(ofSize: appState.settings.editorFontSize, weight: .regular)
    }

    // MARK: - Welcome

    private var welcomeView: some View {
        VStack(spacing: DS.Spacing.xl) {
            Spacer()

            VStack(spacing: DS.Spacing.md) {
                Image(systemName: "doc.text")
                    .font(.system(size: 48, weight: .ultraLight))
                    .foregroundColor(.secondary.opacity(0.5))

                Text("LaTeX Studio")
                    .font(.system(size: DS.FontSize.large, weight: .light))
                    .foregroundColor(.primary)

                Text("Open a file from the sidebar or create a new project")
                    .font(.system(size: DS.FontSize.body))
                    .foregroundColor(.secondary)
            }

            HStack(spacing: DS.Spacing.md) {
                WelcomeButton(icon: "folder", title: "Open Project", subtitle: "Cmd+O") {
                    appState.openProject()
                }
                WelcomeButton(icon: "plus.square", title: "New Project", subtitle: "Cmd+N") {
                    appState.showNewProject = true
                }
            }

            if !appState.settings.recentProjects.isEmpty {
                VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                    Text("RECENT PROJECTS")
                        .font(.system(size: DS.FontSize.micro, weight: .bold))
                        .foregroundColor(.secondary)
                        .tracking(0.8)
                        .padding(.leading, DS.Spacing.xxs)

                    ForEach(appState.settings.recentProjects.prefix(5), id: \.self) { url in
                        Button(action: { appState.openProjectAt(url) }) {
                            HStack(spacing: DS.Spacing.sm) {
                                Image(systemName: "folder.fill")
                                    .font(.system(size: DS.FontSize.small))
                                    .foregroundColor(.accentColor)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(url.lastPathComponent)
                                        .font(.system(size: DS.FontSize.body))
                                    Text(url.deletingLastPathComponent().path)
                                        .font(.system(size: DS.FontSize.tiny))
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, DS.Spacing.md)
                            .padding(.vertical, DS.Spacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: DS.Radius.sm)
                                    .fill(Color(nsColor: .controlBackgroundColor))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(maxWidth: 360)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(DS.Spacing.xxxl)
    }

    // MARK: - Status Bar

    private var statusBar: some View {
        HStack(spacing: DS.Spacing.md) {
            if let tab = appState.editorState.activeTab {
                Text(tab.cursorPosition.displayString)
                    .font(.system(size: DS.FontSize.tiny, design: .monospaced))
                    .foregroundColor(.secondary)

                Text(tab.url.pathExtension.uppercased())
                    .font(.system(size: DS.FontSize.micro, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, DS.Spacing.xs)
                    .padding(.vertical, 1)
                    .background(Color.secondary.opacity(0.12))
                    .cornerRadius(DS.Radius.xs)

                if tab.isModified {
                    HStack(spacing: DS.Spacing.xxxs) {
                        Circle().fill(Color.orange).frame(width: 5, height: 5)
                        Text("Modified")
                            .font(.system(size: DS.FontSize.tiny))
                            .foregroundColor(.orange)
                    }
                }
            }

            Spacer()

            if let msg = appState.statusMessage {
                Text(msg)
                    .font(.system(size: DS.FontSize.tiny))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                            if appState.statusMessage == msg {
                                appState.statusMessage = nil
                            }
                        }
                    }
            }

            if let project = appState.project {
                Text(project.engine.displayName)
                    .font(.system(size: DS.FontSize.micro, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, DS.Spacing.xs)
                    .padding(.vertical, 1)
                    .background(Color.secondary.opacity(0.12))
                    .cornerRadius(DS.Radius.xs)
            }
        }
        .padding(.horizontal, DS.Spacing.md)
        .frame(height: 26)
        .background(Color(nsColor: .controlBackgroundColor))
    }
}

struct WelcomeButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: DS.Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .light))
                    .foregroundColor(.accentColor)
                Text(title)
                    .font(.system(size: DS.FontSize.body, weight: .medium))
                Text(subtitle)
                    .font(.system(size: DS.FontSize.tiny))
                    .foregroundColor(.secondary)
            }
            .frame(width: 140, height: 90)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.md)
                    .fill(Color(nsColor: .controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.md)
                    .stroke(Color(nsColor: .separatorColor), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }
}
