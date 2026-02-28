//
//  APIQueryItemConvertible.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

protocol APIQueryItemConvertible: Sendable {
    var queryItems: [URLQueryItem] { get }
}
