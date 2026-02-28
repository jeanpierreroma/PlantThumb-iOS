//
//  APISort.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

struct APISort<Field: RawRepresentable & Sendable>: Sendable where Field.RawValue == String {
    let field: Field
    let direction: SortDirection

    nonisolated var value: String {
        switch direction {
        case .ascending:
            field.rawValue
        case .descending:
            "-\(field.rawValue)"
        }
    }
}

extension APISort {
    enum SortDirection: Sendable {
        case ascending
        case descending
    }
}
