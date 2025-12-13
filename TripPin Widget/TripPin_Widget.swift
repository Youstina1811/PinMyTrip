//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import WidgetKit
import SwiftUI

struct PinCountEntry: TimelineEntry {
    let date: Date
    let totalCount: Int
    let foodCount: Int
    let activityCount: Int
    let siteCount: Int
    let otherCount: Int
}

struct PinCountProvider: TimelineProvider {
    func placeholder(in context: Context) -> PinCountEntry {
        PinCountEntry(date: Date(), totalCount: 0, foodCount: 0, activityCount: 0, siteCount: 0, otherCount: 0)
    }
    
    func getSnapshot(in context: Context, completion: @escaping (PinCountEntry) -> Void) {
        let entry = loadPinCounts()
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<PinCountEntry>) -> Void) {
        let entry = loadPinCounts()
        
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        
        completion(timeline)
    }
    
    private func loadPinCounts() -> PinCountEntry {
        guard let userDefaults = UserDefaults(suiteName: "group.sheridan.trippin"),
              let data = userDefaults.data(forKey: "saved_pins"),
              let pins = try? JSONDecoder().decode([TripPin].self, from: data) else {
            return PinCountEntry(date: Date(), totalCount: 0, foodCount: 0, activityCount: 0, siteCount: 0, otherCount: 0)
        }
        
        let foodCount = pins.filter { $0.category == .food }.count
        let activityCount = pins.filter { $0.category == .activity }.count
        let siteCount = pins.filter { $0.category == .site }.count
        let otherCount = pins.filter { $0.category == .other }.count
        
        return PinCountEntry(
            date: Date(),
            totalCount: pins.count,
            foodCount: foodCount,
            activityCount: activityCount,
            siteCount: siteCount,
            otherCount: otherCount
        )
    }
}

struct PinCountWidgetView: View {
    var entry: PinCountEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    let entry: PinCountEntry
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "map.fill")
                .font(.system(size: 32))
                .foregroundStyle(.blue)
            
            Text("\(entry.totalCount)")
                .font(.system(size: 40, weight: .bold))
            
            Text("Total Pins")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct MediumWidgetView: View {
    let entry: PinCountEntry
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(spacing: 4) {
                Image(systemName: "map.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.blue)
                
                Text("\(entry.totalCount)")
                    .font(.system(size: 36, weight: .bold))
                
                Text("Total Pins")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 8) {
                CategoryRow(icon: "fork.knife", color: .orange, count: entry.foodCount, label: "Food")
                CategoryRow(icon: "figure.hiking", color: .green, count: entry.activityCount, label: "Activity")
                CategoryRow(icon: "building.columns.fill", color: .blue, count: entry.siteCount, label: "Sites")
                CategoryRow(icon: "star.fill", color: .purple, count: entry.otherCount, label: "Other")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct LargeWidgetView: View {
    let entry: PinCountEntry
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "map.fill")
                    .font(.title)
                    .foregroundStyle(.blue)
                
                Text("TripPins")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("\(entry.totalCount)")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(.blue)
            }
            
            Divider()
            
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                    CategoryCard(icon: "fork.knife", color: .orange, count: entry.foodCount, label: "Food")
                    CategoryCard(icon: "figure.hiking", color: .green, count: entry.activityCount, label: "Activity")
                }
                
                HStack(spacing: 16) {
                    CategoryCard(icon: "building.columns.fill", color: .blue, count: entry.siteCount, label: "Sites")
                    CategoryCard(icon: "star.fill", color: .purple, count: entry.otherCount, label: "Other")
                }
            }
            
            Spacer()
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct CategoryRow: View {
    let icon: String
    let color: Color
    let count: Int
    let label: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 20)
            
            Text("\(count)")
                .font(.body)
                .fontWeight(.semibold)
                .frame(width: 30, alignment: .leading)
            
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct CategoryCard: View {
    let icon: String
    let color: Color
    let count: Int
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundStyle(color)
            
            Text("\(count)")
                .font(.title)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

@main
struct TripPin_Widget: Widget {
    let kind: String = "TripPinWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PinCountProvider()) { entry in
            PinCountWidgetView(entry: entry)
        }
        .configurationDisplayName("Pin Counter")
        .description("See your TripPin statistics at a glance")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
