//
//  VegetableListItem.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

struct VegetableListItem: Decodable, Identifiable, Hashable {
    let id: UUID
    let sourceVegetableId: Int?
    let vegetableCode: String
    let catalogId: Int
    let name: String
    let description: String
    let thumbnailImage: URL?
    let season: String
    let daysToGermination: Int
    let daysToHarvestSeeds: Int
    let daysToHarvestSeedlings: Int
    let pestCount: Int
    let createdAt: Date
    let updatedAt: Date
    let links: [APILink]

    func matches(_ query: String, in field: VegetableFilterField) -> Bool {
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedQuery.isEmpty else {
            return true
        }

        let candidate: String = switch field {
        case .name:
            name
        case .description:
            description
        case .vegetableCode:
            vegetableCode
        case .season:
            season
        }

        return candidate.localizedCaseInsensitiveContains(normalizedQuery)
    }
}

struct VegetableListResponse: Decodable {
    let items: [VegetableListItem]
    let links: [APILink]
}

struct VegetableListPage {
    let items: [VegetableListItem]
    let links: [APILink]
    let pagination: PaginationMetadata?
    let headerLinks: PaginationLinkHeader
}

enum VegetableFilterField: String, CaseIterable, Identifiable {
    case name
    case description
    case vegetableCode
    case season

    var id: String { rawValue }

    var title: String {
        switch self {
        case .name:
            "Name"
        case .description:
            "Description"
        case .vegetableCode:
            "Code"
        case .season:
            "Season"
        }
    }

    var prompt: String {
        switch self {
        case .name:
            "Search by name"
        case .description:
            "Search by description"
        case .vegetableCode:
            "Search by code"
        case .season:
            "Search by season"
        }
    }
}
