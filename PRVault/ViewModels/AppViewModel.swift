import Foundation
import Observation

@Observable
final class AppViewModel {
    var allRecords: [PersonalRecord] = [] {
        didSet { persist(allRecords, key: "pr_records") }
    }
    var isPro: Bool = false {
        didSet { UserDefaults.standard.set(isPro, forKey: "is_pro") }
    }
    var isLightMode: Bool = false {
        didSet { UserDefaults.standard.set(isLightMode, forKey: "is_light_mode") }
    }
    var pinnedExercises: [String] = [] {
        didSet { persist(pinnedExercises, key: "pinned_exercises") }
    }
    var visibleCategories: [SportCategory] = SportCategory.allCases {
        didSet { persist(visibleCategories.map(\.rawValue), key: "visible_categories") }
    }

    init() {
        allRecords = restore([PersonalRecord].self, key: "pr_records") ?? []
        isPro = UserDefaults.standard.bool(forKey: "is_pro")
        isLightMode = UserDefaults.standard.bool(forKey: "is_light_mode")
        pinnedExercises = restore([String].self, key: "pinned_exercises") ?? []
        if let rawCats = restore([String].self, key: "visible_categories") {
            visibleCategories = rawCats.compactMap(SportCategory.init(rawValue:))
        }
    }

    // MARK: - Mutations

    func addRecord(_ record: PersonalRecord) {
        allRecords.append(record)
    }

    func togglePin(_ name: String) {
        if pinnedExercises.contains(name) {
            pinnedExercises.removeAll { $0 == name }
        } else {
            pinnedExercises.append(name)
        }
    }

    func toggleCategory(_ category: SportCategory) {
        if visibleCategories.contains(category) {
            visibleCategories.removeAll { $0 == category }
        } else {
            visibleCategories.append(category)
        }
    }

    // MARK: - Queries

    func records(for category: SportCategory) -> [PersonalRecord] {
        allRecords.filter { $0.category == category }
    }

    func records(forExercise name: String) -> [PersonalRecord] {
        allRecords.filter { $0.name == name }.sorted { $0.date < $1.date }
    }

    func latestRecord(forExercise name: String) -> PersonalRecord? {
        records(forExercise: name).last
    }

    func exerciseNames(for category: SportCategory) -> [String] {
        Array(Set(records(for: category).map(\.name))).sorted()
    }

    var allExerciseSummaries: [ExerciseSummary] {
        let grouped = Dictionary(grouping: allRecords, by: \.name)
        let summaries: [ExerciseSummary] = grouped.compactMap { name, recs in
            guard let first = recs.first else { return nil }
            let sorted = recs.sorted { $0.date < $1.date }
            let chartData = sorted.map { ChartPoint(date: $0.date, value: $0.value) }
            let latest = sorted.last?.value ?? 0
            let improvement: Double? = sorted.count >= 2
                ? ((sorted.last!.value - sorted.first!.value) / sorted.first!.value * 100)
                : nil
            return ExerciseSummary(
                name: name,
                category: first.category,
                unit: first.unit,
                chartData: chartData,
                latest: latest,
                improvement: improvement
            )
        }
        return summaries.sorted { a, b in
            let aPinned = pinnedExercises.contains(a.name)
            let bPinned = pinnedExercises.contains(b.name)
            if aPinned != bPinned { return aPinned }
            return a.name < b.name
        }
    }

    // MARK: - Persistence helpers

    private func persist<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func restore<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
