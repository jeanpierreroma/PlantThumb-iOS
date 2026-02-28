//
//  PestClient.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

struct PestClient {
    private let httpClient: HTTPClient
    private let baseURL: URL
    private let encoder: JSONEncoder

    init(
        baseURL: URL,
        httpClient: HTTPClient = .shared,
        encoder: JSONEncoder = JSONEncoder()
    ) {
        self.baseURL = baseURL
        self.httpClient = httpClient
        self.encoder = encoder
    }

    func fetchPests<T: Decodable>(
        query: PestListQuery = PestListQuery(),
        as type: T.Type = T.self
    ) async throws -> T {
        try await request(PestEndpoint.list(baseURL: baseURL, query: query), as: type)
    }

    func fetchPestDetails<T: Decodable>(id: String, as type: T.Type = T.self) async throws -> T {
        try await request(PestEndpoint.details(baseURL: baseURL, id: id), as: type)
    }

    func createPest<Payload: Encodable, Response: Decodable>(
        _ payload: Payload,
        as type: Response.Type = Response.self
    ) async throws -> Response {
        try await request(
            PestEndpoint.create(baseURL: baseURL, body: try APIRequestEncoder.encode(payload, using: encoder)),
            as: type
        )
    }

    func updatePest<Payload: Encodable, Response: Decodable>(
        id: String,
        payload: Payload,
        as type: Response.Type = Response.self
    ) async throws -> Response {
        try await request(
            PestEndpoint.update(
                baseURL: baseURL,
                id: id,
                body: try APIRequestEncoder.encode(payload, using: encoder)
            ),
            as: type
        )
    }

    func deletePest(id: String) async throws {
        do {
            try await httpClient.send(PestEndpoint.delete(baseURL: baseURL, id: id))
        } catch let networkError as NetworkError {
            throw APIClientError.network(networkError)
        } catch {
            throw APIClientError.unexpected(error)
        }
    }

    private func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T {
        do {
            return try await httpClient.fetch(endpoint, as: type)
        } catch let networkError as NetworkError {
            throw APIClientError.network(networkError)
        } catch {
            throw APIClientError.unexpected(error)
        }
    }
}
