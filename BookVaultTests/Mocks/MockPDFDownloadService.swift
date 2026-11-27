//
//  MockPDFDownloadService.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import Foundation
@testable import BookVault

/// Configurable mock implementation of `PDFDownloadServiceProtocol` for testing PDF download and lookup states.
final class MockPDFDownloadService: PDFDownloadServiceProtocol {

    var existingPDFURL: URL?
    var downloadedURLToReturn = URL(fileURLWithPath: "/tmp/Book_1.pdf")
    var shouldThrowError = false

    /// Returns the stubbed local PDF URL, simulating whether a file already exists on disk.
    func getDownloadedPDF(bookID: Int) -> URL? {
        existingPDFURL
    }

    /// Simulates downloading a PDF by caching and returning `downloadedURLToReturn`, or throwing an error.
    func downloadPDF(from urlString: String, bookID: Int) async throws -> URL {
        if shouldThrowError {
            throw NetworkError.invalidResponse
        }
        existingPDFURL = downloadedURLToReturn
        return downloadedURLToReturn
    }
}
