//
//  PestEndpoint.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

enum PestEndpoint {
    private static let path = "/api/v1/pests"

    static func list(baseURL: URL, query: PestListQuery = PestListQuery()) -> APIEndpoint {
        APIEndpoint(baseURL: baseURL, path: path, queryItems: query.queryItems)
    }

    static func details(baseURL: URL, id: String) -> APIEndpoint {
        APIEndpoint(baseURL: baseURL, path: "\(path)/\(id)")
    }

    static func create(baseURL: URL, body: Data) -> APIEndpoint {
        APIEndpoint(
            baseURL: baseURL,
            path: path,
            method: .post,
            headers: APIEndpoint.jsonHeaders,
            body: body
        )
    }

    static func update(baseURL: URL, id: String, body: Data) -> APIEndpoint {
        APIEndpoint(
            baseURL: baseURL,
            path: "\(path)/\(id)",
            method: .put,
            headers: APIEndpoint.jsonHeaders,
            body: body
        )
    }

    static func delete(baseURL: URL, id: String) -> APIEndpoint {
        APIEndpoint(baseURL: baseURL, path: "\(path)/\(id)", method: .delete)
    }
}

struct PestListQuery: APIQueryItemConvertible {
    let page: Int?
    let pageSize: Int?
    let sort: APISort<PestSortField>?
    let filter: String?
    let vegetableId: String?

    nonisolated init(
        page: Int? = nil,
        pageSize: Int? = nil,
        sort: APISort<PestSortField>? = nil,
        filter: String? = nil,
        vegetableId: String? = nil
    ) {
        self.page = page
        self.pageSize = pageSize
        self.sort = sort
        self.filter = filter
        self.vegetableId = vegetableId
    }

    nonisolated var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []

        if let page {
            items.append(URLQueryItem(name: "page", value: String(page)))
        }

        if let pageSize {
            items.append(URLQueryItem(name: "pageSize", value: String(pageSize)))
        }

        if let sort {
            items.append(URLQueryItem(name: "sort", value: sort.value))
        }

        if let filter, !filter.isEmpty {
            items.append(URLQueryItem(name: "filter", value: filter))
        }

        if let vegetableId, !vegetableId.isEmpty {
            items.append(URLQueryItem(name: "vegetableId", value: vegetableId))
        }

        return items
    }
}

enum PestSortField: String, Sendable {
    case name
    case vegetableName
    case createdAt
    case updatedAt
}
