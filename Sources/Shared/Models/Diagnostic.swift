import Foundation

enum DiagnosticSeverity: String, Codable {
    case error
    case warning
    case badbox
    case info
}

struct Diagnostic: Identifiable, Codable {
    let id: UUID
    let severity: DiagnosticSeverity
    let message: String
    let file: String?
    let line: Int?
    let column: Int?

    init(severity: DiagnosticSeverity, message: String, file: String? = nil, line: Int? = nil, column: Int? = nil) {
        self.id = UUID()
        self.severity = severity
        self.message = message
        self.file = file
        self.line = line
        self.column = column
    }

    var severityIcon: String {
        switch severity {
        case .error: return "xmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .badbox: return "rectangle.dashed"
        case .info: return "info.circle"
        }
    }

    var shortMessage: String {
        let maxLength = 200
        if message.count > maxLength {
            return String(message.prefix(maxLength)) + "…"
        }
        return message
    }
}

struct CompileResult {
    let success: Bool
    let diagnostics: [Diagnostic]
    let rawLog: String
    let pdfURL: URL?
    let elapsedTime: TimeInterval
    let engineUsed: LaTeXEngine
}
