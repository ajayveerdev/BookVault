//
//  BookListViewModel.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation
import Combine

/// Manages book catalog state, fetching from the network with automatic offline cache fallback.
@MainActor
final class BookListViewModel: ObservableObject {

    @Published var books: [BookListModel] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let bookManager: BookServiceProtocol
    private let offlineService: BookOfflineServiceProtocol

    init(
        bookManager: BookServiceProtocol,
        offlineService: BookOfflineServiceProtocol
    ) {
        self.bookManager = bookManager
        self.offlineService = offlineService
    }

    // MARK: - Fetch Books

    /// Loads books from the API and caches them locally, falling back to SwiftData if offline.
    func fetchBooks() async {
        // Prevent duplicate concurrent requests
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            // Fetch latest catalog from remote API
            let response = try await bookManager.getBookList()

            books = response

            // Persist response locally without blocking UI if caching fails
            do {
                try offlineService.saveBookList(response)
            } catch {
                print("Book list cache error: \(error)")
            }

        } catch {

            // Fall back to locally cached books when network request fails
            do {
                let savedBooks = try offlineService.getBookList()

                if savedBooks.isEmpty {
                    errorMessage = AppStrings.Error.noOfflineBooks
                } else {
                    books = savedBooks
                }

            } catch {
                errorMessage = AppStrings.Error.unableToLoadBooks
            }
        }
    }
}
