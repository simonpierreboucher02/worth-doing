import AppKit
import Foundation

final class LaTeXSyntaxHighlighter {

    struct Theme {
        let command: NSColor
        let environment: NSColor
        let comment: NSColor
        let math: NSColor
        let braces: NSColor
        let bracket: NSColor
        let string: NSColor
        let reference: NSColor
        let text: NSColor
        let background: NSColor
        let currentLine: NSColor
        let selection: NSColor

        static var light: Theme {
            Theme(
                command: NSColor(red: 0.0, green: 0.2, blue: 0.7, alpha: 1.0),
                environment: NSColor(red: 0.6, green: 0.0, blue: 0.6, alpha: 1.0),
                comment: NSColor(red: 0.35, green: 0.45, blue: 0.35, alpha: 1.0),
                math: NSColor(red: 0.75, green: 0.25, blue: 0.0, alpha: 1.0),
                braces: NSColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0),
                bracket: NSColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1.0),
                string: NSColor(red: 0.7, green: 0.1, blue: 0.1, alpha: 1.0),
                reference: NSColor(red: 0.0, green: 0.5, blue: 0.0, alpha: 1.0),
                text: NSColor(red: 0.05, green: 0.05, blue: 0.05, alpha: 1.0),
                background: NSColor(red: 1.0, green: 1.0, blue: 0.98, alpha: 1.0),
                currentLine: NSColor(red: 0.94, green: 0.95, blue: 0.97, alpha: 1.0),
                selection: NSColor.selectedTextBackgroundColor
            )
        }

        static var dark: Theme {
            Theme(
                command: NSColor(red: 0.45, green: 0.72, blue: 1.0, alpha: 1.0),
                environment: NSColor(red: 0.85, green: 0.55, blue: 0.95, alpha: 1.0),
                comment: NSColor(red: 0.55, green: 0.6, blue: 0.55, alpha: 1.0),
                math: NSColor(red: 1.0, green: 0.75, blue: 0.3, alpha: 1.0),
                braces: NSColor(red: 0.78, green: 0.78, blue: 0.78, alpha: 1.0),
                bracket: NSColor(red: 0.65, green: 0.65, blue: 0.65, alpha: 1.0),
                string: NSColor(red: 0.95, green: 0.5, blue: 0.5, alpha: 1.0),
                reference: NSColor(red: 0.45, green: 0.85, blue: 0.45, alpha: 1.0),
                text: NSColor(red: 0.93, green: 0.93, blue: 0.91, alpha: 1.0),
                background: NSColor(red: 0.11, green: 0.12, blue: 0.14, alpha: 1.0),
                currentLine: NSColor(red: 0.16, green: 0.17, blue: 0.20, alpha: 1.0),
                selection: NSColor.selectedTextBackgroundColor
            )
        }

        static func current(for appearance: NSAppearance?) -> Theme {
            let isDark = appearance?.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return isDark ? .dark : .light
        }
    }

    struct HighlightRule {
        let pattern: String
        let color: (Theme) -> NSColor
        let options: NSRegularExpression.Options

        init(_ pattern: String, color: @escaping (Theme) -> NSColor, options: NSRegularExpression.Options = []) {
            self.pattern = pattern
            self.color = color
            self.options = options
        }
    }

    static let latexRules: [HighlightRule] = [
        HighlightRule(#"%[^\n]*"#, color: { $0.comment }),
        HighlightRule(#"\$\$[^$]*\$\$"#, color: { $0.math }),
        HighlightRule(#"\$[^$\n]*\$"#, color: { $0.math }),
        HighlightRule(#"\\begin\{[^}]*\}"#, color: { $0.environment }),
        HighlightRule(#"\\end\{[^}]*\}"#, color: { $0.environment }),
        HighlightRule(#"\\(?:ref|eqref|pageref|nameref|autoref|cref|Cref|label)\{[^}]*\}"#, color: { $0.reference }),
        HighlightRule(#"\\(?:cite|citep|citet|citea|citeauthor|citeyear|parencite|textcite|autocite)\*?(?:\[[^\]]*\])*\{[^}]*\}"#, color: { $0.reference }),
        HighlightRule(#"\\[a-zA-Z@]+"#, color: { $0.command }),
        HighlightRule(#"[{}]"#, color: { $0.braces }),
        HighlightRule(#"[\[\]]"#, color: { $0.bracket }),
    ]

    static let bibtexRules: [HighlightRule] = [
        HighlightRule(#"%[^\n]*"#, color: { $0.comment }),
        HighlightRule(#"@\w+"#, color: { $0.command }),
        HighlightRule(#"\b\w+\s*="#, color: { $0.environment }),
        HighlightRule(#""[^"]*""#, color: { $0.string }),
        HighlightRule(#"[{}]"#, color: { $0.braces }),
    ]

    private var compiledRules: [(regex: NSRegularExpression, color: (Theme) -> NSColor)] = []

    init(fileType: FileType = .latex) {
        let rules = fileType == .bibtex ? Self.bibtexRules : Self.latexRules
        for rule in rules {
            if let regex = try? NSRegularExpression(pattern: rule.pattern, options: rule.options) {
                compiledRules.append((regex: regex, color: rule.color))
            }
        }
    }

    enum FileType {
        case latex
        case bibtex
    }

    func highlight(_ textStorage: NSTextStorage, in range: NSRange, theme: Theme, font: NSFont) {
        let string = textStorage.string as NSString
        let effectiveRange = NSRange(location: max(0, range.location), length: min(range.length, string.length - range.location))

        textStorage.beginEditing()

        textStorage.addAttributes([
            .foregroundColor: theme.text,
            .font: font,
        ], range: effectiveRange)

        for rule in compiledRules {
            rule.regex.enumerateMatches(in: string as String, options: [], range: effectiveRange) { match, _, _ in
                guard let matchRange = match?.range else { return }
                textStorage.addAttribute(.foregroundColor, value: rule.color(theme), range: matchRange)
            }
        }

        textStorage.endEditing()
    }

    func highlightFull(_ textStorage: NSTextStorage, theme: Theme, font: NSFont) {
        let fullRange = NSRange(location: 0, length: textStorage.length)
        highlight(textStorage, in: fullRange, theme: theme, font: font)
    }
}
