//
//  PestRepository.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation
import SwiftData

@MainActor
struct PestRepository {
    private let modelContext: ModelContext
    private let client: PestClient

    init(modelContext: ModelContext, client: PestClient) {
        self.modelContext = modelContext
        self.client = client
    }

    func refreshPests(query: PestListQuery? = nil) async throws {
        let query = query ?? PestListQuery(
            page: 1,
            pageSize: 100,
            sort: APISort(field: .name, direction: .ascending)
        )
        let response: APICollectionResponse<Pest> = try await client.fetchPests(query: query)
        try PestRecordMapper.upsert(response.items, in: modelContext)
        try modelContext.save()
    }

    func refreshPestDetails(id: UUID) async throws {
        let pest: Pest = try await client.fetchPestDetails(id: id.uuidString)
        _ = try PestRecordMapper.upsert(pest, in: modelContext)
        try modelContext.save()
    }
}
