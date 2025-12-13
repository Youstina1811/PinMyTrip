//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import Foundation
import CoreLocation

final class LocalPinStore: PinStore {
    private var pins: [TripPin] = []
    
    func loadPins() async throws -> [TripPin] {
        return pins
    }
    
    func upsert(_ pin: TripPin) async throws {
        if let index = pins.firstIndex(where: { $0.id == pin.id}) {
            pins[index] = pin
        } else {
            pins.append(pin)
        }
    }
    
    func deletePin(id: UUID) async throws {
        pins.removeAll { $0.id == id }
    }
    
    func updateCoordinate(id: UUID, coordinate: CLLocationCoordinate2D) async throws {
        if let index = pins.firstIndex(where: { $0.id == id }) {
            var updatedPin = pins[index]
            updatedPin.latitude = coordinate.latitude
            updatedPin.longitude = coordinate.longitude
            updatedPin.updatedAt = Date()
            pins[index] = updatedPin
        }
    }
}
