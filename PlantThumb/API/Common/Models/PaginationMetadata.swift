//
//  PaginationMetadata.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

struct PaginationMetadata {
    let currentPage: Int?
    let pageSize: Int?
    let totalCount: Int?
    let totalPages: Int?
    let hasPreviousPage: Bool?
    let hasNextPage: Bool?

    static func from(headerValue: String?) -> PaginationMetadata? {
        guard
            let headerValue,
            let data = headerValue.data(using: .utf8),
            let jsonObject = try? JSONSerialization.jsonObject(with: data),
            let dictionary = jsonObject as? [String: Any]
        else {
            return nil
        }

        func intValue(_ keys: [String]) -> Int? {
            for key in keys {
                if let value = dictionary[key] as? Int {
                    return value
                }

                if let value = dictionary[key] as? String, let intValue = Int(value) {
                    return intValue
                }
            }

            return nil
        }

        func boolValue(_ keys: [String]) -> Bool? {
            for key in keys {
                if let value = dictionary[key] as? Bool {
                    return value
                }

                if let value = dictionary[key] as? String {
                    switch value.lowercased() {
                    case "true":
                        return true
                    case "false":
                        return false
                    default:
                        continue
                    }
                }
            }

            return nil
        }

        return PaginationMetadata(
            currentPage: intValue(["currentPage", "CurrentPage", "page", "Page"]),
            pageSize: intValue(["pageSize", "PageSize"]),
            totalCount: intValue(["totalCount", "TotalCount", "count", "Count"]),
            totalPages: intValue(["totalPages", "TotalPages"]),
            hasPreviousPage: boolValue(["hasPreviousPage", "HasPreviousPage", "hasPrevious", "HasPrevious"]),
            hasNextPage: boolValue(["hasNextPage", "HasNextPage", "hasNext", "HasNext"])
        )
    }
}

struct PaginationLinkHeader {
    let relations: [String: URL]

    static let empty = PaginationLinkHeader(relations: [:])

    static func from(headerValue: String?) -> PaginationLinkHeader {
        guard let headerValue, !headerValue.isEmpty else {
            return .empty
        }

        let segments = headerValue.split(separator: ",")
        var relations: [String: URL] = [:]

        for segment in segments {
            let components = segment.split(separator: ";").map {
                $0.trimmingCharacters(in: .whitespacesAndNewlines)
            }

            guard
                let urlComponent = components.first,
                urlComponent.hasPrefix("<"),
                urlComponent.hasSuffix(">"),
                let url = URL(string: String(urlComponent.dropFirst().dropLast()))
            else {
                continue
            }

            let relation = components
                .dropFirst()
                .first { $0.hasPrefix("rel=") }
                .map { $0.replacingOccurrences(of: "rel=", with: "") }
                .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "\"")) }

            if let relation, !relation.isEmpty {
                relations[relation] = url
            }
        }

        return PaginationLinkHeader(relations: relations)
    }

    subscript(relation: String) -> URL? {
        relations[relation]
    }
}
