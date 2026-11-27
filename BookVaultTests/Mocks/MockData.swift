//
//  MockData.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import Foundation
@testable import BookVault

enum MockData {

    static let sampleBooks: [BookListModel] = [
        BookListModel(
            id: 1,
            title: "Pride and Prejudice",
            author: "Jane Austen",
            category: "Classic Romance",
            coverUrl: "https://raw.githubusercontent.com/ajayveerdev/book-vault-data/main/Covers/pride_and_prejudice.jpg"
        ),
        BookListModel(
            id: 2,
            title: "Alice's Adventures in Wonderland",
            author: "Lewis Carroll",
            category: "Fantasy",
            coverUrl: "https://raw.githubusercontent.com/ajayveerdev/book-vault-data/main/Covers/alice_in_wonderland.jpg"
        )
    ]
    
    static func makeSampleBookDetail() -> BookDetailsModel {
            BookDetailsModel(
                id: 1,
                title: "Pride and Prejudice",
                author: "Jane Austen",
                category: "Classic Romance",
                publishedYear: 1813,
                pageCount: 10,
                summary: "A lively tale of first impressions, family expectations, and love in Regency England.",
                coverUrl: "https://raw.githubusercontent.com/ajayveerdev/book-vault-data/main/Covers/pride_and_prejudice.jpg",
                pdfUrl: "https://raw.githubusercontent.com/ajayveerdev/book-vault-data/main/PDFs/pride_and_prejudice.pdf"
            )
        }
}
