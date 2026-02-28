//
//  VegetableRecordMapper.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation
import SwiftData

enum VegetableRecordMapper {
    @MainActor
    static func upsert(_ vegetables: [Vegetable], in modelContext: ModelContext) throws {
        for vegetable in vegetables {
            _ = try upsert(vegetable, in: modelContext)
        }
    }

    @MainActor
    @discardableResult
    static func upsert(_ vegetable: Vegetable, in modelContext: ModelContext) throws -> VegetableRecord {
        let record = try upsertShallow(vegetable, in: modelContext)
        let incomingPestIDs = Set(vegetable.pests.map(\.id))

        for existingPest in record.pests where !incomingPestIDs.contains(existingPest.id) {
            modelContext.delete(existingPest)
        }

        let pestRecords = try vegetable.pests.map { pest in
            try PestRecordMapper.upsert(pest, attachedTo: record, in: modelContext)
        }

        record.pests = pestRecords
        return record
    }

    @MainActor
    @discardableResult
    static func upsertShallow(_ vegetable: Vegetable, in modelContext: ModelContext) throws -> VegetableRecord {
        let record = try fetchRecord(id: vegetable.id, in: modelContext) ?? {
            let newRecord = VegetableRecord(id: vegetable.id)
            modelContext.insert(newRecord)
            return newRecord
        }()

        record.sourceVegetableId = vegetable.sourceVegetableId
        record.vegetableCode = vegetable.vegetableCode
        record.catalogId = vegetable.catalogId
        record.name = vegetable.name
        record.vegetableDescription = vegetable.description
        record.thumbnailImage = vegetable.thumbnailImage
        record.seedDepth = vegetable.seedDepth
        record.germinationSoilTemp = vegetable.germinationSoilTemp
        record.daysToGermination = vegetable.daysToGermination
        record.sowIndoors = vegetable.sowIndoors
        record.sowOutdoors = vegetable.sowOutdoors
        record.phRange = vegetable.phRange
        record.growingSoilTemp = vegetable.growingSoilTemp
        record.spacingBeds = vegetable.spacingBeds
        record.watering = vegetable.watering
        record.light = vegetable.light
        record.goodCompanions = vegetable.goodCompanions
        record.badCompanions = vegetable.badCompanions
        record.sowingDescription = vegetable.sowingDescription
        record.growingDescription = vegetable.growingDescription
        record.harvestDescription = vegetable.harvestDescription
        record.active = vegetable.active
        record.season = vegetable.season
        record.daysToHarvestSeeds = vegetable.daysToHarvestSeeds
        record.daysToHarvestSeedlings = vegetable.daysToHarvestSeedlings
        record.healthBenefits = vegetable.healthBenefits
        record.createdAt = vegetable.createdAt
        record.updatedAt = vegetable.updatedAt

        return record
    }

    @MainActor
    static func fetchRecord(id: UUID, in modelContext: ModelContext) throws -> VegetableRecord? {
        let descriptor = FetchDescriptor<VegetableRecord>(
            predicate: #Predicate<VegetableRecord> { record in
                record.id == id
            }
        )

        return try modelContext.fetch(descriptor).first
    }
}
