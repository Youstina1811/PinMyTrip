//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import Foundation
import CoreLocation
import WidgetKit

final class LocalPinStore: PinStore {
    private let userDefaults: UserDefaults
    private let pinsKey = "saved_pins"
    
    init() {
        if let groupDefaults = UserDefaults(suiteName: "group.sheridan.trippin") {
            self.userDefaults = groupDefaults
        } else {
            self.userDefaults = UserDefaults.standard
        }
    }
    
    func loadPins() async throws -> [TripPin] {
        guard let data = userDefaults.data(forKey: pinsKey) else {
            return []
        }
        
        let decoder = JSONDecoder()
        let pins = try decoder.decode([TripPin].self, from: data)
        return pins
    }
    
    func upsert(_ pin: TripPin) async throws {
        var pins = try await loadPins()
        
        if let index = pins.firstIndex(where: { $0.id == pin.id}) {
            pins[index] = pin
        } else {
            pins.append(pin)
        }
        
        try await savePins(pins)
    }
    
    func deletePin(id: UUID) async throws {
        var pins = try await loadPins()
        pins.removeAll { $0.id == id }
        try await savePins(pins)
    }
    
    func updateCoordinate(id: UUID, coordinate: CLLocationCoordinate2D) async throws {
        var pins = try await loadPins()
        
        if let index = pins.firstIndex(where: { $0.id == id }) {
            var updatedPin = pins[index]
            updatedPin.latitude = coordinate.latitude
            updatedPin.longitude = coordinate.longitude
            updatedPin.updatedAt = Date()
            pins[index] = updatedPin
        }
        
        try await savePins(pins)
    }
    
    private func savePins(_ pins: [TripPin]) async throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(pins)
        userDefaults.set(data, forKey: pinsKey)
        
        WidgetCenter.shared.reloadAllTimelines()
    }
}
