//
//  VegetableDetailViewModel.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class VegetableDetailViewModel {
    private(set) var vegetable: Vegetable?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private let vegetableID: UUID
    private let client: VegetableClient
    private var hasLoaded = false

    init(vegetableID: UUID, client: VegetableClient) {
        self.vegetableID = vegetableID
        self.client = client
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        await load()
    }

    func load() async {
        isLoading = true
        errorMessage = nil

        do {
            let vegetable: Vegetable = try await client.fetchVegetableDetails(id: vegetableID.uuidString)
            self.vegetable = vegetable
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
