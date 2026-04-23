import Foundation

struct PersonalRecord: Identifiable, Codable, Equatable, Hashable {
    var id: String
    var category: SportCategory
    var name: String
    var value: Double
    var unit: String
    var date: Date

    init(category: SportCategory, name: String, value: Double, unit: String) {
        self.id = UUID().uuidString
        self.category = category
        self.name = name
        self.value = value
        self.unit = unit
        self.date = Date()
    }
}
