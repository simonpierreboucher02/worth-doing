import Foundation

struct OutlineItem: Identifiable {
    let id: UUID
    let title: String
    let level: SectionLevel
    let line: Int
    let fileURL: URL?
    var children: [OutlineItem]

    init(title: String, level: SectionLevel, line: Int, fileURL: URL? = nil, children: [OutlineItem] = []) {
        self.id = UUID()
        self.title = title
        self.level = level
        self.line = line
        self.fileURL = fileURL
        self.children = children
    }
}

enum SectionLevel: Int, Comparable, CaseIterable {
    case part = 0
    case chapter = 1
    case section = 2
    case subsection = 3
    case subsubsection = 4
    case paragraph = 5
    case subparagraph = 6

    static func < (lhs: SectionLevel, rhs: SectionLevel) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    var command: String {
        switch self {
        case .part: return "\\part"
        case .chapter: return "\\chapter"
        case .section: return "\\section"
        case .subsection: return "\\subsection"
        case .subsubsection: return "\\subsubsection"
        case .paragraph: return "\\paragraph"
        case .subparagraph: return "\\subparagraph"
        }
    }

    var icon: String {
        switch self {
        case .part: return "book.fill"
        case .chapter: return "bookmark.fill"
        case .section: return "doc.text"
        case .subsection: return "doc.text"
        case .subsubsection: return "doc.text"
        case .paragraph: return "text.alignleft"
        case .subparagraph: return "text.alignleft"
        }
    }
}

struct LabelItem: Identifiable {
    let id: UUID
    let name: String
    let line: Int
    let fileURL: URL?

    init(name: String, line: Int, fileURL: URL? = nil) {
        self.id = UUID()
        self.name = name
        self.line = line
        self.fileURL = fileURL
    }
}

struct CitationItem: Identifiable {
    let id: UUID
    let key: String
    let title: String?
    let authors: String?
    let year: String?
    let entryType: String
    let line: Int
    let fileURL: URL?

    init(key: String, title: String? = nil, authors: String? = nil, year: String? = nil, entryType: String = "misc", line: Int = 0, fileURL: URL? = nil) {
        self.id = UUID()
        self.key = key
        self.title = title
        self.authors = authors
        self.year = year
        self.entryType = entryType
        self.line = line
        self.fileURL = fileURL
    }
}
