//
//  Endpoint.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

protocol Endpoint {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var queryItems: [URLQueryItem] { get }
    var body: Data? { get }
    var timeoutInterval: TimeInterval { get }
    var description: String { get }
}

extension Endpoint {
    var headers: [String: String] {
        ["Accept": "application/json"]
    }

    var queryItems: [URLQueryItem] {
        []
    }

    var body: Data? {
        nil
    }

    var timeoutInterval: TimeInterval {
        30
    }

    var description: String {
        url?.absoluteString ?? "\(method.rawValue) \(path)"
    }

    var url: URL? {
        let normalizedPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let endpointURL = normalizedPath.isEmpty ? baseURL : baseURL.appending(path: normalizedPath)

        guard var components = URLComponents(url: endpointURL, resolvingAgainstBaseURL: false) else {
            return nil
        }

        components.queryItems = queryItems.isEmpty ? nil : queryItems
        return components.url
    }
}
