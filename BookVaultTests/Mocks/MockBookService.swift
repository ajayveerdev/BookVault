//
//  MockBookService.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import Foundation
@testable import BookVault

/// Configurable mock implementation of `BookServiceProtocol` for testing API success and failure paths.
final class MockBookService: BookServiceProtocol {

    var booksToReturn: [BookListModel] = []
    var bookDetailToReturn: BookDetailsModel?
    var shouldThrowError = false

    /// Returns stubbed book list items or throws `NetworkError.invalidResponse` when configured to fail.
    func getBookList() async throws -> [BookListModel] {
        if shouldThrowError {
            throw NetworkError.invalidResponse
        }
        return booksToReturn
    }

    /// Returns stubbed book details or throws `NetworkError.invalidResponse` if missing or configured to fail.
    func getBookDetail(id: Int) async throws -> BookDetailsModel {
        if shouldThrowError {
            throw NetworkError.invalidResponse
        }
        guard let bookDetail = bookDetailToReturn else {
            throw NetworkError.invalidResponse
        }
        return bookDetail
    }
}
