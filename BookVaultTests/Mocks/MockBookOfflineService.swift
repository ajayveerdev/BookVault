//
//  MockBookOfflineService.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import Foundation
@testable import BookVault

/// In-memory mock implementation of `BookOfflineServiceProtocol` for unit testing cache reads and writes.
@MainActor
final class MockBookOfflineService: BookOfflineServiceProtocol {

    var savedBooks: [BookListModel] = []
    var savedBookDetails: [Int: BookDetailsModel] = [:]
    var shouldThrowOnRead = false

    /// Stores the provided book catalog in memory.
    func saveBookList(_ books: [BookListModel]) throws {
        savedBooks = books
    }

    /// Returns cached books or throws a simulated persistence error when `shouldThrowOnRead` is enabled.
    func getBookList() throws -> [BookListModel] {
        if shouldThrowOnRead {
            throw NSError(domain: "OfflineError", code: 1)
        }
        return savedBooks
    }

    /// Stores a single book's detail record in memory keyed by its ID.
    func saveBookDetail(_ book: BookDetailsModel) throws {
        savedBookDetails[book.id] = book
    }

    /// Returns cached details for the given book ID or throws a simulated read error.
    func getBookDetail(id: Int) throws -> BookDetailsModel? {
        if shouldThrowOnRead {
            throw NSError(domain: "OfflineError", code: 2)
        }
        return savedBookDetails[id]
    }
}
