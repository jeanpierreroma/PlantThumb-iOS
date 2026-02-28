//
//  VegetableListViewModel.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class VegetableListViewModel {
    private(set) var vegetables: [VegetableListItem] = []
    private(set) var collectionLinks: [APILink] = []
    private(set) var pagination: PaginationMetadata?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    var page = 1
    var pageSize = 20
    var sortField: VegetableSortField = .name
    var sortDirection: APISort<VegetableSortField>.SortDirection = .ascending
    var filterField: VegetableFilterField = .name
    var filterText = ""

    private let client: VegetableClient
    private var hasLoaded = false
    private var headerLinks: PaginationLinkHeader = .empty

    init(client: VegetableClient) {
        self.client = client
    }

    var visibleVegetables: [VegetableListItem] {
        vegetables.filter { $0.matches(filterText, in: filterField) }
    }

    var canLoadPreviousPage: Bool {
        if let hasPreviousPage = pagination?.hasPreviousPage {
            return hasPreviousPage
        }

        if headerLinks["prev"] != nil || headerLinks["previous"] != nil {
            return true
        }

        return page > 1
    }

    var canLoadNextPage: Bool {
        if let hasNextPage = pagination?.hasNextPage {
            return hasNextPage
        }

        if let totalPages = pagination?.totalPages {
            return page < totalPages
        }

        if headerLinks["next"] != nil {
            return true
        }

        return vegetables.count == pageSize
    }

    var paginationSummary: String {
        let totalPages = pagination?.totalPages ?? max(page, 1)
        let totalCountText: String

        if let totalCount = pagination?.totalCount {
            totalCountText = "\(totalCount) total"
        } else {
            totalCountText = "\(vegetables.count) loaded"
        }

        return "Page \(page) of \(totalPages) • \(totalCountText)"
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
            let response = try await client.fetchVegetableList(query: makeQuery())
            vegetables = response.items
            collectionLinks = response.links
            pagination = response.pagination
            headerLinks = response.headerLinks

            if let currentPage = response.pagination?.currentPage {
                page = currentPage
            }

            if let currentPageSize = response.pagination?.pageSize {
                pageSize = currentPageSize
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func applyQuery() async {
        page = max(page, 1)
        await load()
    }

    func resetQuery() async {
        page = 1
        pageSize = 20
        sortField = .name
        sortDirection = .ascending
        filterField = .name
        filterText = ""
        await load()
    }

    func loadNextPage() async {
        guard canLoadNextPage else { return }
        page += 1
        await load()
    }

    func loadPreviousPage() async {
        guard canLoadPreviousPage else { return }
        page = max(page - 1, 1)
        await load()
    }

    func selfLink() -> URL? {
        collectionLinks.first(where: { $0.rel == "self" })?.href ?? headerLinks["self"]
    }

    func dismissError() {
        errorMessage = nil
    }

    private func makeQuery() -> VegetableListQuery {
        VegetableListQuery(
            page: page,
            pageSize: pageSize,
            sort: APISort(field: sortField, direction: sortDirection),
            filter: filterText.isEmpty ? nil : filterText
        )
    }
}

extension VegetableSortField {
    var title: String {
        switch self {
        case .name:
            "Name"
        case .vegetableCode:
            "Code"
        case .catalogId:
            "Catalog"
        case .daysToGermination:
            "Germination"
        case .daysToHarvestSeeds:
            "Harvest Seeds"
        case .daysToHarvestSeedlings:
            "Harvest Seedlings"
        case .createdAt:
            "Created"
        case .updatedAt:
            "Updated"
        }
    }
}
