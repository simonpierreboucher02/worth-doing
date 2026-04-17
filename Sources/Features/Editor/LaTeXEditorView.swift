import SwiftUI
import AppKit

struct LaTeXEditorView: NSViewRepresentable {
    @Binding var text: String
    @Binding var cursorPosition: CursorPosition
    var font: NSFont
    var isEditable: Bool = true
    var wordWrap: Bool = true
    var showLineNumbers: Bool = true
    var fileType: LaTeXSyntaxHighlighter.FileType = .latex
    var onTextChange: ((String) -> Void)?
    var navigateToLine: Int?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = !wordWrap
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false

        let textView = LaTeXTextView()
        textView.isEditable = isEditable
        textView.isSelectable = true
        textView.allowsUndo = true
        textView.isRichText = false
        textView.usesFontPanel = false
        textView.drawsBackground = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isAutomaticLinkDetectionEnabled = false
        textView.smartInsertDeleteEnabled = false
        textView.font = font
        textView.textContainerInset = NSSize(width: 8, height: 8)

        let theme = LaTeXSyntaxHighlighter.Theme.current(for: NSApp.effectiveAppearance)
        textView.backgroundColor = theme.background
        textView.textColor = theme.text
        textView.insertionPointColor = theme.text
        textView.selectedTextAttributes = [
            .backgroundColor: theme.selection,
            .foregroundColor: theme.text,
        ]

        if wordWrap {
            textView.isHorizontallyResizable = false
            textView.textContainer?.widthTracksTextView = true
            textView.textContainer?.containerSize = NSSize(width: 0, height: CGFloat.greatestFiniteMagnitude)
        } else {
            textView.isHorizontallyResizable = true
            textView.textContainer?.widthTracksTextView = false
            textView.textContainer?.containerSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
            textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        }

        scrollView.documentView = textView

        if showLineNumbers {
            let rulerView = LineNumberRulerView(textView: textView)
            scrollView.verticalRulerView = rulerView
            scrollView.hasVerticalRuler = true
            scrollView.rulersVisible = true
        }

        textView.delegate = context.coordinator
        context.coordinator.textView = textView
        context.coordinator.scrollView = scrollView

        let highlighter = LaTeXSyntaxHighlighter(fileType: fileType)
        context.coordinator.highlighter = highlighter

        textView.string = text
        highlighter.highlightFull(textView.textStorage!, theme: theme, font: font)

        context.coordinator.observeAppearanceChanges()

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? LaTeXTextView else { return }

        let theme = LaTeXSyntaxHighlighter.Theme.current(for: textView.effectiveAppearance)
        applyThemeColors(to: textView, theme: theme)

        if textView.string != text && !context.coordinator.isUpdating {
            context.coordinator.isUpdating = true
            textView.string = text
            context.coordinator.highlighter?.highlightFull(
                textView.textStorage!,
                theme: theme,
                font: font
            )
            context.coordinator.isUpdating = false
        }

        if textView.font != font {
            textView.font = font
            context.coordinator.highlighter?.highlightFull(
                textView.textStorage!,
                theme: theme,
                font: font
            )
        }

        if let line = navigateToLine, line > 0 {
            DispatchQueue.main.async {
                context.coordinator.scrollToLine(line)
            }
        }

        if let rulerView = scrollView.verticalRulerView as? LineNumberRulerView {
            rulerView.needsDisplay = true
        }
    }

    private func applyThemeColors(to textView: NSTextView, theme: LaTeXSyntaxHighlighter.Theme) {
        textView.backgroundColor = theme.background
        textView.insertionPointColor = theme.text
    }

    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: LaTeXEditorView
        var textView: LaTeXTextView?
        var scrollView: NSScrollView?
        var highlighter: LaTeXSyntaxHighlighter?
        var isUpdating = false
        private var appearanceObservation: NSKeyValueObservation?

        init(_ parent: LaTeXEditorView) {
            self.parent = parent
        }

        func observeAppearanceChanges() {
            guard let textView = textView else { return }
            appearanceObservation = textView.observe(\.effectiveAppearance, options: [.new]) { [weak self] tv, _ in
                self?.reapplyTheme()
            }
        }

        func reapplyTheme() {
            guard let textView = textView, let highlighter = highlighter else { return }
            let theme = LaTeXSyntaxHighlighter.Theme.current(for: textView.effectiveAppearance)
            textView.backgroundColor = theme.background
            textView.insertionPointColor = theme.text
            highlighter.highlightFull(textView.textStorage!, theme: theme, font: parent.font)
            scrollView?.verticalRulerView?.needsDisplay = true
        }

        func textDidChange(_ notification: Notification) {
            guard !isUpdating, let textView = notification.object as? NSTextView else { return }
            isUpdating = true
            parent.text = textView.string
            parent.onTextChange?(textView.string)

            if let highlighter = highlighter {
                let editedRange = textView.textStorage?.editedRange ?? NSRange(location: 0, length: textView.string.count)
                let lineRange = (textView.string as NSString).lineRange(for: editedRange)
                let expandedRange = NSRange(
                    location: max(0, lineRange.location - 500),
                    length: min(lineRange.length + 1000, (textView.string as NSString).length - max(0, lineRange.location - 500))
                )
                let theme = LaTeXSyntaxHighlighter.Theme.current(for: textView.effectiveAppearance)
                highlighter.highlight(textView.textStorage!, in: expandedRange, theme: theme, font: parent.font)
            }

            if let rulerView = scrollView?.verticalRulerView as? LineNumberRulerView {
                rulerView.needsDisplay = true
            }

            isUpdating = false
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView = textView else { return }
            let selectedRange = textView.selectedRange()
            let string = textView.string as NSString
            let lineRange = string.lineRange(for: NSRange(location: selectedRange.location, length: 0))
            let lineStart = lineRange.location

            var lineNumber = 1
            var pos = 0
            while pos < lineStart && pos < string.length {
                if string.character(at: pos) == 10 { lineNumber += 1 }
                pos += 1
            }

            let column = selectedRange.location - lineStart + 1
            parent.cursorPosition = CursorPosition(line: lineNumber, column: column, offset: selectedRange.location)
        }

        func scrollToLine(_ line: Int) {
            guard let textView = textView else { return }
            let string = textView.string as NSString
            var currentLine = 1
            var pos = 0

            while currentLine < line && pos < string.length {
                if string.character(at: pos) == 10 { currentLine += 1 }
                pos += 1
            }

            let range = NSRange(location: pos, length: 0)
            textView.setSelectedRange(range)
            textView.scrollRangeToVisible(range)
        }
    }
}

class LaTeXTextView: NSTextView {

    override func insertTab(_ sender: Any?) {
        insertText("    ", replacementRange: selectedRange())
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 36 {
            handleReturn()
            return
        }
        super.keyDown(with: event)
    }

    private func handleReturn() {
        let nsString = string as NSString
        let selectedRange = self.selectedRange()
        let lineRange = nsString.lineRange(for: NSRange(location: selectedRange.location, length: 0))
        let currentLine = nsString.substring(with: lineRange)

        var indent = ""
        for char in currentLine {
            if char == " " || char == "\t" {
                indent.append(char)
            } else {
                break
            }
        }

        let trimmed = currentLine.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("\\begin{") {
            indent += "    "
        }

        insertText("\n" + indent, replacementRange: selectedRange)
    }

    override func insertText(_ string: Any, replacementRange: NSRange) {
        if let str = string as? String {
            if str == "{" {
                super.insertText("{}", replacementRange: replacementRange)
                let newPos = NSRange(location: selectedRange().location - 1, length: 0)
                setSelectedRange(newPos)
                return
            }
            if str == "[" {
                super.insertText("[]", replacementRange: replacementRange)
                let newPos = NSRange(location: selectedRange().location - 1, length: 0)
                setSelectedRange(newPos)
                return
            }
            if str == "$" {
                super.insertText("$$", replacementRange: replacementRange)
                let newPos = NSRange(location: selectedRange().location - 1, length: 0)
                setSelectedRange(newPos)
                return
            }
        }
        super.insertText(string, replacementRange: replacementRange)
    }

    func toggleCommentSelection() {
        let range = selectedRange()
        let nsString = string as NSString
        let lineRange = nsString.lineRange(for: range)
        let selectedText = nsString.substring(with: lineRange)
        let lines = selectedText.components(separatedBy: "\n")

        let allCommented = lines.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .allSatisfy { $0.trimmingCharacters(in: .whitespaces).hasPrefix("%") }

        var newLines: [String] = []
        for line in lines {
            if line.trimmingCharacters(in: .whitespaces).isEmpty {
                newLines.append(line)
            } else if allCommented {
                if let commentIndex = line.firstIndex(of: "%") {
                    var modified = line
                    modified.remove(at: commentIndex)
                    if commentIndex < modified.endIndex && modified[commentIndex] == " " {
                        modified.remove(at: commentIndex)
                    }
                    newLines.append(modified)
                } else {
                    newLines.append(line)
                }
            } else {
                newLines.append("% " + line)
            }
        }

        let newText = newLines.joined(separator: "\n")
        if shouldChangeText(in: lineRange, replacementString: newText) {
            replaceCharacters(in: lineRange, with: newText)
            didChangeText()
        }
    }
}
