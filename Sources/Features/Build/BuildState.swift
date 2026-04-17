import Foundation

class BuildState: ObservableObject {
    @Published var isCompiling: Bool = false
    @Published var diagnostics: [Diagnostic] = []
    @Published var rawLog: String = ""
    @Published var pdfURL: URL?
    @Published var lastPdfURL: URL?
    @Published var currentStep: String = ""
    @Published var elapsedTime: TimeInterval = 0
    @Published var lastCompileSuccess: Bool?
    @Published var progress: Double = 0

    var errorCount: Int {
        diagnostics.filter { $0.severity == .error }.count
    }

    var warningCount: Int {
        diagnostics.filter { $0.severity == .warning }.count
    }

    var badboxCount: Int {
        diagnostics.filter { $0.severity == .badbox }.count
    }

    func reset() {
        diagnostics = []
        rawLog = ""
        currentStep = ""
        elapsedTime = 0
        progress = 0
    }

    func appendLog(_ text: String) {
        rawLog += text
    }
}
