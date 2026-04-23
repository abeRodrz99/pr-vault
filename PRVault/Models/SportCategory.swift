import SwiftUI

enum SportCategory: String, CaseIterable, Codable, Identifiable, Hashable {
    case lifting, running, cycling, swimming, combat, flow

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .lifting:  return "Lifting"
        case .running:  return "Running"
        case .cycling:  return "Cycling"
        case .swimming: return "Swimming"
        case .combat:   return "Combat"
        case .flow:     return "Flow"
        }
    }

    var icon: String {
        switch self {
        case .lifting:  return "trophy.fill"
        case .running:  return "flame.fill"
        case .cycling:  return "bicycle"
        case .swimming: return "drop.fill"
        case .combat:   return "hand.raised.fill"
        case .flow:     return "clock.arrow.circlepath"
        }
    }

    var defaultUnit: String {
        switch self {
        case .lifting:  return "kg"
        case .running:  return "min/km"
        case .cycling:  return "km/h"
        case .swimming: return "min/100m"
        case .combat:   return "reps"
        case .flow:     return "min"
        }
    }

    var units: [String] {
        switch self {
        case .lifting:  return ["kg", "lbs", "reps"]
        case .running:  return ["min/km", "min/mi", "km", "mi"]
        case .cycling:  return ["km/h", "mph", "km", "W"]
        case .swimming: return ["min/100m", "min/100yd", "laps"]
        case .combat:   return ["reps", "sec", "rounds"]
        case .flow:     return ["min", "sec", "reps"]
        }
    }
}
