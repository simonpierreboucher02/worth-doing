import Foundation
import SwiftUI

class ProjectManager: ObservableObject {

    struct ProjectTemplate: Identifiable {
        let id: String
        let name: String
        let icon: String
        let description: String
        let content: String
    }

    static let templates: [ProjectTemplate] = [
        ProjectTemplate(
            id: "article",
            name: "Article",
            icon: "doc.text",
            description: "Standard academic article",
            content: """
            \\documentclass[12pt,a4paper]{article}
            \\usepackage[utf8]{inputenc}
            \\usepackage[T1]{fontenc}
            \\usepackage{amsmath,amssymb,amsthm}
            \\usepackage{graphicx}
            \\usepackage{hyperref}
            \\usepackage[margin=1in]{geometry}

            \\title{Title}
            \\author{Author}
            \\date{\\today}

            \\begin{document}

            \\maketitle

            \\begin{abstract}
            Your abstract here.
            \\end{abstract}

            \\section{Introduction}

            Your text here.

            \\section{Conclusion}

            \\bibliographystyle{plain}
            % \\bibliography{references}

            \\end{document}
            """
        ),
        ProjectTemplate(
            id: "report",
            name: "Report",
            icon: "doc.text.fill",
            description: "Technical or academic report",
            content: """
            \\documentclass[12pt,a4paper]{report}
            \\usepackage[utf8]{inputenc}
            \\usepackage[T1]{fontenc}
            \\usepackage{amsmath,amssymb}
            \\usepackage{graphicx}
            \\usepackage{hyperref}
            \\usepackage[margin=1in]{geometry}

            \\title{Report Title}
            \\author{Author}
            \\date{\\today}

            \\begin{document}

            \\maketitle
            \\tableofcontents

            \\chapter{Introduction}

            Your text here.

            \\chapter{Methods}

            \\chapter{Results}

            \\chapter{Conclusion}

            \\bibliographystyle{plain}
            % \\bibliography{references}

            \\end{document}
            """
        ),
        ProjectTemplate(
            id: "book",
            name: "Book",
            icon: "book.fill",
            description: "Book manuscript",
            content: """
            \\documentclass[12pt,a4paper]{book}
            \\usepackage[utf8]{inputenc}
            \\usepackage[T1]{fontenc}
            \\usepackage{amsmath,amssymb}
            \\usepackage{graphicx}
            \\usepackage{hyperref}
            \\usepackage[margin=1in]{geometry}

            \\title{Book Title}
            \\author{Author Name}
            \\date{\\today}

            \\begin{document}

            \\frontmatter
            \\maketitle
            \\tableofcontents

            \\mainmatter

            \\part{Part One}

            \\chapter{First Chapter}

            Your text here.

            \\chapter{Second Chapter}

            \\backmatter

            \\bibliographystyle{plain}
            % \\bibliography{references}

            \\end{document}
            """
        ),
        ProjectTemplate(
            id: "thesis",
            name: "Thesis",
            icon: "graduationcap.fill",
            description: "Master's or PhD thesis",
            content: """
            \\documentclass[12pt,a4paper,twoside]{report}
            \\usepackage[utf8]{inputenc}
            \\usepackage[T1]{fontenc}
            \\usepackage{amsmath,amssymb,amsthm}
            \\usepackage{graphicx}
            \\usepackage{hyperref}
            \\usepackage[margin=1in]{geometry}
            \\usepackage{setspace}
            \\usepackage{fancyhdr}

            \\onehalfspacing

            \\title{Thesis Title}
            \\author{Author Name}
            \\date{\\today}

            \\begin{document}

            \\maketitle

            \\begin{abstract}
            Your abstract here.
            \\end{abstract}

            \\tableofcontents
            \\listoffigures
            \\listoftables

            \\chapter{Introduction}

            \\chapter{Literature Review}

            \\chapter{Methodology}

            \\chapter{Results}

            \\chapter{Discussion}

            \\chapter{Conclusion}

            \\appendix
            \\chapter{Supplementary Material}

            \\bibliographystyle{plain}
            \\bibliography{references}

            \\end{document}
            """
        ),
        ProjectTemplate(
            id: "beamer",
            name: "Beamer Presentation",
            icon: "rectangle.on.rectangle",
            description: "Slide presentation",
            content: """
            \\documentclass{beamer}
            \\usetheme{Madrid}
            \\usecolortheme{default}
            \\usepackage[utf8]{inputenc}
            \\usepackage{amsmath,amssymb}
            \\usepackage{graphicx}

            \\title{Presentation Title}
            \\author{Author}
            \\institute{Institution}
            \\date{\\today}

            \\begin{document}

            \\begin{frame}
            \\titlepage
            \\end{frame}

            \\begin{frame}{Outline}
            \\tableofcontents
            \\end{frame}

            \\section{Introduction}

            \\begin{frame}{Introduction}
            \\begin{itemize}
                \\item First point
                \\item Second point
                \\item Third point
            \\end{itemize}
            \\end{frame}

            \\section{Main Content}

            \\begin{frame}{Main Content}
            Your content here.
            \\end{frame}

            \\section{Conclusion}

            \\begin{frame}{Conclusion}
            Summary and future work.
            \\end{frame}

            \\end{document}
            """
        ),
        ProjectTemplate(
            id: "blank",
            name: "Blank Document",
            icon: "doc",
            description: "Empty LaTeX document",
            content: """
            \\documentclass[12pt,a4paper]{article}
            \\usepackage[utf8]{inputenc}
            \\usepackage[T1]{fontenc}

            \\begin{document}

            \\end{document}
            """
        )
    ]

    func createProject(name: String, at parentURL: URL, template: ProjectTemplate) throws -> URL {
        let projectURL = parentURL.appendingPathComponent(name, isDirectory: true)
        let fm = FileManager.default

        try fm.createDirectory(at: projectURL, withIntermediateDirectories: true)

        let mainFileURL = projectURL.appendingPathComponent("main.tex")
        try template.content.write(to: mainFileURL, atomically: true, encoding: .utf8)

        let bibContent = """
        % Bibliography file
        % Add your BibTeX entries here

        """
        let bibURL = projectURL.appendingPathComponent("references.bib")
        try bibContent.write(to: bibURL, atomically: true, encoding: .utf8)

        try fm.createDirectory(at: projectURL.appendingPathComponent("figures"), withIntermediateDirectories: true)

        return projectURL
    }

    func openProjectPanel() -> URL? {
        let panel = NSOpenPanel()
        panel.title = "Open LaTeX Project"
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false

        guard panel.runModal() == .OK else { return nil }
        return panel.url
    }

    func selectSaveLocation(suggestedName: String) -> URL? {
        let panel = NSOpenPanel()
        panel.title = "Choose Location for New Project"
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        panel.prompt = "Choose"

        guard panel.runModal() == .OK else { return nil }
        return panel.url
    }
}
