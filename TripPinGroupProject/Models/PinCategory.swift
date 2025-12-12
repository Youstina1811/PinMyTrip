//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import Foundation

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
}
