//
//  APIClientError.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

enum APIClientError: Error {
    case network(NetworkError)
    case unexpected(Error)
}

extension APIClientError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .network(let error):
            error.localizedDescription
        case .unexpected(let error):
            error.localizedDescription
        }
    }
}
