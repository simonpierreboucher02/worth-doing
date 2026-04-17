import AppKit

class LineNumberRulerView: NSRulerView {

    private weak var textView: NSTextView?
    private let gutterWidth: CGFloat = 44

    init(textView: NSTextView) {
        self.textView = textView
        super.init(scrollView: textView.enclosingScrollView!, orientation: .verticalRuler)
        self.ruleThickness = gutterWidth
        self.clientView = textView

        NotificationCenter.default.addObserver(
            self, selector: #selector(textDidChange(_:)),
            name: NSText.didChangeNotification, object: textView
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(boundsDidChange(_:)),
            name: NSView.boundsDidChangeNotification,
            object: textView.enclosingScrollView?.contentView
        )
    }

    @available(*, unavailable)
    required init(coder: NSCoder) {
        fatalError()
    }

    @objc private func textDidChange(_ notification: Notification) {
        needsDisplay = true
    }

    @objc private func boundsDidChange(_ notification: Notification) {
        needsDisplay = true
    }

    override func drawHashMarksAndLabels(in rect: NSRect) {
        guard let textView = textView,
              let layoutManager = textView.layoutManager,
              let textContainer = textView.textContainer else { return }

        let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        let bgColor = isDark ? NSColor(white: 0.15, alpha: 1.0) : NSColor(white: 0.96, alpha: 1.0)
        let lineColor = isDark ? NSColor(white: 0.45, alpha: 1.0) : NSColor(white: 0.55, alpha: 1.0)
        let currentLineColor = isDark ? NSColor(white: 0.8, alpha: 1.0) : NSColor(white: 0.2, alpha: 1.0)
        let separatorColor = isDark ? NSColor(white: 0.25, alpha: 1.0) : NSColor(white: 0.85, alpha: 1.0)

        bgColor.setFill()
        rect.fill()

        separatorColor.setStroke()
        let separatorLine = NSBezierPath()
        separatorLine.move(to: NSPoint(x: gutterWidth - 0.5, y: rect.minY))
        separatorLine.line(to: NSPoint(x: gutterWidth - 0.5, y: rect.maxY))
        separatorLine.lineWidth = 0.5
        separatorLine.stroke()

        let string = textView.string as NSString
        let visibleRect = scrollView!.contentView.bounds
        let glyphRange = layoutManager.glyphRange(forBoundingRect: visibleRect, in: textContainer)
        let charRange = layoutManager.characterRange(forGlyphRange: glyphRange, actualGlyphRange: nil)

        let selectedRange = textView.selectedRange()
        let currentLineRange = string.lineRange(for: NSRange(location: selectedRange.location, length: 0))
        var currentLineNumber = 1
        var pos = 0
        while pos < currentLineRange.location && pos < string.length {
            if string.character(at: pos) == 10 { currentLineNumber += 1 }
            pos += 1
        }

        var lineNumber = 1
        pos = 0
        while pos < charRange.location && pos < string.length {
            if string.character(at: pos) == 10 { lineNumber += 1 }
            pos += 1
        }

        let fontSize: CGFloat = min((textView.font?.pointSize ?? 12) - 1, 11)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: fontSize, weight: .regular),
            .foregroundColor: lineColor,
        ]
        let currentAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: fontSize, weight: .medium),
            .foregroundColor: currentLineColor,
        ]

        let inset = textView.textContainerInset.height

        var index = charRange.location
        while index < NSMaxRange(charRange) {
            let lineRange = string.lineRange(for: NSRange(location: index, length: 0))
            let glyphRange = layoutManager.glyphRange(forCharacterRange: lineRange, actualCharacterRange: nil)

            var lineRect = layoutManager.boundingRect(forGlyphRange: glyphRange, in: textContainer)
            lineRect.origin.y += inset - visibleRect.origin.y

            let isCurrentLine = lineNumber == currentLineNumber
            let lineStr = "\(lineNumber)" as NSString
            let strAttrs = isCurrentLine ? currentAttrs : attrs
            let strSize = lineStr.size(withAttributes: strAttrs)
            let drawPoint = NSPoint(
                x: gutterWidth - strSize.width - 8,
                y: lineRect.origin.y + (lineRect.height - strSize.height) / 2
            )
            lineStr.draw(at: drawPoint, withAttributes: strAttrs)

            lineNumber += 1
            index = NSMaxRange(lineRange)
        }
    }
}
