//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import Foundation
import SwiftUI

enum PinCategory: String, CaseIterable, Identifiable, Codable {
    case food
    case activity
    case site
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .food: return "Food"
        case .activity: return "Activity"
        case .site: return "Sites"
        case .other: return "Other"
        }
    }
    
    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .activity: return "figure.hiking"
        case .site: return "building.columns.fill"
        case .other: return "star.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .food: return .orange
        case .activity: return .green
        case .site: return .blue
        case .other: return .purple
        }
    }
}
