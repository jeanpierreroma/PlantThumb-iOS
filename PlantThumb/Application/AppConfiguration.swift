//
//  AppConfiguration.swift
//  PlantThumb
//
//  Created by Roman Chornyi on 28.02.2026.
//

import Foundation

enum AppConfiguration {
    private static let apiBaseURLKey = "PLANTTHUMB_API_BASE_URL"
    private static let defaultAPIBaseURLString = "http://localhost:5017"

    static var apiBaseURL: URL {
        if
            let environmentValue = ProcessInfo.processInfo.environment[apiBaseURLKey],
            let environmentURL = URL(string: environmentValue)
        {
            return environmentURL
        }

        if
            let infoValue = Bundle.main.object(forInfoDictionaryKey: apiBaseURLKey) as? String,
            let infoURL = URL(string: infoValue)
        {
            return infoURL
        }

        return URL(string: defaultAPIBaseURLString)!
    }
}
