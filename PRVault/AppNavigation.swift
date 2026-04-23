import Foundation

enum AppRoute: Hashable {
    case category(SportCategory)
    case exerciseHistory(name: String, category: SportCategory)
}
