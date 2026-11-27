//
//  BookDetailView.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import SwiftUI
import SwiftData

/// Detail screen showing book metadata, summary, and offline PDF download/viewer actions.
struct BookDetailView: View {

    let bookID: Int

    @StateObject private var viewModel: BookDetailViewModel

    init(
        bookID: Int,
        bookManager: BookServiceProtocol,
        offlineService: BookOfflineService,
        pdfDownloadService: PDFDownloadServiceProtocol
    ) {
        self.bookID = bookID

        _viewModel = StateObject(
            wrappedValue: BookDetailViewModel(
                bookManager: bookManager,
                offlineService: offlineService,
                pdfDownloadService: pdfDownloadService
            )
        )
    }

    var body: some View {

        GeometryReader { geometry in

            // Adapt layout spacing and sizing for iPad screens
            let isPad = geometry.size.width >= 600

            Group {

                if viewModel.isLoading {

                    ProgressView(AppStrings.BookDetail.loading)
                        .centeredState()

                } else if let book = viewModel.book {

                    ScrollView {

                        VStack(alignment: .leading, spacing: isPad ? 30 : 24) {

                            // MARK: - Book Cover

                            coverView(book, isPad: isPad)

                            // MARK: - Book Information

                            VStack(alignment: .leading, spacing: 10) {

                                Text(book.category.uppercased())
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .tracking(2)
                                    .foregroundStyle(.indigo)

                                Text(book.title)
                                    .font(
                                        .system(
                                            size: isPad ? 36 : 28,
                                            weight: .bold
                                        )
                                    )
                                    .foregroundStyle(.primary)
                                    .fixedSize(horizontal: false, vertical: true)

                                Label(book.author, systemImage: AppStrings.BookDetail.authorImage)
                                    .font(isPad ? .body : .subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            // MARK: - Book Statistics

                            statisticsView(book)

                            // MARK: - Summary

                            VStack(alignment: .leading, spacing: 10) {

                                Text(AppStrings.BookDetail.aboutSectionTitle)
                                    .font(isPad ? .title2 : .title3)
                                    .fontWeight(.bold)

                                Text(book.summary)
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                                    .lineSpacing(5)
                            }

                            // MARK: - PDF Actions

                            downloadSection
                        }
                        .pageContainer(
                            maxWidth: 850,
                            isPad: isPad,
                            compactHorizontalPadding: 20
                        )
                    }
                    .groupedScreenBackground()

                } else if let error = viewModel.errorMessage {

                    // Shown only when initial load fails and no offline cache exists
                    ContentUnavailableView(
                        AppStrings.BookDetail.unableToLoadTitle,
                        systemImage: AppStrings.Error.offlineImage,
                        description: Text(error)
                    )
                    .centeredState()

                } else {

                    ProgressView(AppStrings.BookDetail.preparing)
                        .centeredState()
                }
            }
        }
        .inlineNavigationTitle(AppStrings.BookDetail.navTitle)

        // MARK: - Fetch Book Details

        .task {
            await viewModel.fetchBookDetail(id: bookID)
        }

        // MARK: - Error Alert

        .alert(
            AppStrings.Error.title,
            isPresented: Binding(
                // Display alert for action errors (e.g. PDF download failure) when book is already loaded
                get: {
                    viewModel.errorMessage != nil &&
                    viewModel.book != nil
                },
                set: {
                    if !$0 {
                        viewModel.errorMessage = nil
                    }
                }
            )
        ) {
            Button(AppStrings.Common.ok, role: .cancel) {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }

        // MARK: - PDF Viewer Sheet

        .sheet(isPresented: $viewModel.isPDFViewerPresented) {
            if let pdfURL = viewModel.downloadedPDFURL {
                PDFViewerView(
                    url: pdfURL,
                    title: viewModel.book?.title ?? AppStrings.BookDetail.defaultTitle
                )
            }
        }
    }

    // MARK: - Cover View
    
    /// Centered book cover artwork with rounded corners and subtle elevation.
    private func coverView(
        _ book: BookDetailsModel,
        isPad: Bool
    ) -> some View {

        HStack {

            Spacer()

            BookCoverImage(
                urlString: book.coverUrl,
                contentMode: .fit,
                placeholderIconSize: .system(size: isPad ? 65 : 50)
            )
            .frame(
                width: isPad ? 260 : 190,
                height: isPad ? 350 : 260
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.2), radius: 8, y: 4)

            Spacer()
        }
    }

    // MARK: - Statistics View

    /// Horizontal card displaying publication year, page count, and file format.
    private func statisticsView(
        _ book: BookDetailsModel
    ) -> some View {

        HStack(spacing: 0) {

            statisticItem(
                title: AppStrings.BookDetail.publishedTitle,
                value: "\(book.publishedYear)",
                icon: AppStrings.BookDetail.publishedImage
            )

            Divider()
                .frame(height: 50)

            statisticItem(
                title: AppStrings.BookDetail.pagesTitle,
                value: "\(book.pageCount)",
                icon: AppStrings.BookDetail.pagesImage
            )

            Divider()
                .frame(height: 50)

            statisticItem(
                title: AppStrings.BookDetail.formatTitle,
                value: AppStrings.BookDetail.pdfFormatValue,
                icon: AppStrings.BookDetail.formatImage
            )
        }
        .padding(.vertical, 18)
        .vaultCard(cornerRadius: 16)
    }

    private func statisticItem(
        title: String,
        value: String,
        icon: String
    ) -> some View {

        VStack(spacing: 8) {

            Image(systemName: icon)
                .foregroundStyle(.indigo)

            Text(value)
                .font(.headline)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - PDF Download / View Section

    /// Primary CTA button that downloads the PDF or opens it locally once saved.
    private var downloadSection: some View {

        VStack(spacing: 12) {

            Button {

                if viewModel.downloadedPDFURL != nil {

                    viewModel.openPDF()

                } else {

                    Task {
                        await viewModel.downloadPDF()
                    }
                }

            } label: {

                HStack {

                    if viewModel.isDownloading {

                        ProgressView()
                            .tint(.white)

                    } else {

                        Image(
                            systemName: viewModel.downloadedPDFURL == nil
                                ? AppStrings.BookDetail.downloadImage
                                : AppStrings.BookDetail.viewPDFImage
                        )
                    }

                    Text(
                        viewModel.isDownloading
                            ? AppStrings.BookDetail.downloading
                            : viewModel.downloadedPDFURL == nil
                                ? AppStrings.BookDetail.downloadPDF
                                : AppStrings.BookDetail.viewPDF
                    )
                    .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .foregroundStyle(.white)
                .background(Color.indigo)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(viewModel.isDownloading)

            Text(
                viewModel.downloadedPDFURL == nil
                    ? AppStrings.BookDetail.downloadOfflinePrompt
                    : AppStrings.BookDetail.savedOfflineStatus
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Preview

#Preview {

    BookDetailView(
        bookID: 1,
        bookManager: BookAPIService(),
        offlineService: BookPreviewSupport.offlineService,
        pdfDownloadService: PDFDownloadService()
    )
    .modelContainer(BookPreviewSupport.container)
}
