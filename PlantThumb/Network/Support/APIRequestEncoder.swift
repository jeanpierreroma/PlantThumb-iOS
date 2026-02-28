//
//  APIRequestEncoder.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

enum APIRequestEncoder {
    static func encode<T: Encodable>(
        _ value: T,
        using encoder: JSONEncoder = JSONEncoder()
    ) throws -> Data {
        try encoder.encode(value)
    }
}
