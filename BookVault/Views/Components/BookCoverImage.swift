//
//  BookCoverImage.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import SwiftUI

/// Asynchronously loads a remote book cover image with loading and fallback states.
struct BookCoverImage: View {
    let urlString: String
    let contentMode: ContentMode
    let placeholderIconSize: Font

    init(
        urlString: String,
        contentMode: ContentMode = .fill,
        placeholderIconSize: Font = .largeTitle
    ) {
        self.urlString = urlString
        self.contentMode = contentMode
        self.placeholderIconSize = placeholderIconSize
    }

    var body: some View {
        AsyncImage(url: URL(string: urlString)) { phase in
            switch phase {
            case .success(let image):
                // Display loaded cover image with the requested scaling mode
                image
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            case .empty:
                // Show subtle placeholder surface while fetching
                ZStack {
                    Color.gray.opacity(0.15)
                    ProgressView()
                }
            case .failure:
                // Render fallback book icon if the URL is invalid or offline
                ZStack {
                    Color.gray.opacity(0.15)
                    Image(systemName: AppStrings.BookDetail.fallbackCoverImage)
                        .font(placeholderIconSize)
                        .foregroundStyle(.secondary)
                }
            @unknown default:
                Color.gray.opacity(0.15)
            }
        }
    }
}
