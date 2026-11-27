//
//  BookAPIService.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation

/// Fetches book catalog and detail JSON payloads from remote endpoints via `URLSession`.
final class BookAPIService: BookServiceProtocol {

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Retrieves the full list of available books.
    func getBookList() async throws -> [BookListModel] {
        let urlString = APIEndpoints.bookList
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        // Ensure HTTP status code indicates success
        guard let response = response as? HTTPURLResponse,
              (200...299).contains(response.statusCode) else {
            throw NetworkError.invalidResponse
        }

        do {
            return try JSONDecoder().decode([BookListModel].self, from: data)
        } catch {
            throw NetworkError.decodingError
        }
    }

    /// Retrieves metadata and summary details for a single book ID.
    func getBookDetail(id: Int) async throws -> BookDetailsModel {
        let urlString = APIEndpoints.bookDetails(id: id)
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        // Ensure HTTP status code indicates success
        guard let response = response as? HTTPURLResponse,
              (200...299).contains(response.statusCode) else {
            throw NetworkError.invalidResponse
        }

        do {
            return try JSONDecoder().decode(BookDetailsModel.self, from: data)
        } catch {
            throw NetworkError.decodingError
        }
    }
}

/// Typed networking errors for URL validation, HTTP status failures, and JSON decoding.
enum NetworkError: Error, Equatable {
    case invalidURL
    case invalidResponse
    case decodingError
}
