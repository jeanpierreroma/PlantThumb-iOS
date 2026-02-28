//
//  HTTPClient.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation
import OSLog

struct HTTPClient {
    static let shared = HTTPClient()

    private let session: URLSession
    private let decoder: JSONDecoder
    private let logger: Logger

    init(
        session: URLSession = .shared,
        decoder: JSONDecoder = HTTPClient.makeDecoder(),
        logger: Logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "App", category: "Network")
    ) {
        self.session = session
        self.decoder = decoder
        self.logger = logger
    }

    func fetch<T: Decodable>(_ endpoint: Endpoint, as type: T.Type = T.self) async throws -> T {
        let resource = try await fetchResource(endpoint, as: type)
        return resource.value
    }

    func fetchResource<T: Decodable>(_ endpoint: Endpoint, as type: T.Type = T.self) async throws -> HTTPResource<T> {
        let execution = try await execute(endpoint)
        let decodedValue = try decode(
            type,
            from: execution.data,
            response: execution.response,
            context: execution.context,
            startedAt: execution.startedAt
        )

        return HTTPResource(value: decodedValue, response: execution.response)
    }

    func send(_ endpoint: Endpoint) async throws {
        _ = try await execute(endpoint)
    }

    private func makeRequestContext(for endpoint: Endpoint) throws -> RequestContext {
        let request = try buildRequest(for: endpoint)
        let method = request.httpMethod ?? endpoint.method.rawValue
        let endpointDescription = request.url?.absoluteString ?? endpoint.description

        return RequestContext(request: request, method: method, endpointDescription: endpointDescription)
    }

    private func buildRequest(for endpoint: Endpoint) throws -> URLRequest {
        guard let url = endpoint.url else {
            logger.error("Invalid URL endpoint=\(endpoint.description, privacy: .public)")
            throw NetworkError.invalidURL(endpoint: endpoint.description)
        }

        var request = URLRequest(url: url, timeoutInterval: endpoint.timeoutInterval)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body

        endpoint.headers.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }

        return request
    }

    private func execute(_ endpoint: Endpoint) async throws -> ExecutionResult {
        let context = try makeRequestContext(for: endpoint)
        let requestStartedAt = Date()

        logRequestStart(using: context)

        let (data, response) = try await performRequest(with: context, startedAt: requestStartedAt)
        try validate(response, data: data, context: context, startedAt: requestStartedAt)

        return ExecutionResult(
            data: data,
            response: response,
            context: context,
            startedAt: requestStartedAt
        )
    }

    private func performRequest(with context: RequestContext, startedAt: Date) async throws -> (Data, HTTPURLResponse) {
        do {
            let (data, response) = try await session.data(for: context.request)

            guard let httpResponse = response as? HTTPURLResponse else {
                logger.error("Invalid response type endpoint=\(context.endpointDescription, privacy: .public)")
                throw NetworkError.invalidResponse(endpoint: context.endpointDescription)
            }

            return (data, httpResponse)
        } catch let error as NetworkError {
            throw error
        } catch {
            logger.error("Request failed method=\(context.method, privacy: .public) endpoint=\(context.endpointDescription, privacy: .public) durationMs=\(durationInMilliseconds(since: startedAt)) error=\(String(reflecting: error), privacy: .public)")
            throw NetworkError.requestFailed(endpoint: context.endpointDescription, underlying: error)
        }
    }

    private func validate(
        _ response: HTTPURLResponse,
        data: Data,
        context: RequestContext,
        startedAt: Date
    ) throws {
        guard (200...299).contains(response.statusCode) else {
            logger.error("Unexpected status code method=\(context.method, privacy: .public) endpoint=\(context.endpointDescription, privacy: .public) status=\(response.statusCode) bytes=\(data.count) durationMs=\(durationInMilliseconds(since: startedAt))")
            throw NetworkError.unexpectedStatusCode(endpoint: context.endpointDescription, statusCode: response.statusCode)
        }
    }

    private func decode<T: Decodable>(
        _ type: T.Type,
        from data: Data,
        response: HTTPURLResponse,
        context: RequestContext,
        startedAt: Date
    ) throws -> T {
        do {
            let decodedValue = try decoder.decode(type, from: data)
            logger.info("Request succeeded method=\(context.method, privacy: .public) endpoint=\(context.endpointDescription, privacy: .public) status=\(response.statusCode) bytes=\(data.count) durationMs=\(durationInMilliseconds(since: startedAt))")
            return decodedValue
        } catch {
            logger.error("Decode failed endpoint=\(context.endpointDescription, privacy: .public) error=\(String(reflecting: error), privacy: .public)")
            throw NetworkError.decodingFailed(endpoint: context.endpointDescription, underlying: error)
        }
    }

    private func logRequestStart(using context: RequestContext) {
        logger.debug("Request started method=\(context.method, privacy: .public) endpoint=\(context.endpointDescription, privacy: .public)")
    }

    private func durationInMilliseconds(since startDate: Date) -> Int {
        Int(Date().timeIntervalSince(startDate) * 1000)
    }

    nonisolated private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom(Self.decodeDate)
        return decoder
    }

    nonisolated private static func decodeDate(from decoder: Decoder) throws -> Date {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(String.self)

        if let date = DateDecodingFormatter.fractionalSeconds.date(from: value) {
            return date
        }

        if let date = DateDecodingFormatter.standard.date(from: value) {
            return date
        }

        throw DecodingError.dataCorruptedError(
            in: container,
            debugDescription: "Invalid date value: \(value)"
        )
    }

    private struct RequestContext {
        let request: URLRequest
        let method: String
        let endpointDescription: String
    }

    private struct ExecutionResult {
        let data: Data
        let response: HTTPURLResponse
        let context: RequestContext
        let startedAt: Date
    }
}

private enum DateDecodingFormatter {
    nonisolated static let fractionalSeconds: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    nonisolated static let standard: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()
}
