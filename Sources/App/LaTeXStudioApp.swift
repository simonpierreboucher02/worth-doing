import SwiftUI

@main
struct LaTeXStudioApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .frame(minWidth: 900, minHeight: 600)
                .onAppear {
                    configureAppearance()
                }
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .commands {
            AppCommands(appState: appState)
        }
        .defaultSize(width: 1400, height: 900)

        Settings {
            SettingsView()
                .environmentObject(appState)
        }
    }

    private func configureAppearance() {
        NSWindow.allowsAutomaticWindowTabbing = false
    }
}
