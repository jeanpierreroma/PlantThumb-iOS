//
//  NetworkError.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

enum NetworkError: Error {
    case invalidURL(endpoint: String)
    case requestFailed(endpoint: String, underlying: Error)
    case invalidResponse(endpoint: String)
    case unexpectedStatusCode(endpoint: String, statusCode: Int)
    case decodingFailed(endpoint: String, underlying: Error)
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL(let endpoint):
            "Invalid URL for endpoint \(endpoint)."
        case .requestFailed(let endpoint, _):
            "Request failed for endpoint \(endpoint)."
        case .invalidResponse(let endpoint):
            "Received an invalid response from endpoint \(endpoint)."
        case .unexpectedStatusCode(let endpoint, let statusCode):
            "Endpoint \(endpoint) returned status code \(statusCode)."
        case .decodingFailed(let endpoint, _):
            "Failed to decode the response from endpoint \(endpoint)."
        }
    }
}
