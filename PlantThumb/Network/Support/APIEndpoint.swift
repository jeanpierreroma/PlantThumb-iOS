//
//  APIEndpoint.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

struct APIEndpoint: Endpoint {
    static let jsonHeaders = [
        "Accept": "application/json",
        "Content-Type": "application/json"
    ]

    let baseURL: URL
    let path: String
    let method: HTTPMethod
    let headers: [String: String]
    let queryItems: [URLQueryItem]
    let body: Data?
    let timeoutInterval: TimeInterval

    init(
        baseURL: URL,
        path: String,
        method: HTTPMethod = .get,
        headers: [String: String] = ["Accept": "application/json"],
        queryItems: [URLQueryItem] = [],
        body: Data? = nil,
        timeoutInterval: TimeInterval = 30
    ) {
        self.baseURL = baseURL
        self.path = path
        self.method = method
        self.headers = headers
        self.queryItems = queryItems
        self.body = body
        self.timeoutInterval = timeoutInterval
    }
}
