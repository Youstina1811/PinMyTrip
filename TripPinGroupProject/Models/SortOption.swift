//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

enum SortOption: String, CaseIterable, Identifiable,  Codable {
    case dateNewest = "Newest"
    case dateOldest = "Oldest"
    case titleAZ = "A-Z"
    case titleZA = "Z-A"
    
    var id: String { rawValue }
}
