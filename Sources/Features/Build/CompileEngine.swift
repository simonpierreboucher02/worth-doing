import Foundation
import Combine

class CompileEngine: ObservableObject {
    private var currentProcess: Process?
    private var isCancelled = false
    private let logParser = LogParser()
    private let compilationTimeout: TimeInterval = 120

    func compile(project: ProjectModel, buildState: BuildState) {
        guard let mainFileURL = project.mainFileURL else {
            DispatchQueue.main.async {
                buildState.diagnostics = [
                    Diagnostic(severity: .error, message: "No main .tex file set. Right-click a .tex file in the sidebar and choose \"Set as Main File\".")
                ]
                buildState.lastCompileSuccess = false
            }
            return
        }

        cancel()
        isCancelled = false

        DispatchQueue.main.async {
            buildState.isCompiling = true
            buildState.reset()
        }

        let recipe = CompileRecipe.recipe(
            for: project.engine,
            mainFile: mainFileURL.lastPathComponent,
            bibTool: project.bibTool,
            useBib: project.hasBibFiles
        )

        let startTime = Date()
        let workDir = project.rootURL

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            var allLogs = ""
            var lastStepSuccess = true

            for (index, step) in recipe.steps.enumerated() {
                if self.isCancelled { break }

                DispatchQueue.main.async {
                    buildState.currentStep = step.description
                    buildState.progress = Double(index) / Double(recipe.steps.count)
                }

                let result = self.runStep(step, workingDirectory: workDir)
                let header = "\n══════ \(step.description) ══════\n"
                allLogs += header + result.output + "\n"

                DispatchQueue.main.async {
                    buildState.appendLog(header)
                    buildState.appendLog(result.output)
                    buildState.appendLog("\n")
                }

                let isBibStep = step.binary == "bibtex" || step.binary == "biber"
                if result.exitCode != 0 && !isBibStep {
                    lastStepSuccess = false
                    if result.timedOut {
                        DispatchQueue.main.async {
                            buildState.appendLog("\n⚠ Process timed out after \(Int(self.compilationTimeout))s\n")
                        }
                    }
                    break
                }
            }

            let elapsed = Date().timeIntervalSince(startTime)
            let diagnostics = self.logParser.parse(allLogs)
            let hasErrors = diagnostics.contains { $0.severity == .error }
            let pdfExists = project.pdfOutputURL.map { FileManager.default.fileExists(atPath: $0.path) } ?? false

            DispatchQueue.main.async {
                buildState.isCompiling = false
                buildState.diagnostics = diagnostics
                buildState.elapsedTime = elapsed
                buildState.progress = 1.0
                buildState.currentStep = ""

                if pdfExists, let pdfURL = project.pdfOutputURL {
                    buildState.pdfURL = pdfURL
                    buildState.lastPdfURL = pdfURL
                }

                buildState.lastCompileSuccess = lastStepSuccess && !hasErrors
            }
        }
    }

    func cancel() {
        isCancelled = true
        currentProcess?.terminate()
        currentProcess = nil
    }

    private struct StepResult {
        let output: String
        let exitCode: Int32
        let timedOut: Bool
    }

    private func runStep(_ step: CompileStep, workingDirectory: URL) -> StepResult {
        let process = Process()
        let pipe = Pipe()
        let errorPipe = Pipe()

        process.currentDirectoryURL = workingDirectory
        process.standardOutput = pipe
        process.standardError = errorPipe

        var env = ProcessInfo.processInfo.environment
        let texPaths = [
            "/Library/TeX/texbin",
            "/usr/texbin",
            "/usr/local/texlive/2024/bin/universal-darwin",
            "/usr/local/texlive/2023/bin/universal-darwin",
            "/opt/homebrew/bin",
            "/usr/local/bin",
        ]
        let existingPath = env["PATH"] ?? "/usr/bin:/bin"
        env["PATH"] = (texPaths + [existingPath]).joined(separator: ":")
        process.environment = env

        if let binaryPath = findBinary(step.binary) {
            process.executableURL = URL(fileURLWithPath: binaryPath)
            process.arguments = step.arguments
        } else {
            process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            process.arguments = [step.binary] + step.arguments
        }

        currentProcess = process

        do {
            try process.run()
        } catch {
            currentProcess = nil
            return StepResult(output: "Failed to launch \(step.binary): \(error.localizedDescription)", exitCode: -1, timedOut: false)
        }

        let deadline = Date().addingTimeInterval(compilationTimeout)
        while process.isRunning && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.1)
        }

        var timedOut = false
        if process.isRunning {
            process.terminate()
            timedOut = true
        }

        process.waitUntilExit()

        let outData = pipe.fileHandleForReading.readDataToEndOfFile()
        let errData = errorPipe.fileHandleForReading.readDataToEndOfFile()
        let output = (String(data: outData, encoding: .utf8) ?? "") +
                     (String(data: errData, encoding: .utf8) ?? "")
        currentProcess = nil
        return StepResult(output: output, exitCode: timedOut ? -1 : process.terminationStatus, timedOut: timedOut)
    }

    private func findBinary(_ name: String) -> String? {
        let searchPaths = [
            "/Library/TeX/texbin",
            "/usr/texbin",
            "/usr/local/texlive/2024/bin/universal-darwin",
            "/usr/local/texlive/2023/bin/universal-darwin",
            "/usr/local/bin",
            "/opt/homebrew/bin",
            "/usr/bin",
        ]

        for dir in searchPaths {
            let path = "\(dir)/\(name)"
            if FileManager.default.isExecutableFile(atPath: path) {
                return path
            }
        }

        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/which")
        process.arguments = [name]
        process.standardOutput = pipe
        process.standardError = Pipe()
        do {
            try process.run()
            process.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let path = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
               !path.isEmpty {
                return path
            }
        } catch {}

        return nil
    }
}
