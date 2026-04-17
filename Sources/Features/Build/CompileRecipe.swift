import Foundation

struct CompileStep {
    let binary: String
    let arguments: [String]
    let description: String
}

struct CompileRecipe: Identifiable {
    let id: String
    let name: String
    let steps: [CompileStep]

    static func recipe(for engine: LaTeXEngine, mainFile: String, bibTool: BibliographyTool? = nil, useBib: Bool = false) -> CompileRecipe {
        let baseName = (mainFile as NSString).deletingPathExtension

        switch engine {
        case .latexmk:
            return CompileRecipe(
                id: "latexmk",
                name: "latexmk (automatic)",
                steps: [
                    CompileStep(
                        binary: "latexmk",
                        arguments: ["-pdf", "-interaction=nonstopmode", "-synctex=1", "-file-line-error", mainFile],
                        description: "Running latexmk"
                    )
                ]
            )
        case .pdflatex:
            return buildRecipe(engineBinary: "pdflatex", mainFile: mainFile, baseName: baseName, bibTool: bibTool, useBib: useBib, id: "pdflatex", name: "pdfLaTeX")
        case .xelatex:
            return buildRecipe(engineBinary: "xelatex", mainFile: mainFile, baseName: baseName, bibTool: bibTool, useBib: useBib, id: "xelatex", name: "XeLaTeX")
        case .lualatex:
            return buildRecipe(engineBinary: "lualatex", mainFile: mainFile, baseName: baseName, bibTool: bibTool, useBib: useBib, id: "lualatex", name: "LuaLaTeX")
        }
    }

    private static let engineArgs = ["-interaction=nonstopmode", "-file-line-error", "-synctex=1"]

    private static func buildRecipe(engineBinary: String, mainFile: String, baseName: String, bibTool: BibliographyTool?, useBib: Bool, id: String, name: String) -> CompileRecipe {
        var steps: [CompileStep] = []

        steps.append(CompileStep(
            binary: engineBinary,
            arguments: engineArgs + [mainFile],
            description: "\(name) — pass 1"
        ))

        if useBib, let bibTool = bibTool {
            steps.append(CompileStep(
                binary: bibTool.rawValue,
                arguments: [baseName],
                description: "\(bibTool.displayName)"
            ))
            steps.append(CompileStep(
                binary: engineBinary,
                arguments: engineArgs + [mainFile],
                description: "\(name) — pass 2 (resolve references)"
            ))
        }

        steps.append(CompileStep(
            binary: engineBinary,
            arguments: engineArgs + [mainFile],
            description: "\(name) — final pass"
        ))

        return CompileRecipe(id: id, name: name, steps: steps)
    }
}
