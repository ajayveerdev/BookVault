//
//  BookCardView.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import SwiftUI

/// Fixed-height grid card displaying a book's cover, title, author, and category badge.
struct BookCardView: View {

    let book: BookListModel
    let isPad: Bool

    // Adaptive heights to keep grid rows uniform across iPhone and iPad
    private var cardHeight: CGFloat {
        isPad ? 340 : 320
    }

    private var coverHeight: CGFloat {
        isPad ? 210 : 190
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            // MARK: - Book Cover

            BookCoverImage(
                urlString: book.coverUrl,
                contentMode: .fill,
                placeholderIconSize: .largeTitle
            )
            .frame(maxWidth: .infinity)
            .frame(height: coverHeight)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // MARK: - Book Details

            VStack(alignment: .leading, spacing: 6) {

                Text(book.title)
                    .font(.headline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .frame(height: 48, alignment: .topLeading)
                    .clipped()

                Text(book.author)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .frame(height: 20, alignment: .center)

                Text(book.category)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.indigo)
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .frame(height: 24)
                    .background(Color.indigo.opacity(0.10))
                    .clipShape(Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight, alignment: .top)
        .vaultCard(cornerRadius: 18, shadowRadius: 8)
    }
}
