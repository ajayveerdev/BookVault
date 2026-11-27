//
//  BookPreviewSupport.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation
import SwiftData

/// Provides an isolated in-memory SwiftData container and services for Xcode Previews.
@MainActor
enum BookPreviewSupport {

    static let container: ModelContainer = {
        do {
            // Use in-memory storage so previews don't write to disk
            let configuration = ModelConfiguration(
                isStoredInMemoryOnly: true
            )

            return try ModelContainer(
                for: BookListEntity.self,
                BookDetailEntity.self,
                configurations: configuration
            )
        } catch {
            fatalError("Preview ModelContainer failed: \(error)")
        }
    }()

    static var offlineService: BookOfflineService {
        BookOfflineService(context: container.mainContext)
    }
}

/// Mock API service returning static sample data for SwiftUI previews.
struct PreviewBookService: BookServiceProtocol {

    func getBookList() async throws -> [BookListModel] {
        []
    }

    func getBookDetail(id: Int) async throws -> BookDetailsModel {
        BookDetailsModel(
            id: id,
            title: "The Swift Programming Language",
            author: "Apple",
            category: "Programming",
            publishedYear: 2024,
            pageCount: 500,
            summary: "A guide to the Swift programming language.",
            coverUrl: "https://example.com/cover.jpg",
            pdfUrl: "https://example.com/book.pdf"
        )
    }
}

/// Stub PDF download service for SwiftUI previews.
struct PreviewPDFDownloadService: PDFDownloadServiceProtocol {

    func getDownloadedPDF(bookID: Int) -> URL? {
        nil
    }

    func downloadPDF(from urlString: String, bookID: Int) async throws -> URL {
        throw NetworkError.invalidURL
    }
}

