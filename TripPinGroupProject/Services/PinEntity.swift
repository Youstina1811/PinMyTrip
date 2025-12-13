//
//  PinEntity.swift
//  TripPinGroupProject
//
//  Created by Mateja Markovic on 2025-12-12.
//
//  Prog 31975 Mateja Markovic 991750378

import Foundation

extension PinEntity {
    func toModel() -> TripPin? {
        guard let id = id,
              let title = title,
              let categoryRaw = category,
              let category = PinCategory(rawValue: categoryRaw),
              let createdAt = createdAt,
              let updatedAt = updatedAt
        else { return nil }

        return TripPin(
            id: id,
            title: title,
            note: note,
            category: category,
            latitude: latitude,
            longitude: longitude,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    func apply(model: TripPin) {
        id = model.id
        title = model.title
        note = model.note
        category = model.category.rawValue
        latitude = model.latitude
        longitude = model.longitude
        createdAt = model.createdAt
        updatedAt = model.updatedAt
    }
}
