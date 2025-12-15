import Foundation
import UIKit

enum MoodType: String, CaseIterable, Codable {
    case happy = "Happy"
    case calm = "Calm"
    case focused = "Focused"
    case tired = "Tired"
    case stressed = "Stressed"

    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .calm: return "😌"
        case .focused: return "🧠"
        case .tired: return "😴"
        case .stressed: return "😟"
        }
    }

    var accentColor: UIColor {
        switch self {
        case .happy: return UIColor.systemYellow
        case .calm: return UIColor.systemTeal
        case .focused: return UIColor.systemIndigo
        case .tired: return UIColor.systemGray
        case .stressed: return UIColor.systemRed
        }
    }
}

struct WeatherSnapshot: Codable {
    let temperature: Double
    let condition: String
    let icon: String
    let city: String
}

struct MoodItem {
    let id: UUID
    let type: MoodType
    let note: String
    let createdAt: Date
    let weather: WeatherSnapshot?
}

extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

extension String {
    var nilIfEmpty: String? {
        self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : self
    }
}

