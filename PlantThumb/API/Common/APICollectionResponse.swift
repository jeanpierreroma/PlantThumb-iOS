//
//  APICollectionResponse.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

struct APICollectionResponse<Item: Decodable>: Decodable {
    let items: [Item]
    let page: Int?
    let pageSize: Int?
    let totalCount: Int?

    init(items: [Item], page: Int? = nil, pageSize: Int? = nil, totalCount: Int? = nil) {
        self.items = items
        self.page = page
        self.pageSize = pageSize
        self.totalCount = totalCount
    }

    init(from decoder: Decoder) throws {
        if var container = try? decoder.unkeyedContainer() {
            var items: [Item] = []

            while !container.isAtEnd {
                items.append(try container.decode(Item.self))
            }

            self.init(items: items)
            return
        }

        let container = try decoder.container(keyedBy: CodingKeys.self)
        let items =
            try container.decodeIfPresent([Item].self, forKey: .items)
            ?? container.decodeIfPresent([Item].self, forKey: .data)
            ?? container.decodeIfPresent([Item].self, forKey: .results)

        guard let items else {
            throw DecodingError.keyNotFound(
                CodingKeys.items,
                DecodingError.Context(
                    codingPath: decoder.codingPath,
                    debugDescription: "Expected a collection response under items, data, or results."
                )
            )
        }

        self.init(
            items: items,
            page: try container.decodeIfPresent(Int.self, forKey: .page),
            pageSize: try container.decodeIfPresent(Int.self, forKey: .pageSize),
            totalCount:
                try container.decodeIfPresent(Int.self, forKey: .totalCount)
                ?? container.decodeIfPresent(Int.self, forKey: .totalItems)
                ?? container.decodeIfPresent(Int.self, forKey: .count)
        )
    }

    private enum CodingKeys: String, CodingKey {
        case items
        case data
        case results
        case page
        case pageSize
        case totalCount
        case totalItems
        case count
    }
}
