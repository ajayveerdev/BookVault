//
//  PDFDownloadService.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation

/// Handles downloading book PDFs and persisting them in the app's Documents directory.
final class PDFDownloadService: PDFDownloadServiceProtocol {

    private let session: URLSession
    private let fileManager: FileManager

    init(
        session: URLSession = .shared,
        fileManager: FileManager = .default
    ) {
        self.session = session
        self.fileManager = fileManager
    }

    /// Resolves the app's local Documents directory for persistent file storage.
    private var documentsDirectory: URL {
        fileManager.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
    }

    /// Builds a deterministic local file URL for a given book ID.
    private func fileURL(for bookID: Int) -> URL {
        let fileName = String(format: AppStrings.Storage.pdfFileNameFormat, bookID)
        return documentsDirectory.appendingPathComponent(fileName)
    }

    // MARK: - Get Downloaded PDF

    /// Returns the local file URL if the PDF has already been downloaded, or `nil` otherwise.
    func getDownloadedPDF(bookID: Int) -> URL? {
        let destinationURL = fileURL(for: bookID)

        guard fileManager.fileExists(atPath: destinationURL.path) else {
            return nil
        }

        return destinationURL
    }

    // MARK: - Download PDF

    /// Downloads the PDF from a remote URL and moves it into persistent storage.
    func downloadPDF(
        from urlString: String,
        bookID: Int
    ) async throws -> URL {

        // Return existing PDF if already downloaded
        if let existingURL = getDownloadedPDF(bookID: bookID) {
            return existingURL
        }

        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }

        let (temporaryURL, response) = try await session.download(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.invalidResponse
        }

        let destinationURL = fileURL(for: bookID)

        // Overwrite any stale file at the destination path before moving
        if fileManager.fileExists(atPath: destinationURL.path) {
            try fileManager.removeItem(at: destinationURL)
        }

        try fileManager.moveItem(
            at: temporaryURL,
            to: destinationURL
        )

        return destinationURL
    }
}
