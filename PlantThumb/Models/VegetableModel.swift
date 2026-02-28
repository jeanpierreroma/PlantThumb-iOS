//
//  VegetableModel.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

final class Vegetable: Codable, Identifiable {
    let id: UUID
    let sourceVegetableId: Int?
    let vegetableCode: String
    let catalogId: Int
    let name: String
    let description: String
    let thumbnailImage: String
    let seedDepth: String
    let germinationSoilTemp: String
    let daysToGermination: Int
    let sowIndoors: String
    let sowOutdoors: String
    let phRange: String
    let growingSoilTemp: String
    let spacingBeds: String
    let watering: String
    let light: String
    let goodCompanions: String
    let badCompanions: String
    let sowingDescription: String?
    let growingDescription: String
    let harvestDescription: String
    let active: Bool?
    let season: String
    let daysToHarvestSeeds: Int
    let daysToHarvestSeedlings: Int
    let healthBenefits: String
    let createdAt: Date
    let updatedAt: Date
    let pests: [Pest]
}
