//
//  APILink.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

struct APILink: Codable, Hashable {
    let rel: String
    let href: URL
    let method: HTTPMethod
}
