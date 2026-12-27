import Foundation

struct Entry: Codable, Identifiable, Equatable {
    var id = UUID()
    let source: String
    let result: String
    let from: String
    let to: String
    var date = Date()
    var starred = false
}

@MainActor
final class Store: ObservableObject {
    @Published private(set) var entries: [Entry] = [] { didSet { save() } }
    @Published var reopen: Entry?

    private let key = "entries"

    init() {
        if let d = UserDefaults.standard.data(forKey: key), let e = try? JSONDecoder().decode([Entry].self, from: d) {
            entries = e
        }
    }

    var starred: [Entry] { entries.filter(\.starred) }

    func add(_ e: Entry) -> Entry {
        if let i = entries.firstIndex(where: { $0.source == e.source && $0.result == e.result && $0.to == e.to && $0.from == e.from }) {
            var old = entries.remove(at: i)
            old.date = Date()
            entries.insert(old, at: 0)
            return old
        }
        var all = entries
        all.insert(e, at: 0)
        // keep the newest 300 and every favourite
        entries = all.enumerated().filter { $0.offset < 300 || $0.element.starred }.map(\.element)
        return e
    }

    func toggleStar(_ id: UUID) {
        guard let i = entries.firstIndex(where: { $0.id == id }) else { return }
        entries[i].starred.toggle()
    }

    func isStarred(_ id: UUID) -> Bool { entries.first { $0.id == id }?.starred ?? false }
    func delete(_ id: UUID) { entries.removeAll { $0.id == id } }
    func clearHistory() { entries.removeAll { !$0.starred } }

    private func save() {
        if let d = try? JSONEncoder().encode(entries) { UserDefaults.standard.set(d, forKey: key) }
    }
}
