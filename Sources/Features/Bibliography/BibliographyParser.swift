import Foundation

struct BibEntryField {
    let name: String
    let value: String
}

struct BibEntry: Identifiable {
    let id: UUID
    let key: String
    let entryType: String
    let fields: [BibEntryField]
    let line: Int
    let fileURL: URL?

    init(key: String, entryType: String, fields: [BibEntryField], line: Int, fileURL: URL? = nil) {
        self.id = UUID()
        self.key = key
        self.entryType = entryType
        self.fields = fields
        self.line = line
        self.fileURL = fileURL
    }

    var title: String? { fields.first { $0.name == "title" }?.value }
    var author: String? { fields.first { $0.name == "author" }?.value }
    var year: String? { fields.first { $0.name == "year" }?.value }
    var journal: String? { fields.first { $0.name == "journal" }?.value }
    var publisher: String? { fields.first { $0.name == "publisher" }?.value }

    var formattedCitation: String {
        var parts: [String] = []
        if let author = author { parts.append(author) }
        if let year = year { parts.append("(\(year))") }
        if let title = title { parts.append("\"\(title)\"") }
        if let journal = journal { parts.append(journal) }
        return parts.joined(separator: ". ")
    }
}

struct BibliographyParser {

    func parse(content: String, fileURL: URL? = nil) -> [BibEntry] {
        var entries: [BibEntry] = []
        let lines = content.components(separatedBy: .newlines)

        var currentType: String?
        var currentKey: String?
        var currentLine: Int = 0
        var currentFields: [BibEntryField] = []
        var braceDepth = 0

        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if let match = trimmed.range(of: #"^@(\w+)\{(.+?),"#, options: .regularExpression) {
                if let key = currentKey {
                    entries.append(BibEntry(key: key, entryType: currentType ?? "misc", fields: currentFields, line: currentLine, fileURL: fileURL))
                }

                let matchStr = String(trimmed[match])
                let parts = matchStr.components(separatedBy: "{")
                if parts.count >= 2 {
                    currentType = String(parts[0].dropFirst()).lowercased()
                    currentKey = parts[1].trimmingCharacters(in: CharacterSet(charactersIn: ","))
                    currentLine = index + 1
                    currentFields = []
                    braceDepth = 1
                }
                continue
            }

            if currentKey != nil {
                for char in line {
                    if char == "{" { braceDepth += 1 }
                    if char == "}" { braceDepth -= 1 }
                }

                if let fieldMatch = trimmed.range(of: #"^(\w+)\s*=\s*\{(.*)\}"#, options: .regularExpression) {
                    let fieldStr = String(trimmed[fieldMatch])
                    if let eqIndex = fieldStr.firstIndex(of: "=") {
                        let name = String(fieldStr[fieldStr.startIndex..<eqIndex]).trimmingCharacters(in: .whitespaces).lowercased()
                        var value = String(fieldStr[fieldStr.index(after: eqIndex)...]).trimmingCharacters(in: .whitespaces)
                        if value.hasPrefix("{") { value = String(value.dropFirst()) }
                        if value.hasSuffix("},") || value.hasSuffix("}") {
                            value = String(value.dropLast(value.hasSuffix("},") ? 2 : 1))
                        }
                        currentFields.append(BibEntryField(name: name, value: value))
                    }
                }

                if braceDepth <= 0 {
                    if let key = currentKey {
                        entries.append(BibEntry(key: key, entryType: currentType ?? "misc", fields: currentFields, line: currentLine, fileURL: fileURL))
                    }
                    currentKey = nil
                    currentType = nil
                    currentFields = []
                }
            }
        }

        if let key = currentKey {
            entries.append(BibEntry(key: key, entryType: currentType ?? "misc", fields: currentFields, line: currentLine, fileURL: fileURL))
        }

        return entries
    }
}
