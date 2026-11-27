//
//  BookDetailViewModel.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation
import Combine

/// Manages book detail loading, offline cache fallback, and local PDF downloading/viewing state.
@MainActor
final class BookDetailViewModel: ObservableObject {

    @Published var book: BookDetailsModel?
    @Published var isLoading = false
    @Published var isDownloading = false
    @Published var downloadedPDFURL: URL?
    @Published var errorMessage: String?
    @Published var isPDFViewerPresented = false

    private let bookManager: BookServiceProtocol
    private let offlineService: BookOfflineServiceProtocol
    private let pdfDownloadService: PDFDownloadServiceProtocol

    init(
        bookManager: BookServiceProtocol,
        offlineService: BookOfflineServiceProtocol,
        pdfDownloadService: PDFDownloadServiceProtocol
    ) {
        self.bookManager = bookManager
        self.offlineService = offlineService
        self.pdfDownloadService = pdfDownloadService
    }

    // MARK: - Fetch Book Detail
    /// Loads details for a given book ID from the API with SwiftData fallback, then checks for a saved PDF.
    func fetchBookDetail(id: Int) async {

        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            // Fetch selected book detail from API
            let response = try await bookManager.getBookDetail(id: id)

            book = response

            // Save only this book's detail
            do {
                try offlineService.saveBookDetail(response)
            } catch {
                print("Book detail cache error: \(error)")
            }

        } catch {

            // API failed. Load selected book from SwiftData.
            do {
                if let savedBook = try offlineService.getBookDetail(id: id) {
                    book = savedBook
                } else {
                    errorMessage = AppStrings.Error.offlineBookDetailUnavailable
                }

            } catch {
                errorMessage = AppStrings.Error.unableToLoadBookDetail
            }
        }

        // Check whether PDF was previously downloaded
        downloadedPDFURL = pdfDownloadService.getDownloadedPDF(
            bookID: id
        )
    }

    // MARK: - Download PDF

    /// Downloads the book's PDF to local disk and stores its file URL.
    func downloadPDF() async {

        guard let book else {
            errorMessage = AppStrings.Error.bookDetailsUnavailable
            return
        }

        // Ignore taps while a download is already in progress
        guard !isDownloading else { return }

        isDownloading = true
        errorMessage = nil

        defer {
            isDownloading = false
        }

        do {
            downloadedPDFURL = try await pdfDownloadService.downloadPDF(
                from: book.pdfUrl,
                bookID: book.id
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - View PDF
    
    /// Triggers the PDF viewer sheet if a local PDF file is available.
    func openPDF() {
        guard downloadedPDFURL != nil else { return }
        isPDFViewerPresented = true
    }
}
