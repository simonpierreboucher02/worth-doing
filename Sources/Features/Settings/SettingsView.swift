import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView {
            GeneralSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("General", systemImage: "gear")
                }

            EditorSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("Editor", systemImage: "pencil")
                }

            BuildSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("Build", systemImage: "hammer")
                }
        }
        .frame(width: 480, height: 360)
    }
}

struct GeneralSettingsView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Form {
            Section("Appearance") {
                Toggle("Word Wrap", isOn: $appState.settings.wordWrap)
                Toggle("Show Line Numbers", isOn: $appState.settings.showLineNumbers)
            }

            Section("Auto Save") {
                Picker("Interval", selection: $appState.settings.autoSaveInterval) {
                    Text("10 seconds").tag(10.0)
                    Text("30 seconds").tag(30.0)
                    Text("1 minute").tag(60.0)
                    Text("5 minutes").tag(300.0)
                    Text("Disabled").tag(0.0)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

struct EditorSettingsView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Form {
            Section("Font") {
                HStack {
                    Text("Font Size")
                    Spacer()
                    Stepper(value: $appState.settings.editorFontSize, in: 10...30, step: 1) {
                        Text("\(Int(appState.settings.editorFontSize)) pt")
                            .monospacedDigit()
                    }
                }

                Picker("Font", selection: $appState.settings.editorFontName) {
                    Text("Menlo").tag("Menlo")
                    Text("SF Mono").tag("SFMono-Regular")
                    Text("Monaco").tag("Monaco")
                    Text("Courier New").tag("Courier New")
                    Text("Fira Code").tag("FiraCode-Regular")
                    Text("JetBrains Mono").tag("JetBrainsMono-Regular")
                }
            }

            Section("Indentation") {
                Stepper(value: $appState.settings.tabWidth, in: 2...8) {
                    Text("Tab Width: \(appState.settings.tabWidth)")
                }
                Toggle("Use Spaces", isOn: $appState.settings.useSpaces)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

struct BuildSettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var availableEngines: [LaTeXEngine] = []

    var body: some View {
        Form {
            Section("Default Engine") {
                Picker("LaTeX Engine", selection: $appState.settings.defaultEngine) {
                    ForEach(LaTeXEngine.allCases) { engine in
                        Text(engine.displayName).tag(engine)
                    }
                }

                Picker("Bibliography Tool", selection: $appState.settings.defaultBibTool) {
                    ForEach(BibliographyTool.allCases) { tool in
                        Text(tool.displayName).tag(tool)
                    }
                }
            }

            Section("Behavior") {
                Toggle("Auto-compile on save", isOn: $appState.settings.autoCompileOnSave)
            }

            Section("Detected Engines") {
                ForEach(availableEngines) { engine in
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text(engine.displayName)
                        Spacer()
                        if let path = engine.locateBinary() {
                            Text(path)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                if availableEngines.isEmpty {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("No LaTeX engines found")
                    }
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear {
            availableEngines = LaTeXEngine.availableEngines()
        }
    }
}
