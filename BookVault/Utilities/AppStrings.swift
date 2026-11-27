//
//  AppStrings.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation

enum AppStrings {

    // MARK: - App
    enum Common {
        static let appName = "BOOK VAULT"
        static let loading = "Loading books..."
        static let retry = "Try Again"
        static let ok = "OK"
    }

    // MARK: - Book List
    enum BookList {
        static let headerTitle = "Discover Your\nNext Favorite Book"
        static let booksAvailable = "%d books available in your library"
        static let emptyTitle = "No Books Found"
        static let emptyDescription = "Your library is currently empty."
        static let emptyImage = "books.vertical"
    }

    // MARK: - Book Detail
    enum BookDetail {
        static let navTitle = "Book Details"
        static let defaultTitle = "Book"
        static let loading = "Loading book details..."
        static let preparing = "Preparing book details..."
        static let aboutSectionTitle = "About This Book"
        static let unableToLoadTitle = "Unable to Load Book"

        // Statistics
        static let publishedTitle = "Published"
        static let pagesTitle = "Pages"
        static let formatTitle = "Format"
        static let pdfFormatValue = "PDF"

        // PDF Actions
        static let downloading = "Downloading..."
        static let downloadPDF = "Download PDF"
        static let viewPDF = "View PDF"
        static let downloadOfflinePrompt = "Download the PDF to read it offline."
        static let savedOfflineStatus = "PDF is saved locally and available offline."

        // System Images
        static let authorImage = "person"
        static let fallbackCoverImage = "book.closed"
        static let publishedImage = "calendar"
        static let pagesImage = "book.pages"
        static let formatImage = "doc.fill"
        static let downloadImage = "arrow.down.circle"
        static let viewPDFImage = "book.fill"
    }

    // MARK: - Error
        enum Error {
            static let title = "Error"
            static let warningImage = "exclamationmark.triangle"
            static let offlineImage = "wifi.slash"
            static let noOfflineBooks = "No saved books available offline."
            static let unableToLoadBooks = "Unable to load books."
            static let offlineBookDetailUnavailable = "Book details are not available offline."
            static let unableToLoadBookDetail = "Unable to load book details."
            static let bookDetailsUnavailable = "Book details are not available."
        }
    
    // MARK: - Storage
        enum Storage {
            static let pdfFileNameFormat = "Book_%d.pdf"
        }
}
