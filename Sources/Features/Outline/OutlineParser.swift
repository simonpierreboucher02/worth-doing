import Foundation

struct OutlineParser {

    func parse(content: String, fileURL: URL? = nil) -> [OutlineItem] {
        let lines = content.components(separatedBy: .newlines)
        var flatItems: [(item: OutlineItem, level: Int)] = []

        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("%") { continue }

            for level in SectionLevel.allCases {
                if let title = extractSectionTitle(from: trimmed, command: level.command) {
                    let item = OutlineItem(title: title, level: level, line: index + 1, fileURL: fileURL)
                    flatItems.append((item: item, level: level.rawValue))
                    break
                }
            }
        }

        return buildTree(from: flatItems)
    }

    func parseLabels(content: String, fileURL: URL? = nil) -> [LabelItem] {
        let lines = content.components(separatedBy: .newlines)
        var labels: [LabelItem] = []

        let pattern = #"\\label\{([^}]+)\}"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }

        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("%") { continue }

            let nsLine = line as NSString
            let matches = regex.matches(in: line, range: NSRange(location: 0, length: nsLine.length))
            for match in matches {
                if match.numberOfRanges >= 2 {
                    let labelName = nsLine.substring(with: match.range(at: 1))
                    labels.append(LabelItem(name: labelName, line: index + 1, fileURL: fileURL))
                }
            }
        }

        return labels
    }

    func parseCitations(content: String, fileURL: URL? = nil) -> [CitationItem] {
        var citations: [CitationItem] = []
        let lines = content.components(separatedBy: .newlines)

        let entryPattern = #"@(\w+)\{([^,]+),"#
        guard let entryRegex = try? NSRegularExpression(pattern: entryPattern) else { return [] }

        let fieldPattern = #"\s*(\w+)\s*=\s*\{([^}]*)\}"#
        let fieldRegex = try? NSRegularExpression(pattern: fieldPattern)

        var currentKey: String?
        var currentType: String?
        var currentLine: Int = 0
        var currentFields: [String: String] = [:]
        var braceDepth = 0

        for (index, line) in lines.enumerated() {
            let nsLine = line as NSString
            let entryMatches = entryRegex.matches(in: line, range: NSRange(location: 0, length: nsLine.length))

            if let match = entryMatches.first, match.numberOfRanges >= 3 {
                if let key = currentKey {
                    citations.append(CitationItem(
                        key: key,
                        title: currentFields["title"],
                        authors: currentFields["author"],
                        year: currentFields["year"],
                        entryType: currentType ?? "misc",
                        line: currentLine,
                        fileURL: fileURL
                    ))
                }

                currentType = nsLine.substring(with: match.range(at: 1))
                currentKey = nsLine.substring(with: match.range(at: 2)).trimmingCharacters(in: .whitespaces)
                currentLine = index + 1
                currentFields = [:]
                braceDepth = 1
                continue
            }

            if currentKey != nil {
                if let fieldRegex = fieldRegex {
                    let fieldMatches = fieldRegex.matches(in: line, range: NSRange(location: 0, length: nsLine.length))
                    for match in fieldMatches where match.numberOfRanges >= 3 {
                        let fieldName = nsLine.substring(with: match.range(at: 1)).lowercased()
                        let fieldValue = nsLine.substring(with: match.range(at: 2))
                        currentFields[fieldName] = fieldValue
                    }
                }

                for char in line {
                    if char == "{" { braceDepth += 1 }
                    if char == "}" { braceDepth -= 1 }
                }

                if braceDepth <= 0 {
                    if let key = currentKey {
                        citations.append(CitationItem(
                            key: key,
                            title: currentFields["title"],
                            authors: currentFields["author"],
                            year: currentFields["year"],
                            entryType: currentType ?? "misc",
                            line: currentLine,
                            fileURL: fileURL
                        ))
                    }
                    currentKey = nil
                    currentType = nil
                    currentFields = [:]
                }
            }
        }

        if let key = currentKey {
            citations.append(CitationItem(
                key: key,
                title: currentFields["title"],
                authors: currentFields["author"],
                year: currentFields["year"],
                entryType: currentType ?? "misc",
                line: currentLine,
                fileURL: fileURL
            ))
        }

        return citations
    }

    private func extractSectionTitle(from line: String, command: String) -> String? {
        let starred = command + "*"
        let prefix: String

        if line.hasPrefix(starred + "{") {
            prefix = starred + "{"
        } else if line.hasPrefix(command + "{") {
            prefix = command + "{"
        } else {
            return nil
        }

        let rest = String(line.dropFirst(prefix.count))
        var depth = 1
        var title = ""
        for char in rest {
            if char == "{" { depth += 1 }
            if char == "}" {
                depth -= 1
                if depth == 0 { break }
            }
            title.append(char)
        }

        return title.isEmpty ? nil : title
    }

    private func buildTree(from flat: [(item: OutlineItem, level: Int)]) -> [OutlineItem] {
        guard !flat.isEmpty else { return [] }

        var result: [OutlineItem] = []
        var stack: [(item: OutlineItem, level: Int)] = []

        for (item, level) in flat {
            while let last = stack.last, last.level >= level {
                let popped = stack.removeLast()
                if let parent = stack.last {
                    var updated = parent.item
                    updated.children.append(popped.item)
                    stack[stack.count - 1].item = updated
                } else {
                    result.append(popped.item)
                }
            }
            stack.append((item: item, level: level))
        }

        while let popped = stack.popLast() {
            if let parent = stack.last {
                var updated = parent.item
                updated.children.append(popped.item)
                stack[stack.count - 1].item = updated
            } else {
                result.append(popped.item)
            }
        }

        return result
    }
}
