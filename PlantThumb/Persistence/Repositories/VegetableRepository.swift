//
//  VegetableRepository.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation
import SwiftData

@MainActor
struct VegetableRepository {
    private let modelContext: ModelContext
    private let client: VegetableClient

    init(modelContext: ModelContext, client: VegetableClient) {
        self.modelContext = modelContext
        self.client = client
    }

    func refreshVegetables(query: VegetableListQuery? = nil) async throws {
        let query = query ?? VegetableListQuery(
            page: 1,
            pageSize: 100,
            sort: APISort(field: .name, direction: .ascending)
        )
        let response: APICollectionResponse<Vegetable> = try await client.fetchVegetables(query: query)
        try VegetableRecordMapper.upsert(response.items, in: modelContext)
        try modelContext.save()
    }

    func refreshVegetableDetails(id: UUID) async throws {
        let vegetable: Vegetable = try await client.fetchVegetableDetails(id: id.uuidString)
        _ = try VegetableRecordMapper.upsert(vegetable, in: modelContext)
        try modelContext.save()
    }
}
