import SwiftUI

struct AppCommands: Commands {
    @ObservedObject var appState: AppState

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Project...") {
                appState.showNewProject = true
            }
            .keyboardShortcut("n", modifiers: [.command])

            Button("Open Project...") {
                appState.openProject()
            }
            .keyboardShortcut("o", modifiers: [.command])

            Divider()

            Button("Quick Open...") {
                appState.showQuickOpen = true
            }
            .keyboardShortcut("p", modifiers: [.command])
            .disabled(appState.project == nil)

            Divider()

            if !appState.settings.recentProjects.isEmpty {
                Menu("Recent Projects") {
                    ForEach(appState.settings.recentProjects.prefix(10), id: \.self) { url in
                        Button(url.lastPathComponent) {
                            appState.openProjectAt(url)
                        }
                    }
                    Divider()
                    Button("Clear Recent") {
                        appState.settings.recentProjects = []
                    }
                }
            }
        }

        CommandGroup(replacing: .saveItem) {
            Button("Save") {
                appState.saveCurrentFile()
            }
            .keyboardShortcut("s", modifiers: [.command])
            .disabled(appState.editorState.activeTab == nil)

            Button("Save All") {
                appState.saveAllFiles()
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])
        }

        CommandMenu("Build") {
            Button("Compile") {
                appState.compile()
            }
            .keyboardShortcut("b", modifiers: [.command])
            .disabled(appState.project == nil || appState.buildState.isCompiling)

            Button("Stop Compilation") {
                appState.stopCompile()
            }
            .keyboardShortcut(".", modifiers: [.command])
            .disabled(!appState.buildState.isCompiling)

            Divider()

            Button("Clean Build Files") {
                appState.cleanBuild()
            }
            .disabled(appState.project == nil)

            Divider()

            Picker("Engine", selection: Binding(
                get: { appState.project?.engine ?? appState.settings.defaultEngine },
                set: { engine in
                    appState.project?.engine = engine
                    appState.project?.saveConfig()
                }
            )) {
                ForEach(LaTeXEngine.allCases) { engine in
                    Text(engine.displayName).tag(engine)
                }
            }
            .disabled(appState.project == nil)
        }

        CommandMenu("Navigate") {
            Button("Go to Line...") {
                appState.showGoToLine = true
            }
            .keyboardShortcut("g", modifiers: [.command])

            Divider()

            Button("Next Error") {
                appState.navigateToNextError()
            }
            .keyboardShortcut("'", modifiers: [.command])

            Button("Previous Error") {
                appState.navigateToPreviousError()
            }
            .keyboardShortcut("'", modifiers: [.command, .shift])
        }

        CommandGroup(after: .toolbar) {
            Divider()

            Button("Toggle Preview") {
                appState.showPreview.toggle()
            }
            .keyboardShortcut("p", modifiers: [.command, .shift])

            Button("Toggle Build Panel") {
                appState.showBuildPanel.toggle()
            }
            .keyboardShortcut("j", modifiers: [.command, .shift])

            Button("Toggle Inspector") {
                appState.showInspector.toggle()
            }
            .keyboardShortcut("i", modifiers: [.command, .shift])
        }
    }
}
