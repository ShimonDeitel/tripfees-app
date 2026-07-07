import Foundation
import Combine

@MainActor
final class Store: ObservableObject {
    @Published var entries: [TripfeesEntry] = []
    @Published var isPro: Bool = false

    /// Free-tier cap. Always set safely above the seed count so a fresh
    /// install never hits the paywall immediately.
    static let freeLimit = 10

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("tripfees_entries.json")
        load()
    }

    var canAddMore: Bool {
        isPro || entries.count < Store.freeLimit
    }

    @discardableResult
    func add(field1: String, field2: String, field3: String) -> Bool {
        guard canAddMore else { return false }
        let entry = TripfeesEntry(field1: field1, field2: field2, field3: field3)
        entries.insert(entry, at: 0)
        save()
        return true
    }

    func update(_ entry: TripfeesEntry) {
        guard let idx = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries[idx] = entry
        save()
    }

    func delete(at offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
        save()
    }

    func delete(_ entry: TripfeesEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    private func load() {
        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode([TripfeesEntry].self, from: data) {
            entries = decoded
        } else {
            entries = [
            TripfeesEntry(field1: "Sample Fee Label 1", field2: "Sample Amount 1", field3: "Sample Category 1"),
            TripfeesEntry(field1: "Sample Fee Label 2", field2: "Sample Amount 2", field3: "Sample Category 2"),
            TripfeesEntry(field1: "Sample Fee Label 3", field2: "Sample Amount 3", field3: "Sample Category 3"),
            TripfeesEntry(field1: "Sample Fee Label 4", field2: "Sample Amount 4", field3: "Sample Category 4")
            ]
            save()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}
