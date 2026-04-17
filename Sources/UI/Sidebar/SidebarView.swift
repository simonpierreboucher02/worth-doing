import SwiftUI

enum SidebarSection: String, CaseIterable {
    case files = "Files"
    case outline = "Outline"
    case search = "Search"
    case bibliography = "Bibliography"
    case snippets = "Snippets"
}

struct SidebarView: View {
    @EnvironmentObject var appState: AppState
    @Binding var selectedSection: SidebarSection

    var body: some View {
        VStack(spacing: 0) {
            sidebarTabs
            Divider()
            sidebarContent
        }
        .frame(minWidth: DS.sidebarMinWidth)
    }

    private var sidebarTabs: some View {
        HStack(spacing: 0) {
            ForEach(SidebarSection.allCases, id: \.self) { section in
                Button(action: { withAnimation(DS.Anim.fast) { selectedSection = section } }) {
                    VStack(spacing: DS.Spacing.xxxs) {
                        Image(systemName: iconFor(section))
                            .font(.system(size: 12))
                        Text(section.rawValue)
                            .font(.system(size: DS.FontSize.micro))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DS.Spacing.xs)
                    .foregroundColor(selectedSection == section ? .accentColor : .secondary)
                    .background(selectedSection == section ? Color.accentColor.opacity(0.08) : Color.clear)
                }
                .buttonStyle(.plain)
                .help(section.rawValue)
            }
        }
        .padding(.vertical, DS.Spacing.xxxs)
        .background(Color(nsColor: .controlBackgroundColor))
    }

    @ViewBuilder
    private var sidebarContent: some View {
        switch selectedSection {
        case .files: filesSection
        case .outline: outlineSection
        case .search:
            SearchView()
                .environmentObject(appState)
        case .bibliography: bibliographySection
        case .snippets:
            SnippetPanelView()
                .environmentObject(appState)
        }
    }

    // MARK: - Files

    @ViewBuilder
    private var filesSection: some View {
        if let project = appState.project {
            VStack(spacing: 0) {
                HStack(spacing: DS.Spacing.xs) {
                    Image(systemName: "folder.fill")
                        .foregroundColor(.accentColor)
                        .font(.system(size: DS.FontSize.small))
                    Text(project.name)
                        .font(.system(size: DS.FontSize.small, weight: .semibold))
                        .lineLimit(1)
                    Spacer()
                    Button(action: { project.refreshFileTree() }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 10))
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.secondary)
                    .help("Refresh file tree")
                }
                .padding(.horizontal, DS.Spacing.md)
                .padding(.vertical, DS.Spacing.sm)

                Divider()

                FileTreeView(
                    items: project.files,
                    onSelect: { item in
                        if !item.isDirectory {
                            appState.editorState.openFile(at: item.url)
                        }
                    },
                    onSetMainFile: { item in
                        project.mainFileURL = item.url
                        project.saveConfig()
                    },
                    mainFileURL: project.mainFileURL
                )
            }
        } else {
            noProjectView
        }
    }

    // MARK: - Outline

    @ViewBuilder
    private var outlineSection: some View {
        if appState.editorState.activeTab != nil && !appState.outlineItems.isEmpty {
            OutlineView(
                items: appState.outlineItems,
                onSelect: { item in
                    appState.editorState.navigateToLine(item.line, in: item.fileURL)
                }
            )
        } else {
            EmptyStateView("No document structure", icon: "list.bullet.indent",
                           subtitle: "Open a .tex file to see its outline")
        }
    }

    // MARK: - Bibliography

    @ViewBuilder
    private var bibliographySection: some View {
        if appState.citations.isEmpty {
            EmptyStateView("No citations found", icon: "books.vertical",
                           subtitle: "Add entries to a .bib file in your project")
        } else {
            VStack(spacing: 0) {
                SectionHeader("Citations", count: appState.citations.count)
                    .padding(.horizontal, DS.Spacing.md)
                    .padding(.vertical, DS.Spacing.sm)
                Divider()
                List {
                    ForEach(appState.citations) { citation in
                        VStack(alignment: .leading, spacing: DS.Spacing.xxxs) {
                            HStack(spacing: DS.Spacing.xs) {
                                Text(citation.key)
                                    .font(.system(size: DS.FontSize.small, weight: .medium, design: .monospaced))
                                    .foregroundColor(.accentColor)
                                Text(citation.entryType)
                                    .font(.system(size: DS.FontSize.micro))
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(Color.secondary.opacity(0.12))
                                    .cornerRadius(DS.Radius.xs)
                            }
                            if let title = citation.title {
                                Text(title)
                                    .font(.system(size: DS.FontSize.tiny))
                                    .lineLimit(2)
                            }
                            HStack(spacing: DS.Spacing.xs) {
                                if let authors = citation.authors {
                                    Text(authors)
                                        .font(.system(size: DS.FontSize.micro))
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }
                                if let year = citation.year {
                                    Text("(\(year))")
                                        .font(.system(size: DS.FontSize.micro))
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, DS.Spacing.xxxs)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if let url = citation.fileURL {
                                appState.editorState.openFile(at: url)
                                appState.editorState.navigateToLine(citation.line)
                            }
                        }
                    }
                }
                .listStyle(.sidebar)
            }
        }
    }

    // MARK: - No project

    private var noProjectView: some View {
        VStack(spacing: DS.Spacing.lg) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 32, weight: .ultraLight))
                .foregroundColor(.secondary)

            Text("No project open")
                .font(.system(size: DS.FontSize.body))
                .foregroundColor(.secondary)

            VStack(spacing: DS.Spacing.sm) {
                Button("Open Project") { appState.openProject() }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                Button("New Project") { appState.showNewProject = true }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }

            if !appState.settings.recentProjects.isEmpty {
                VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                    SectionHeader("Recent")
                        .padding(.top, DS.Spacing.sm)

                    ForEach(appState.settings.recentProjects.prefix(5), id: \.self) { url in
                        Button(action: { appState.openProjectAt(url) }) {
                            HStack(spacing: DS.Spacing.xs) {
                                Image(systemName: "folder")
                                    .font(.system(size: DS.FontSize.tiny))
                                Text(url.lastPathComponent)
                                    .font(.system(size: DS.FontSize.small))
                                    .lineLimit(1)
                            }
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(.accentColor)
                    }
                }
                .padding(.horizontal, DS.Spacing.md)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Helpers

    private func iconFor(_ section: SidebarSection) -> String {
        switch section {
        case .files: return "folder"
        case .outline: return "list.bullet.indent"
        case .search: return "magnifyingglass"
        case .bibliography: return "books.vertical"
        case .snippets: return "text.snippet"
        }
    }
}
