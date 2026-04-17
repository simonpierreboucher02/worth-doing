import SwiftUI

struct BuildPanelView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedDiagTab: DiagnosticTab = .all

    enum DiagnosticTab: String, CaseIterable {
        case all = "All"
        case errors = "Errors"
        case warnings = "Warnings"
        case log = "Log"
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            content
        }
    }

    private var header: some View {
        HStack(spacing: DS.Spacing.md) {
            ForEach(DiagnosticTab.allCases, id: \.self) { tab in
                Button(action: { selectedDiagTab = tab }) {
                    HStack(spacing: DS.Spacing.xxs) {
                        Text(tab.rawValue)
                            .font(.system(size: DS.FontSize.small, weight: selectedDiagTab == tab ? .semibold : .regular))
                        if tab == .errors && appState.buildState.errorCount > 0 {
                            Badge(count: appState.buildState.errorCount, color: .red)
                        }
                        if tab == .warnings && appState.buildState.warningCount > 0 {
                            Badge(count: appState.buildState.warningCount, color: .orange)
                        }
                    }
                }
                .buttonStyle(.plain)
                .foregroundColor(selectedDiagTab == tab ? .accentColor : .secondary)
            }

            Spacer()

            if appState.buildState.isCompiling {
                ProgressView()
                    .scaleEffect(0.5)
                    .frame(width: 14, height: 14)
                Text(appState.buildState.currentStep)
                    .font(.system(size: DS.FontSize.tiny))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            HStack(spacing: DS.Spacing.xxs) {
                Button(action: { appState.navigateToPreviousError() }) {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 10, weight: .bold))
                }
                .buttonStyle(.plain)
                .foregroundColor(.secondary)
                .disabled(appState.buildState.errorCount == 0)
                .help("Previous Error")

                Button(action: { appState.navigateToNextError() }) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                }
                .buttonStyle(.plain)
                .foregroundColor(.secondary)
                .disabled(appState.buildState.errorCount == 0)
                .help("Next Error")
            }

            Button(action: { appState.buildState.reset(); appState.buildState.diagnostics = [] }) {
                Image(systemName: "trash")
                    .font(.system(size: DS.FontSize.small))
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            .help("Clear")
        }
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.xs)
        .background(Color(nsColor: .controlBackgroundColor))
    }

    @ViewBuilder
    private var content: some View {
        switch selectedDiagTab {
        case .all:
            diagnosticsList(appState.buildState.diagnostics)
        case .errors:
            diagnosticsList(appState.buildState.diagnostics.filter { $0.severity == .error })
        case .warnings:
            diagnosticsList(appState.buildState.diagnostics.filter { $0.severity == .warning || $0.severity == .badbox })
        case .log:
            logView
        }
    }

    private func diagnosticsList(_ items: [Diagnostic]) -> some View {
        Group {
            if items.isEmpty {
                EmptyStateView(
                    selectedDiagTab == .all ? "No diagnostics" : "No \(selectedDiagTab.rawValue.lowercased())",
                    icon: "checkmark.circle"
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(items) { diag in
                            DiagnosticRow(diagnostic: diag) {
                                appState.navigateToDiagnostic(diag)
                            }
                            Divider().padding(.leading, DS.Spacing.xxxl)
                        }
                    }
                }
            }
        }
    }

    private var logView: some View {
        ScrollView {
            Text(appState.buildState.rawLog.isEmpty ? "No build log yet. Press Cmd+B to compile." : appState.buildState.rawLog)
                .font(.system(size: DS.FontSize.tiny, design: .monospaced))
                .foregroundColor(appState.buildState.rawLog.isEmpty ? .secondary : .primary)
                .textSelection(.enabled)
                .padding(DS.Spacing.sm)
                .frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }
}

struct DiagnosticRow: View {
    let diagnostic: Diagnostic
    let onTap: () -> Void
    @State private var isHovering = false

    var body: some View {
        HStack(alignment: .top, spacing: DS.Spacing.sm) {
            Image(systemName: diagnostic.severityIcon)
                .font(.system(size: DS.FontSize.small))
                .foregroundColor(colorForSeverity)
                .frame(width: 16)

            VStack(alignment: .leading, spacing: DS.Spacing.xxxs) {
                Text(diagnostic.shortMessage)
                    .font(.system(size: DS.FontSize.small))
                    .lineLimit(3)
                    .foregroundColor(.primary)

                HStack(spacing: DS.Spacing.sm) {
                    if let file = diagnostic.file {
                        HStack(spacing: DS.Spacing.xxxs) {
                            Image(systemName: "doc.text")
                                .font(.system(size: 8))
                            Text(file)
                                .lineLimit(1)
                        }
                        .font(.system(size: DS.FontSize.micro, design: .monospaced))
                        .foregroundColor(.secondary)
                    }
                    if let line = diagnostic.line {
                        Text("line \(line)")
                            .font(.system(size: DS.FontSize.micro, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()
        }
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.sm)
        .contentShape(Rectangle())
        .background(isHovering ? Color.accentColor.opacity(0.05) : Color.clear)
        .onTapGesture(perform: onTap)
        .onHover { isHovering = $0 }
    }

    private var colorForSeverity: Color {
        switch diagnostic.severity {
        case .error: return .red
        case .warning: return .orange
        case .badbox: return .yellow
        case .info: return .blue
        }
    }
}
