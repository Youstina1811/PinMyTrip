//
//  TripPin.swift
//  TripPinGroupProject
//
//  Created by Mateja Markovic on 2025-12-12.
//  Prog 31975 Mateja Markovic 991750378
import Foundation
import CoreLocation

struct TripPin: Identifiable, Equatable, Codable {
    let id: UUID
    var title: String
    var note: String?
    var category: PinCategory
    var latitude: Double
    var longitude: Double
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        note: String? = nil,
        category: PinCategory,
        latitude: Double,
        longitude: Double,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.category = category
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
