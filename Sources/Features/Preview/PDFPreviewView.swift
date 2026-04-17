import SwiftUI
import PDFKit
import AppKit

struct PDFPreviewView: NSViewRepresentable {
    let pdfURL: URL?
    @Binding var currentPage: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.displaysPageBreaks = true
        pdfView.interpolationQuality = .high

        let isDark = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        pdfView.backgroundColor = isDark ? NSColor(white: 0.18, alpha: 1.0) : NSColor(white: 0.85, alpha: 1.0)

        context.coordinator.pdfView = pdfView
        loadPDF(into: pdfView, context: context)
        return pdfView
    }

    func updateNSView(_ pdfView: PDFView, context: Context) {
        if let url = pdfURL {
            let currentURL = context.coordinator.currentURL
            if currentURL != url || shouldReload(url: url, lastModified: context.coordinator.lastModified) {
                loadPDF(into: pdfView, context: context)
            }
        } else if pdfView.document != nil {
            pdfView.document = nil
            context.coordinator.currentURL = nil
        }
    }

    private func loadPDF(into pdfView: PDFView, context: Context) {
        guard let url = pdfURL else { return }

        let savedPage = pdfView.currentPage
        let savedPoint = savedPage.flatMap { pdfView.convert(pdfView.bounds.origin, to: $0) }

        if let document = PDFDocument(url: url) {
            pdfView.document = document
            context.coordinator.currentURL = url
            context.coordinator.lastModified = fileModificationDate(url)

            if let savedPage = savedPage, let savedPoint = savedPoint {
                let pageIndex = document.index(for: savedPage)
                if pageIndex < document.pageCount, let page = document.page(at: pageIndex) {
                    pdfView.go(to: PDFDestination(page: page, at: savedPoint))
                }
            }
        }
    }

    private func shouldReload(url: URL, lastModified: Date?) -> Bool {
        guard let last = lastModified else { return true }
        guard let current = fileModificationDate(url) else { return false }
        return current > last
    }

    private func fileModificationDate(_ url: URL) -> Date? {
        try? FileManager.default.attributesOfItem(atPath: url.path)[.modificationDate] as? Date
    }

    class Coordinator {
        var parent: PDFPreviewView
        var pdfView: PDFView?
        var currentURL: URL?
        var lastModified: Date?

        init(_ parent: PDFPreviewView) {
            self.parent = parent
        }
    }
}

struct PDFPreviewContainerView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage: Int = 0

    var pdfURL: URL? {
        appState.buildState.pdfURL ?? appState.buildState.lastPdfURL
    }

    var body: some View {
        VStack(spacing: 0) {
            previewToolbar
            Divider()

            if let url = pdfURL {
                PDFPreviewView(pdfURL: url, currentPage: $currentPage)
            } else {
                emptyPreview
            }
        }
    }

    private var previewToolbar: some View {
        PanelHeader("Preview", icon: "doc.richtext") {
            AnyView(
                HStack(spacing: DS.Spacing.xs) {
                    if pdfURL != nil {
                        Button(action: openInExternalViewer) {
                            Image(systemName: "arrow.up.forward.square")
                                .font(.system(size: DS.FontSize.small))
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(.secondary)
                        .help("Open in Preview.app")
                    }
                }
            )
        }
    }

    private var emptyPreview: some View {
        EmptyStateView("No PDF to preview", icon: "doc.richtext",
                       subtitle: "Compile your document (Cmd+B) to see the preview",
                       actionLabel: appState.project != nil ? "Compile Now" : nil,
                       action: appState.project != nil ? { appState.compile() } : nil)
    }

    private func openInExternalViewer() {
        guard let url = pdfURL else { return }
        NSWorkspace.shared.open(url)
    }
}
