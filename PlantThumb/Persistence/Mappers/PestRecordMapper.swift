//
//  PestRecordMapper.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation
import SwiftData

enum PestRecordMapper {
    @MainActor
    static func upsert(_ pests: [Pest], in modelContext: ModelContext) throws {
        for pest in pests {
            _ = try upsert(pest, in: modelContext)
        }
    }

    @MainActor
    @discardableResult
    static func upsert(
        _ pest: Pest,
        attachedTo vegetableRecord: VegetableRecord? = nil,
        in modelContext: ModelContext
    ) throws -> PestRecord {
        let record = try fetchRecord(id: pest.id, in: modelContext) ?? {
            let newRecord = PestRecord(id: pest.id, vegetableId: pest.vegetableId)
            modelContext.insert(newRecord)
            return newRecord
        }()

        record.vegetableId = pest.vegetableId
        record.name = pest.name
        record.pestDescription = pest.description
        record.symptoms = pest.symptoms
        record.treatment = pest.treatment
        record.photo = pest.photo
        record.createdAt = pest.createdAt
        record.updatedAt = pest.updatedAt

        if let vegetableRecord {
            record.vegetable = vegetableRecord
        } else if let nestedVegetable = pest.vegetable {
            record.vegetable = try VegetableRecordMapper.upsertShallow(nestedVegetable, in: modelContext)
        } else {
            record.vegetable = try VegetableRecordMapper.fetchRecord(id: pest.vegetableId, in: modelContext)
        }

        return record
    }

    @MainActor
    static func fetchRecord(id: UUID, in modelContext: ModelContext) throws -> PestRecord? {
        let descriptor = FetchDescriptor<PestRecord>(
            predicate: #Predicate<PestRecord> { record in
                record.id == id
            }
        )

        return try modelContext.fetch(descriptor).first
    }
}
