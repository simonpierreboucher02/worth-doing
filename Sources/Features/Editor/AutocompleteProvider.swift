import Foundation

struct CompletionItem: Identifiable {
    let id = UUID()
    let label: String
    let insertText: String
    let detail: String?
    let kind: CompletionKind

    enum CompletionKind {
        case command
        case environment
        case reference
        case citation
        case snippet
    }
}

struct AutocompleteProvider {

    static let commonCommands: [CompletionItem] = [
        CompletionItem(label: "\\section", insertText: "\\section{}", detail: "Section heading", kind: .command),
        CompletionItem(label: "\\subsection", insertText: "\\subsection{}", detail: "Subsection heading", kind: .command),
        CompletionItem(label: "\\subsubsection", insertText: "\\subsubsection{}", detail: "Subsubsection heading", kind: .command),
        CompletionItem(label: "\\chapter", insertText: "\\chapter{}", detail: "Chapter heading", kind: .command),
        CompletionItem(label: "\\part", insertText: "\\part{}", detail: "Part heading", kind: .command),
        CompletionItem(label: "\\textbf", insertText: "\\textbf{}", detail: "Bold text", kind: .command),
        CompletionItem(label: "\\textit", insertText: "\\textit{}", detail: "Italic text", kind: .command),
        CompletionItem(label: "\\texttt", insertText: "\\texttt{}", detail: "Monospaced text", kind: .command),
        CompletionItem(label: "\\emph", insertText: "\\emph{}", detail: "Emphasized text", kind: .command),
        CompletionItem(label: "\\underline", insertText: "\\underline{}", detail: "Underlined text", kind: .command),
        CompletionItem(label: "\\label", insertText: "\\label{}", detail: "Label", kind: .command),
        CompletionItem(label: "\\ref", insertText: "\\ref{}", detail: "Reference", kind: .command),
        CompletionItem(label: "\\eqref", insertText: "\\eqref{}", detail: "Equation reference", kind: .command),
        CompletionItem(label: "\\cite", insertText: "\\cite{}", detail: "Citation", kind: .command),
        CompletionItem(label: "\\footnote", insertText: "\\footnote{}", detail: "Footnote", kind: .command),
        CompletionItem(label: "\\includegraphics", insertText: "\\includegraphics[width=\\textwidth]{}", detail: "Include image", kind: .command),
        CompletionItem(label: "\\usepackage", insertText: "\\usepackage{}", detail: "Use package", kind: .command),
        CompletionItem(label: "\\documentclass", insertText: "\\documentclass{}", detail: "Document class", kind: .command),
        CompletionItem(label: "\\input", insertText: "\\input{}", detail: "Input file", kind: .command),
        CompletionItem(label: "\\include", insertText: "\\include{}", detail: "Include file", kind: .command),
        CompletionItem(label: "\\bibliography", insertText: "\\bibliography{}", detail: "Bibliography", kind: .command),
        CompletionItem(label: "\\bibliographystyle", insertText: "\\bibliographystyle{}", detail: "Bibliography style", kind: .command),
        CompletionItem(label: "\\frac", insertText: "\\frac{}{}", detail: "Fraction", kind: .command),
        CompletionItem(label: "\\sqrt", insertText: "\\sqrt{}", detail: "Square root", kind: .command),
        CompletionItem(label: "\\sum", insertText: "\\sum_{}", detail: "Summation", kind: .command),
        CompletionItem(label: "\\int", insertText: "\\int_{}", detail: "Integral", kind: .command),
        CompletionItem(label: "\\lim", insertText: "\\lim_{}", detail: "Limit", kind: .command),
        CompletionItem(label: "\\prod", insertText: "\\prod_{}", detail: "Product", kind: .command),
        CompletionItem(label: "\\infty", insertText: "\\infty", detail: "Infinity", kind: .command),
        CompletionItem(label: "\\partial", insertText: "\\partial", detail: "Partial derivative", kind: .command),
        CompletionItem(label: "\\nabla", insertText: "\\nabla", detail: "Nabla", kind: .command),
        CompletionItem(label: "\\alpha", insertText: "\\alpha", detail: "Alpha", kind: .command),
        CompletionItem(label: "\\beta", insertText: "\\beta", detail: "Beta", kind: .command),
        CompletionItem(label: "\\gamma", insertText: "\\gamma", detail: "Gamma", kind: .command),
        CompletionItem(label: "\\delta", insertText: "\\delta", detail: "Delta", kind: .command),
        CompletionItem(label: "\\epsilon", insertText: "\\epsilon", detail: "Epsilon", kind: .command),
        CompletionItem(label: "\\theta", insertText: "\\theta", detail: "Theta", kind: .command),
        CompletionItem(label: "\\lambda", insertText: "\\lambda", detail: "Lambda", kind: .command),
        CompletionItem(label: "\\mu", insertText: "\\mu", detail: "Mu", kind: .command),
        CompletionItem(label: "\\sigma", insertText: "\\sigma", detail: "Sigma", kind: .command),
        CompletionItem(label: "\\omega", insertText: "\\omega", detail: "Omega", kind: .command),
        CompletionItem(label: "\\pi", insertText: "\\pi", detail: "Pi", kind: .command),
        CompletionItem(label: "\\phi", insertText: "\\phi", detail: "Phi", kind: .command),
    ]

    static let commonEnvironments: [CompletionItem] = [
        CompletionItem(label: "equation", insertText: "\\begin{equation}\n\n\\end{equation}", detail: "Numbered equation", kind: .environment),
        CompletionItem(label: "equation*", insertText: "\\begin{equation*}\n\n\\end{equation*}", detail: "Unnumbered equation", kind: .environment),
        CompletionItem(label: "align", insertText: "\\begin{align}\n\n\\end{align}", detail: "Aligned equations", kind: .environment),
        CompletionItem(label: "align*", insertText: "\\begin{align*}\n\n\\end{align*}", detail: "Unnumbered aligned equations", kind: .environment),
        CompletionItem(label: "figure", insertText: "\\begin{figure}[htbp]\n    \\centering\n    \\includegraphics[width=\\textwidth]{}\n    \\caption{}\n    \\label{fig:}\n\\end{figure}", detail: "Figure float", kind: .environment),
        CompletionItem(label: "table", insertText: "\\begin{table}[htbp]\n    \\centering\n    \\caption{}\n    \\label{tab:}\n    \\begin{tabular}{lll}\n        \\hline\n         &  &  \\\\\n        \\hline\n    \\end{tabular}\n\\end{table}", detail: "Table float", kind: .environment),
        CompletionItem(label: "itemize", insertText: "\\begin{itemize}\n    \\item \n\\end{itemize}", detail: "Bulleted list", kind: .environment),
        CompletionItem(label: "enumerate", insertText: "\\begin{enumerate}\n    \\item \n\\end{enumerate}", detail: "Numbered list", kind: .environment),
        CompletionItem(label: "description", insertText: "\\begin{description}\n    \\item[] \n\\end{description}", detail: "Description list", kind: .environment),
        CompletionItem(label: "verbatim", insertText: "\\begin{verbatim}\n\n\\end{verbatim}", detail: "Verbatim text", kind: .environment),
        CompletionItem(label: "abstract", insertText: "\\begin{abstract}\n\n\\end{abstract}", detail: "Abstract", kind: .environment),
        CompletionItem(label: "theorem", insertText: "\\begin{theorem}\n\n\\end{theorem}", detail: "Theorem", kind: .environment),
        CompletionItem(label: "proof", insertText: "\\begin{proof}\n\n\\end{proof}", detail: "Proof", kind: .environment),
        CompletionItem(label: "lemma", insertText: "\\begin{lemma}\n\n\\end{lemma}", detail: "Lemma", kind: .environment),
        CompletionItem(label: "definition", insertText: "\\begin{definition}\n\n\\end{definition}", detail: "Definition", kind: .environment),
        CompletionItem(label: "frame", insertText: "\\begin{frame}{Title}\n\n\\end{frame}", detail: "Beamer frame", kind: .environment),
        CompletionItem(label: "minipage", insertText: "\\begin{minipage}{0.5\\textwidth}\n\n\\end{minipage}", detail: "Minipage", kind: .environment),
    ]

    func completions(for prefix: String, labels: [LabelItem] = [], citations: [CitationItem] = []) -> [CompletionItem] {
        var results: [CompletionItem] = []

        if prefix.hasPrefix("\\begin{") {
            let envPrefix = String(prefix.dropFirst(7))
            results = Self.commonEnvironments.filter {
                envPrefix.isEmpty || $0.label.lowercased().hasPrefix(envPrefix.lowercased())
            }
        } else if prefix.hasPrefix("\\ref{") || prefix.hasPrefix("\\eqref{") || prefix.hasPrefix("\\pageref{") {
            let refPrefix = prefix.components(separatedBy: "{").last ?? ""
            results = labels.map {
                CompletionItem(label: $0.name, insertText: $0.name, detail: "Label at line \($0.line)", kind: .reference)
            }.filter {
                refPrefix.isEmpty || $0.label.lowercased().hasPrefix(refPrefix.lowercased())
            }
        } else if prefix.hasPrefix("\\cite") && prefix.contains("{") {
            let citePrefix = prefix.components(separatedBy: "{").last ?? ""
            results = citations.map {
                CompletionItem(label: $0.key, insertText: $0.key, detail: $0.title ?? $0.key, kind: .citation)
            }.filter {
                citePrefix.isEmpty || $0.label.lowercased().hasPrefix(citePrefix.lowercased())
            }
        } else if prefix.hasPrefix("\\") {
            results = Self.commonCommands.filter {
                $0.label.lowercased().hasPrefix(prefix.lowercased())
            }
        }

        return Array(results.prefix(20))
    }
}
