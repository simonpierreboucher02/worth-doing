import Foundation
import Combine

class EditorState: ObservableObject {
    @Published var tabs: [EditorTab] = []
    @Published var activeTabID: UUID?
    @Published var showFindBar: Bool = false
    @Published var searchText: String = ""
    @Published var replaceText: String = ""

    var activeTab: EditorTab? {
        guard let id = activeTabID else { return nil }
        return tabs.first { $0.id == id }
    }

    private var cancellables = Set<AnyCancellable>()

    func openFile(at url: URL) {
        if let existing = tabs.first(where: { $0.url == url }) {
            activeTabID = existing.id
            return
        }

        guard let content = try? String(contentsOf: url, encoding: .utf8) else { return }
        let tab = EditorTab(url: url, content: content)
        tabs.append(tab)
        activeTabID = tab.id

        tab.objectWillChange
            .sink { [weak self] in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    func closeTab(_ tabID: UUID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs.remove(at: index)

        if activeTabID == tabID {
            if tabs.isEmpty {
                activeTabID = nil
            } else {
                let newIndex = min(index, tabs.count - 1)
                activeTabID = tabs[newIndex].id
            }
        }
    }

    func closeOtherTabs(except tabID: UUID) {
        tabs.removeAll { $0.id != tabID }
        activeTabID = tabID
    }

    func saveActiveTab() {
        guard let tab = activeTab else { return }
        try? tab.save()
    }

    func saveAllTabs() {
        for tab in tabs where tab.isModified {
            try? tab.save()
        }
    }

    var hasUnsavedChanges: Bool {
        tabs.contains { $0.isModified }
    }

    func tabForURL(_ url: URL) -> EditorTab? {
        tabs.first { $0.url == url }
    }

    func navigateToLine(_ line: Int, in url: URL? = nil) {
        if let url = url {
            openFile(at: url)
        }
        guard let tab = activeTab else { return }
        tab.cursorPosition.line = line
        tab.cursorPosition.column = 1
    }
}
