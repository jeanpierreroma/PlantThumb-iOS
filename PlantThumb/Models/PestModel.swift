//
//  PestModel.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

final class Pest: Codable, Identifiable {
    let id: UUID
    let vegetableId: UUID
    let name: String
    let description: String
    let symptoms: String
    let treatment: String
    let photo: String
    let createdAt: Date
    let updatedAt: Date
    let vegetable: Vegetable?
}
