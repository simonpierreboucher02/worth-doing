import Foundation

struct LogParser {

    func parse(_ log: String) -> [Diagnostic] {
        var diagnostics: [Diagnostic] = []

        let lines = log.components(separatedBy: .newlines)
        var i = 0

        while i < lines.count {
            let line = lines[i]

            if let diag = parseFileLineError(line) {
                diagnostics.append(diag)
            } else if let diag = parseLaTeXError(line, lines: lines, index: i) {
                diagnostics.append(diag)
            } else if let diag = parseWarning(line) {
                diagnostics.append(diag)
            } else if let diag = parseBadBox(line) {
                diagnostics.append(diag)
            } else if let diag = parseMissingReference(line) {
                diagnostics.append(diag)
            } else if let diag = parseMissingCitation(line) {
                diagnostics.append(diag)
            }

            i += 1
        }

        return diagnostics
    }

    private func parseFileLineError(_ line: String) -> Diagnostic? {
        let pattern = #"^(.+):(\d+):\s*(.+)$"#
        guard let match = line.range(of: pattern, options: .regularExpression) else { return nil }

        let text = String(line[match])
        let components = text.split(separator: ":", maxSplits: 2)
        guard components.count >= 3 else { return nil }

        let file = String(components[0])
        let lineNum = Int(components[1])
        let message = String(components[2]).trimmingCharacters(in: .whitespaces)

        let severity: DiagnosticSeverity = message.lowercased().contains("error") ? .error : .warning

        return Diagnostic(severity: severity, message: message, file: file, line: lineNum)
    }

    private func parseLaTeXError(_ line: String, lines: [String], index: Int) -> Diagnostic? {
        guard line.hasPrefix("! ") else { return nil }
        let message = String(line.dropFirst(2))

        var file: String?
        var lineNum: Int?

        if index + 1 < lines.count {
            let nextLine = lines[index + 1]
            let linePattern = #"l\.(\d+)"#
            if let match = nextLine.range(of: linePattern, options: .regularExpression) {
                let numStr = nextLine[match].dropFirst(2)
                lineNum = Int(numStr)
            }
        }

        for j in stride(from: index - 1, through: max(0, index - 20), by: -1) {
            let prevLine = lines[j]
            if let openParen = prevLine.range(of: #"\(\.?/[^\)]+\.(tex|sty|cls)"#, options: .regularExpression) {
                var path = String(prevLine[openParen])
                if path.hasPrefix("(") { path = String(path.dropFirst()) }
                file = path
                break
            }
        }

        return Diagnostic(severity: .error, message: message, file: file, line: lineNum)
    }

    private func parseWarning(_ line: String) -> Diagnostic? {
        let patterns: [(String, DiagnosticSeverity)] = [
            (#"LaTeX Warning:\s*(.+)"#, .warning),
            (#"Package (\w+) Warning:\s*(.+)"#, .warning),
            (#"Class (\w+) Warning:\s*(.+)"#, .warning),
        ]

        for (pattern, severity) in patterns {
            if let match = line.range(of: pattern, options: .regularExpression) {
                let message = String(line[match])

                var lineNum: Int?
                let linePattern = #"on input line (\d+)"#
                if let lineMatch = line.range(of: linePattern, options: .regularExpression) {
                    let numRange = line[lineMatch]
                    let numStr = numRange.split(separator: " ").last ?? ""
                    lineNum = Int(numStr)
                }

                return Diagnostic(severity: severity, message: message, line: lineNum)
            }
        }

        return nil
    }

    private func parseBadBox(_ line: String) -> Diagnostic? {
        let patterns = [
            #"Overfull \\[hv]box"#,
            #"Underfull \\[hv]box"#,
        ]

        for pattern in patterns {
            if line.range(of: pattern, options: .regularExpression) != nil {
                var lineNum: Int?
                let linePattern = #"at lines? (\d+)"#
                if let lineMatch = line.range(of: linePattern, options: .regularExpression) {
                    let numStr = line[lineMatch].split(separator: " ").last ?? ""
                    lineNum = Int(numStr)
                }

                return Diagnostic(severity: .badbox, message: line.trimmingCharacters(in: .whitespaces), line: lineNum)
            }
        }

        return nil
    }

    private func parseMissingReference(_ line: String) -> Diagnostic? {
        let pattern = #"LaTeX Warning: Reference `([^']+)' on page \d+ undefined"#
        guard line.range(of: pattern, options: .regularExpression) != nil else { return nil }
        return Diagnostic(severity: .warning, message: line.trimmingCharacters(in: .whitespaces))
    }

    private func parseMissingCitation(_ line: String) -> Diagnostic? {
        let pattern = #"LaTeX Warning: Citation `([^']+)' on page \d+ undefined"#
        guard line.range(of: pattern, options: .regularExpression) != nil else { return nil }
        return Diagnostic(severity: .warning, message: line.trimmingCharacters(in: .whitespaces))
    }
}
