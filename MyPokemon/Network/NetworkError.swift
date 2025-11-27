//
//  NetworkError.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingError(Error)
    case httpError(Int)
    case requestFailed(Error)
    case unknown
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received from server"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .httpError(let statusCode):
            return "HTTP Error: \(statusCode)"
        case .requestFailed(let error):
            return "Request failed: \(error.localizedDescription)"
        case .unknown:
            return "Unknown error occurred"
        }
    }
}
