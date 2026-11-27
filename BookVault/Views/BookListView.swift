//
//  BookListView.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import SwiftUI
import SwiftData

/// Main catalog screen displaying a responsive grid of available books.
struct BookListView: View {

    @StateObject private var viewModel: BookListViewModel

    // Injected services passed down to child detail views
    private let bookManager: BookServiceProtocol
    private let offlineService: BookOfflineService
    private let pdfDownloadService: PDFDownloadServiceProtocol

    // MARK: - Initializer

    init(
        bookManager: BookServiceProtocol,
        offlineService: BookOfflineService,
        pdfDownloadService: PDFDownloadServiceProtocol = PDFDownloadService()
    ) {
        self.bookManager = bookManager
        self.offlineService = offlineService
        self.pdfDownloadService = pdfDownloadService

        _viewModel = StateObject(
            wrappedValue: BookListViewModel(
                bookManager: bookManager,
                offlineService: offlineService
            )
        )
    }

    // MARK: - Body

    var body: some View {

        GeometryReader { geometry in

            // Switch to multi-column iPad layout on regular widths
            let isPad = geometry.size.width >= 600

            NavigationStack {

                ScrollView {

                    VStack(alignment: .leading, spacing: isPad ? 28 : 20) {

                        // MARK: - Header

                        headerView(isPad: isPad)

                        // MARK: - Content
                        // Render state-based content: loading, error, empty, or book grid
                        if viewModel.isLoading {

                            ProgressView(AppStrings.Common.loading)
                                .centeredState(topPadding: 50)

                        } else if let error = viewModel.errorMessage {

                            errorView(error)

                        } else if viewModel.books.isEmpty {

                            emptyView

                        } else {

                            bookGrid(isPad: isPad)
                        }
                    }
                    .pageContainer(maxWidth: 1100, isPad: isPad)
                }
                .groupedScreenBackground()
                .navigationBarHidden(true)
                .task {
                    // Load books on initial appearance (falls back to cache if offline)
                    await viewModel.fetchBooks()
                }
            }
        }
    }

    // MARK: - Header

    /// Displays app branding, screen title, and total available book count.
    private func headerView(isPad: Bool) -> some View {

        VStack(alignment: .leading, spacing: isPad ? 12 : 8) {

            Text(AppStrings.Common.appName)
                .font(isPad ? .subheadline : .caption)
                .fontWeight(.bold)
                .tracking(3)
                .foregroundColor(.secondary)

            Text(AppStrings.BookList.headerTitle)
                .font(
                    .system(
                        size: isPad ? 38 : 30,
                        weight: .bold
                    )
                )
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)

            Text(
                String(
                    format: AppStrings.BookList.booksAvailable,
                    viewModel.books.count
                )
            )
            .font(isPad ? .body : .subheadline)
            .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Book Grid

    /// Adaptive grid (4 columns on iPad, 2 on iPhone) navigating to book details.
    private func bookGrid(isPad: Bool) -> some View {

        let columnsCount = isPad ? 4 : 2

        let columns = Array(
            repeating: GridItem(.flexible(), spacing: isPad ? 24 : 16),
            count: columnsCount
        )

        return LazyVGrid(
            columns: columns,
            spacing: isPad ? 24 : 18
        ) {

            ForEach(viewModel.books) { book in

                NavigationLink {
                    BookDetailView(
                        bookID: book.id,
                        bookManager: bookManager,
                        offlineService: offlineService,
                        pdfDownloadService: pdfDownloadService
                    )
                } label: {
                    BookCardView(
                        book: book,
                        isPad: isPad
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Error View

    /// Displays failure message with a retry trigger when both API and cache fail.
    private func errorView(_ message: String) -> some View {

        VStack(spacing: 12) {

            Image(systemName: AppStrings.Error.warningImage)
                .font(.largeTitle)

            Text(message)
                .multilineTextAlignment(.center)

            Button(AppStrings.Common.retry) {

                Task {
                    await viewModel.fetchBooks()
                }
            }
        }
        .centeredState(topPadding: 50)
    }

    // MARK: - Empty View

    /// Fallback state when no books are returned.
    private var emptyView: some View {

        ContentUnavailableView(
            AppStrings.BookList.emptyTitle,
            systemImage: AppStrings.BookList.emptyImage,
            description: Text(
                AppStrings.BookList.emptyDescription
            )
        )
    }
}

// MARK: - Preview

#Preview {

    let container = BookPreviewSupport.container

    BookListView(
        bookManager: BookAPIService(),
        offlineService: BookOfflineService(
            context: container.mainContext
        ),
        pdfDownloadService: PDFDownloadService()
    )
    .modelContainer(container)
}
