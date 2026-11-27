//
//  BookDetailViewModelTests.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import XCTest
@testable import BookVault

@MainActor
final class BookDetailViewModelTests: XCTestCase {

    private var mockBookService: MockBookService!
    private var mockOfflineService: MockBookOfflineService!
    private var mockPDFService: MockPDFDownloadService!
    private var viewModel: BookDetailViewModel!

    override func setUp() {
        super.setUp()
        mockBookService = MockBookService()
        mockOfflineService = MockBookOfflineService()
        mockPDFService = MockPDFDownloadService()
        viewModel = BookDetailViewModel(
            bookManager: mockBookService,
            offlineService: mockOfflineService,
            pdfDownloadService: mockPDFService
        )
    }

    override func tearDown() {
        viewModel = nil
        mockPDFService = nil
        mockOfflineService = nil
        mockBookService = nil
        super.tearDown()
    }

    // MARK: - Fetch Book Detail Tests

    /// Verifies API fetch populates book details, persists to offline cache, and detects existing PDFs.
    func testFetchBookDetail_Success_LoadsBookSavesOfflineAndChecksExistingPDF() async {
        let existingURL = URL(fileURLWithPath: "/tmp/Book_1.pdf")
        mockBookService.bookDetailToReturn = MockData.makeSampleBookDetail()
        mockPDFService.existingPDFURL = existingURL

        await viewModel.fetchBookDetail(id: 1)

        XCTAssertEqual(viewModel.book?.id, 1)
        XCTAssertEqual(viewModel.book?.title, "Pride and Prejudice")
        XCTAssertEqual(mockOfflineService.savedBookDetails[1]?.id, 1)
        XCTAssertEqual(viewModel.downloadedPDFURL, existingURL)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }

    /// Verifies fallback to locally cached book details when the network request fails.
    func testFetchBookDetail_APIFailsWithSavedCache_LoadsOfflineBookDetail() async {
        mockBookService.shouldThrowError = true
        mockOfflineService.savedBookDetails[1] = MockData.makeSampleBookDetail()

        await viewModel.fetchBookDetail(id: 1)

        XCTAssertEqual(viewModel.book?.title, "Pride and Prejudice")
        XCTAssertNil(viewModel.errorMessage)
    }

    /// Verifies unavailable error state when both network fetch and local cache lookup return nothing.
    func testFetchBookDetail_APIFailsWithEmptyCache_ShowsOfflineUnavailableError() async {
        mockBookService.shouldThrowError = true

        await viewModel.fetchBookDetail(id: 1)

        XCTAssertNil(viewModel.book)
        XCTAssertEqual(viewModel.errorMessage, AppStrings.Error.offlineBookDetailUnavailable)
    }

    /// Verifies error handling when network fails and SwiftData throws a read error.
    func testFetchBookDetail_APIFailsAndCacheReadFails_ShowsUnableToLoadError() async {
        mockBookService.shouldThrowError = true
        mockOfflineService.shouldThrowOnRead = true

        await viewModel.fetchBookDetail(id: 1)

        XCTAssertNil(viewModel.book)
        XCTAssertEqual(viewModel.errorMessage, AppStrings.Error.unableToLoadBookDetail)
    }

    // MARK: - PDF Download & Viewer Tests

    /// Verifies downloading is blocked with an error if book metadata has not been loaded yet.
    func testDownloadPDF_WithoutBookLoaded_ShowsDetailsUnavailableError() async {
        await viewModel.downloadPDF()

        XCTAssertNil(viewModel.downloadedPDFURL)
        XCTAssertEqual(viewModel.errorMessage, AppStrings.Error.bookDetailsUnavailable)
    }

    /// Verifies successful PDF download stores the local file URL and resets loading state.
    func testDownloadPDF_Success_SetsDownloadedPDFURL() async {
        mockBookService.bookDetailToReturn = MockData.makeSampleBookDetail()
        await viewModel.fetchBookDetail(id: 1)

        let expectedURL = URL(fileURLWithPath: "/tmp/Book_1.pdf")
        mockPDFService.downloadedURLToReturn = expectedURL

        await viewModel.downloadPDF()

        XCTAssertEqual(viewModel.downloadedPDFURL, expectedURL)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isDownloading)
    }

    /// Verifies download failure surfaces an error message without setting a file URL.
    func testDownloadPDF_Failure_SetsErrorMessage() async {
        mockBookService.bookDetailToReturn = MockData.makeSampleBookDetail()
        await viewModel.fetchBookDetail(id: 1)
        mockPDFService.shouldThrowError = true

        await viewModel.downloadPDF()

        XCTAssertNil(viewModel.downloadedPDFURL)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isDownloading)
    }

    /// Verifies `openPDF()` presents the PDF viewer sheet once a local file URL exists.
    func testOpenPDF_WithDownloadedURL_PresentsPDFViewer() async {
        mockBookService.bookDetailToReturn = MockData.makeSampleBookDetail()
        await viewModel.fetchBookDetail(id: 1)
        await viewModel.downloadPDF()

        viewModel.openPDF()

        XCTAssertTrue(viewModel.isPDFViewerPresented)
    }

    /// Verifies `openPDF()` does nothing when no PDF has been downloaded.
    func testOpenPDF_WithoutDownloadedURL_DoesNotPresentPDFViewer() {
        viewModel.openPDF()

        XCTAssertFalse(viewModel.isPDFViewerPresented)
    }
}
