//
//  BookListViewModelTests.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import XCTest
@testable import BookVault

@MainActor
final class BookListViewModelTests: XCTestCase {

    private var mockBookService: MockBookService!
    private var mockOfflineService: MockBookOfflineService!
    private var viewModel: BookListViewModel!

    override func setUp() {
        super.setUp()
        mockBookService = MockBookService()
        mockOfflineService = MockBookOfflineService()
        viewModel = BookListViewModel(
            bookManager: mockBookService,
            offlineService: mockOfflineService
        )
    }

    override func tearDown() {
        viewModel = nil
        mockOfflineService = nil
        mockBookService = nil
        super.tearDown()
    }

    // MARK: - Test Cases

    /// Verifies successful API fetch populates the book list and caches items offline.
    func testFetchBooks_Success_LoadsBooksAndSavesOffline() async {
        mockBookService.booksToReturn = MockData.sampleBooks

        await viewModel.fetchBooks()

        XCTAssertEqual(viewModel.books.count, 2)
        XCTAssertEqual(viewModel.books.first?.title, "Pride and Prejudice")
        XCTAssertEqual(mockOfflineService.savedBooks.count, 2)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }

    /// Verifies fallback to locally cached books when the network request fails.
    func testFetchBooks_APIFailsWithSavedCache_LoadsOfflineBooks() async {
        mockBookService.shouldThrowError = true
        mockOfflineService.savedBooks = MockData.sampleBooks

        await viewModel.fetchBooks()

        XCTAssertEqual(viewModel.books.count, 2)
        XCTAssertEqual(viewModel.books.first?.title, "Pride and Prejudice")
        XCTAssertNil(viewModel.errorMessage)
    }

    /// Verifies empty-cache error state when both network fetch and local storage have no data.
    func testFetchBooks_APIFailsWithEmptyCache_ShowsNoOfflineBooksError() async {
        mockBookService.shouldThrowError = true
        mockOfflineService.savedBooks = []

        await viewModel.fetchBooks()

        XCTAssertTrue(viewModel.books.isEmpty)
        XCTAssertEqual(viewModel.errorMessage, AppStrings.Error.noOfflineBooks)
    }

    /// Verifies error handling when network fails and SwiftData throws a read error.
    func testFetchBooks_APIFailsAndCacheReadFails_ShowsUnableToLoadError() async {
        mockBookService.shouldThrowError = true
        mockOfflineService.shouldThrowOnRead = true

        await viewModel.fetchBooks()

        XCTAssertTrue(viewModel.books.isEmpty)
        XCTAssertEqual(viewModel.errorMessage, AppStrings.Error.unableToLoadBooks)
    }
}
