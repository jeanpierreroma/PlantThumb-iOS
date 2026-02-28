//
//  HTTPResource.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

struct HTTPResource<Value> {
    let value: Value
    let response: HTTPURLResponse

    func headerValue(named name: String) -> String? {
        for (key, value) in response.allHeaderFields {
            guard let key = key as? String, key.caseInsensitiveCompare(name) == .orderedSame else {
                continue
            }

            return value as? String
        }

        return nil
    }
}
