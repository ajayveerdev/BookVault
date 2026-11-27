//
//  BookOfflineService.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//
import Foundation
import SwiftData

/// Handles SwiftData persistence (upsert and query) for offline book lists and details.
@MainActor
final class BookOfflineService:BookOfflineServiceProtocol {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Save Book List

    /// Upserts catalog items into SwiftData to keep the local cache synchronized.
    func saveBookList(_ books: [BookListModel]) throws {

        for book in books {
            let bookID = book.id

            let descriptor = FetchDescriptor<BookListEntity>(
                predicate: #Predicate { $0.id == bookID }
            )

            // Update existing record if found; otherwise insert a new entity
            if let existingBook = try context.fetch(descriptor).first {

                existingBook.title = book.title
                existingBook.author = book.author
                existingBook.category = book.category
                existingBook.coverUrl = book.coverUrl

            } else {

                let entity = BookListEntity(
                    id: book.id,
                    title: book.title,
                    author: book.author,
                    category: book.category,
                    coverUrl: book.coverUrl
                )

                context.insert(entity)
            }
        }

        try context.save()
    }

    // MARK: - Get Book List

    /// Fetches all cached books sorted by ID and maps them to domain models.
    func getBookList() throws -> [BookListModel] {

        let descriptor = FetchDescriptor<BookListEntity>(
            sortBy: [SortDescriptor(\.id)]
        )

        let entities = try context.fetch(descriptor)

        return entities.map { entity in
            BookListModel(
                id: entity.id,
                title: entity.title,
                author: entity.author,
                category: entity.category,
                coverUrl: entity.coverUrl
            )
        }
    }

    // MARK: - Save Book Detail

    /// Upserts full book metadata into SwiftData for offline detail access.
    func saveBookDetail(_ book: BookDetailsModel) throws {

        let bookID = book.id

        let descriptor = FetchDescriptor<BookDetailEntity>(
            predicate: #Predicate { $0.id == bookID }
        )

        if let existingBook = try context.fetch(descriptor).first {

            existingBook.title = book.title
            existingBook.author = book.author
            existingBook.category = book.category
            existingBook.publishedYear = book.publishedYear
            existingBook.pageCount = book.pageCount
            existingBook.summary = book.summary
            existingBook.coverURL = book.coverUrl
            existingBook.pdfURL = book.pdfUrl

        } else {

            let entity = BookDetailEntity(
                id: book.id,
                title: book.title,
                author: book.author,
                category: book.category,
                publishedYear: book.publishedYear,
                pageCount: book.pageCount,
                summary: book.summary,
                coverURL: book.coverUrl,
                pdfURL: book.pdfUrl
            )

            context.insert(entity)
        }

        try context.save()
    }

    // MARK: - Get Book Detail

    /// Retrieves a cached book detail by ID, or returns `nil` if not stored locally.
    func getBookDetail(id: Int) throws -> BookDetailsModel? {

        let descriptor = FetchDescriptor<BookDetailEntity>(
            predicate: #Predicate { $0.id == id }
        )

        guard let entity = try context.fetch(descriptor).first else {
            return nil
        }

        return BookDetailsModel(
            id: entity.id,
            title: entity.title,
            author: entity.author,
            category: entity.category,
            publishedYear: entity.publishedYear,
            pageCount: entity.pageCount,
            summary: entity.summary,
            coverUrl: entity.coverURL,
            pdfUrl: entity.pdfURL
        )
    }
}

