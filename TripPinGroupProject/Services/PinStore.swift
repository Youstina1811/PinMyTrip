//
//  PinStore.swift
//  TripPinGroupProject
//
//  Created by Mateja Markovic on 2025-12-12.
//
//  Prog 31975 Mateja Markovic 991750378
import Foundation
import CoreLocation

protocol PinStore {
    func loadPins() async throws -> [TripPin]
    func upsert(_ pin: TripPin) async throws
    func deletePin(id: UUID) async throws
    func updateCoordinate(id: UUID, coordinate: CLLocationCoordinate2D) async throws
}

