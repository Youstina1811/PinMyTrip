//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import Foundation

enum PinSortOption: String, CaseIterable, Identifiable, Codable {
    case newest
    case oldest
    case titleAZ

    var id: String { rawValue }
}
