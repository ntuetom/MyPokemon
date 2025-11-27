//
//  NetworkService.swift
//  MyPokemon
//
//  Created on 2025-11-27.
//

import Foundation

protocol NetworkServiceProtocol {
    func request<T: Decodable>(url: URL) async throws -> T
}

class NetworkService: NetworkServiceProtocol {

    static let shared = NetworkService()

    private let session: URLSession
    private let decoder: JSONDecoder

    private init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    /// 核心請求方法 - 使用 async/await
    /// - Parameter url: 請求的 URL
    /// - Returns: 解碼後的泛型資料
    /// - Throws: NetworkError
    func request<T: Decodable>(url: URL) async throws -> T {
        do {
            let (data, response) = try await session.data(from: url)

            // 檢查 HTTP 狀態碼
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.unknown
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                throw NetworkError.httpError(httpResponse.statusCode)
            }

            // 解碼資料
            do {
                let decodedData = try decoder.decode(T.self, from: data)
                return decodedData
            } catch {
                throw NetworkError.decodingError(error)
            }

        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.requestFailed(error)
        }
    }
}
