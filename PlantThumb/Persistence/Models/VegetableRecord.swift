//
//  VegetableRecord.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation
import SwiftData

@Model
final class VegetableRecord {
    @Attribute(.unique) var id: UUID
    var sourceVegetableId: Int?
    var vegetableCode: String
    var catalogId: Int
    var name: String
    var vegetableDescription: String
    var thumbnailImage: String
    var seedDepth: String
    var germinationSoilTemp: String
    var daysToGermination: Int
    var sowIndoors: String
    var sowOutdoors: String
    var phRange: String
    var growingSoilTemp: String
    var spacingBeds: String
    var watering: String
    var light: String
    var goodCompanions: String
    var badCompanions: String
    var sowingDescription: String?
    var growingDescription: String
    var harvestDescription: String
    var active: Bool?
    var season: String
    var daysToHarvestSeeds: Int
    var daysToHarvestSeedlings: Int
    var healthBenefits: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \PestRecord.vegetable)
    var pests: [PestRecord]

    init(
        id: UUID,
        sourceVegetableId: Int? = nil,
        vegetableCode: String = "",
        catalogId: Int = 0,
        name: String = "",
        vegetableDescription: String = "",
        thumbnailImage: String = "",
        seedDepth: String = "",
        germinationSoilTemp: String = "",
        daysToGermination: Int = 0,
        sowIndoors: String = "",
        sowOutdoors: String = "",
        phRange: String = "",
        growingSoilTemp: String = "",
        spacingBeds: String = "",
        watering: String = "",
        light: String = "",
        goodCompanions: String = "",
        badCompanions: String = "",
        sowingDescription: String? = nil,
        growingDescription: String = "",
        harvestDescription: String = "",
        active: Bool? = nil,
        season: String = "",
        daysToHarvestSeeds: Int = 0,
        daysToHarvestSeedlings: Int = 0,
        healthBenefits: String = "",
        createdAt: Date = .distantPast,
        updatedAt: Date = .distantPast,
        pests: [PestRecord] = []
    ) {
        self.id = id
        self.sourceVegetableId = sourceVegetableId
        self.vegetableCode = vegetableCode
        self.catalogId = catalogId
        self.name = name
        self.vegetableDescription = vegetableDescription
        self.thumbnailImage = thumbnailImage
        self.seedDepth = seedDepth
        self.germinationSoilTemp = germinationSoilTemp
        self.daysToGermination = daysToGermination
        self.sowIndoors = sowIndoors
        self.sowOutdoors = sowOutdoors
        self.phRange = phRange
        self.growingSoilTemp = growingSoilTemp
        self.spacingBeds = spacingBeds
        self.watering = watering
        self.light = light
        self.goodCompanions = goodCompanions
        self.badCompanions = badCompanions
        self.sowingDescription = sowingDescription
        self.growingDescription = growingDescription
        self.harvestDescription = harvestDescription
        self.active = active
        self.season = season
        self.daysToHarvestSeeds = daysToHarvestSeeds
        self.daysToHarvestSeedlings = daysToHarvestSeedlings
        self.healthBenefits = healthBenefits
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.pests = pests
    }
}
