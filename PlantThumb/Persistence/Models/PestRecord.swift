//
//  PestRecord.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation
import SwiftData

@Model
final class PestRecord {
    @Attribute(.unique) var id: UUID
    var vegetableId: UUID
    var name: String
    var pestDescription: String
    var symptoms: String
    var treatment: String
    var photo: String
    var createdAt: Date
    var updatedAt: Date

    var vegetable: VegetableRecord?

    init(
        id: UUID,
        vegetableId: UUID,
        name: String = "",
        pestDescription: String = "",
        symptoms: String = "",
        treatment: String = "",
        photo: String = "",
        createdAt: Date = .distantPast,
        updatedAt: Date = .distantPast,
        vegetable: VegetableRecord? = nil
    ) {
        self.id = id
        self.vegetableId = vegetableId
        self.name = name
        self.pestDescription = pestDescription
        self.symptoms = symptoms
        self.treatment = treatment
        self.photo = photo
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.vegetable = vegetable
    }
}
