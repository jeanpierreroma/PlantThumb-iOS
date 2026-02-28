//
//  VegetableClient.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

struct VegetableClient {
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

    func fetchVegetables<T: Decodable>(
        query: VegetableListQuery = VegetableListQuery(),
        as type: T.Type = T.self
    ) async throws -> T {
        try await request(VegetableEndpoint.list(baseURL: baseURL, query: query), as: type)
    }

    func fetchVegetableList(query: VegetableListQuery = VegetableListQuery()) async throws -> VegetableListPage {
        do {
            let resource: HTTPResource<VegetableListResponse> = try await httpClient.fetchResource(
                VegetableEndpoint.list(baseURL: baseURL, query: query)
            )

            return VegetableListPage(
                items: resource.value.items,
                links: resource.value.links,
                pagination: PaginationMetadata.from(headerValue: resource.headerValue(named: "X-Pagination")),
                headerLinks: PaginationLinkHeader.from(headerValue: resource.headerValue(named: "Link"))
            )
        } catch let networkError as NetworkError {
            throw APIClientError.network(networkError)
        } catch {
            throw APIClientError.unexpected(error)
        }
    }

    func fetchVegetableDetails<T: Decodable>(id: String, as type: T.Type = T.self) async throws -> T {
        try await request(VegetableEndpoint.details(baseURL: baseURL, id: id), as: type)
    }

    func createVegetable<Payload: Encodable, Response: Decodable>(
        _ payload: Payload,
        as type: Response.Type = Response.self
    ) async throws -> Response {
        try await request(
            VegetableEndpoint.create(baseURL: baseURL, body: try APIRequestEncoder.encode(payload, using: encoder)),
            as: type
        )
    }

    func updateVegetable<Payload: Encodable, Response: Decodable>(
        id: String,
        payload: Payload,
        as type: Response.Type = Response.self
    ) async throws -> Response {
        try await request(
            VegetableEndpoint.update(
                baseURL: baseURL,
                id: id,
                body: try APIRequestEncoder.encode(payload, using: encoder)
            ),
            as: type
        )
    }

    func deleteVegetable(id: String) async throws {
        do {
            try await httpClient.send(VegetableEndpoint.delete(baseURL: baseURL, id: id))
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
