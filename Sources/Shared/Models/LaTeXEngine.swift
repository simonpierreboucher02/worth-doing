import Foundation

enum LaTeXEngine: String, CaseIterable, Codable, Identifiable {
    case pdflatex
    case xelatex
    case lualatex
    case latexmk

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .pdflatex: return "pdfLaTeX"
        case .xelatex: return "XeLaTeX"
        case .lualatex: return "LuaLaTeX"
        case .latexmk: return "latexmk"
        }
    }

    var binaryName: String {
        return rawValue
    }

    func locateBinary() -> String? {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/which")
        process.arguments = [binaryName]
        process.standardOutput = pipe
        process.standardError = Pipe()
        do {
            try process.run()
            process.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let path = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
            return path?.isEmpty == false ? path : nil
        } catch {
            return nil
        }
    }

    static func availableEngines() -> [LaTeXEngine] {
        return allCases.filter { $0.locateBinary() != nil }
    }
}

enum BibliographyTool: String, CaseIterable, Codable, Identifiable {
    case bibtex
    case biber

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .bibtex: return "BibTeX"
        case .biber: return "Biber"
        }
    }
}
