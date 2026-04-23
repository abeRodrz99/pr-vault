import Foundation

struct ChartPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

struct ExerciseSummary: Identifiable {
    let name: String
    let category: SportCategory
    let unit: String
    let chartData: [ChartPoint]
    let latest: Double
    let improvement: Double?

    var id: String { name }
}
