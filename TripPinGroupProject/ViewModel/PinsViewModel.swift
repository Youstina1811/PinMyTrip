//
//  PinsViewModel.swift
//  TripPinGroupProject
//
//  Created by Mateja Markovic on 2025-12-12.
//
//  Prog 31975 Mateja Markovic 991750378
import Foundation
import CoreLocation

@MainActor
final class PinsViewModel: ObservableObject {
    @Published private(set) var pins: [TripPin] = []
    @Published var selectedCategory: PinCategory = .food
    @Published var selectedPinID: UUID?
    @Published var sortOption: SortOption = .dateNewest

    let store: PinStore
    let locationManager: LocationManager

    init(store: PinStore, locationManager: LocationManager) {
        self.store = store
        self.locationManager = locationManager
    }

    var filteredPins: [TripPin] {
        let byCategory = pins.filter { $0.category == selectedCategory }
        switch sortOption {
        case .dateNewest:
            return byCategory.sorted { $0.createdAt > $1.createdAt }
        case .dateOldest:
            return byCategory.sorted { $0.createdAt < $1.createdAt }
        case .titleAZ:
            return byCategory.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .titleZA:
            return byCategory.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedDescending }
        }
    }

    func load() async {
        do {
            pins = try await store.loadPins()
        } catch {
            print("load error:", error)
        }
    }

    func addPin(_ pin: TripPin) async {
        do {
            try await store.upsert(pin)
            pins = try await store.loadPins()
        } catch {
            print("add error:", error)
        }
    }

    func updatePin(_ pin: TripPin) async {
        do {
            try await store.upsert(pin)
            pins = try await store.loadPins()
        } catch {
            print("update error:", error)
        }
    }

    func deletePin(id: UUID) async {
        do {
            try await store.deletePin(id: id)
            pins = try await store.loadPins()
            if selectedPinID == id { selectedPinID = nil }
        } catch {
            print("delete error:", error)
        }
    }

    func updatePinCoordinate(pinID: UUID, coordinate: CLLocationCoordinate2D) async {
        do {
            try await store.updateCoordinate(id: pinID, coordinate: coordinate)
            pins = try await store.loadPins()
        } catch {
            print("coord update error:", error)
        }
    }
}
