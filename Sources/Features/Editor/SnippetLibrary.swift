import Foundation

struct Snippet: Identifiable {
    let id: String
    let name: String
    let category: String
    let content: String
    let description: String
}

struct SnippetLibrary {

    static let snippets: [Snippet] = [
        Snippet(id: "fig", name: "Figure", category: "Floats",
                content: """
                \\begin{figure}[htbp]
                    \\centering
                    \\includegraphics[width=0.8\\textwidth]{figures/}
                    \\caption{}
                    \\label{fig:}
                \\end{figure}
                """,
                description: "Figure with caption and label"),

        Snippet(id: "tab", name: "Table", category: "Floats",
                content: """
                \\begin{table}[htbp]
                    \\centering
                    \\caption{}
                    \\label{tab:}
                    \\begin{tabular}{lcc}
                        \\hline
                        Column 1 & Column 2 & Column 3 \\\\
                        \\hline
                        Data 1 & Data 2 & Data 3 \\\\
                        \\hline
                    \\end{tabular}
                \\end{table}
                """,
                description: "Table with caption and label"),

        Snippet(id: "eq", name: "Equation", category: "Math",
                content: """
                \\begin{equation}
                    \\label{eq:}
                \\end{equation}
                """,
                description: "Numbered equation"),

        Snippet(id: "align", name: "Align", category: "Math",
                content: """
                \\begin{align}
                    a &= b + c \\\\
                    d &= e + f
                \\end{align}
                """,
                description: "Aligned equations"),

        Snippet(id: "matrix", name: "Matrix", category: "Math",
                content: """
                \\begin{pmatrix}
                    a & b \\\\
                    c & d
                \\end{pmatrix}
                """,
                description: "Parenthesized matrix"),

        Snippet(id: "cases", name: "Cases", category: "Math",
                content: """
                \\begin{cases}
                    x & \\text{if } x \\geq 0 \\\\
                    -x & \\text{if } x < 0
                \\end{cases}
                """,
                description: "Piecewise function"),

        Snippet(id: "enum", name: "Enumerate", category: "Lists",
                content: """
                \\begin{enumerate}
                    \\item First item
                    \\item Second item
                    \\item Third item
                \\end{enumerate}
                """,
                description: "Numbered list"),

        Snippet(id: "itemize", name: "Itemize", category: "Lists",
                content: """
                \\begin{itemize}
                    \\item First item
                    \\item Second item
                    \\item Third item
                \\end{itemize}
                """,
                description: "Bulleted list"),

        Snippet(id: "thm", name: "Theorem", category: "Theorems",
                content: """
                \\begin{theorem}
                \\label{thm:}

                \\end{theorem}
                """,
                description: "Theorem environment"),

        Snippet(id: "proof", name: "Proof", category: "Theorems",
                content: """
                \\begin{proof}

                \\end{proof}
                """,
                description: "Proof environment"),

        Snippet(id: "def", name: "Definition", category: "Theorems",
                content: """
                \\begin{definition}
                \\label{def:}

                \\end{definition}
                """,
                description: "Definition environment"),

        Snippet(id: "lem", name: "Lemma", category: "Theorems",
                content: """
                \\begin{lemma}
                \\label{lem:}

                \\end{lemma}
                """,
                description: "Lemma environment"),

        Snippet(id: "frame", name: "Beamer Frame", category: "Beamer",
                content: """
                \\begin{frame}{Frame Title}

                \\end{frame}
                """,
                description: "Beamer slide frame"),

        Snippet(id: "cols", name: "Beamer Columns", category: "Beamer",
                content: """
                \\begin{columns}
                    \\begin{column}{0.5\\textwidth}
                        Left content
                    \\end{column}
                    \\begin{column}{0.5\\textwidth}
                        Right content
                    \\end{column}
                \\end{columns}
                """,
                description: "Two-column layout for Beamer"),

        Snippet(id: "minipage", name: "Minipage", category: "Layout",
                content: """
                \\begin{minipage}[t]{0.48\\textwidth}

                \\end{minipage}
                \\hfill
                \\begin{minipage}[t]{0.48\\textwidth}

                \\end{minipage}
                """,
                description: "Side-by-side minipages"),

        Snippet(id: "lstlisting", name: "Code Listing", category: "Code",
                content: """
                \\begin{lstlisting}[language=, caption=, label=lst:]

                \\end{lstlisting}
                """,
                description: "Code listing with lstlisting"),

        Snippet(id: "tikz", name: "TikZ Picture", category: "Graphics",
                content: """
                \\begin{tikzpicture}
                    \\draw (0,0) -- (1,1);
                \\end{tikzpicture}
                """,
                description: "TikZ drawing environment"),
    ]

    static var categories: [String] {
        Array(Set(snippets.map { $0.category })).sorted()
    }

    static func snippets(for category: String) -> [Snippet] {
        snippets.filter { $0.category == category }
    }

    static func search(_ query: String) -> [Snippet] {
        let lower = query.lowercased()
        return snippets.filter {
            $0.name.lowercased().contains(lower) ||
            $0.description.lowercased().contains(lower) ||
            $0.id.lowercased().contains(lower)
        }
    }
}
