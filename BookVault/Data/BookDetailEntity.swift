//
//  BookDetailEntity.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//
import Foundation
import SwiftData

@Model
final class BookDetailEntity {

    @Attribute(.unique)
    var id: Int

    var title: String
    var author: String
    var category: String
    var publishedYear: Int
    var pageCount: Int
    var summary: String
    var coverURL: String
    var pdfURL: String

    init(
        id: Int,
        title: String,
        author: String,
        category: String,
        publishedYear: Int,
        pageCount: Int,
        summary: String,
        coverURL: String,
        pdfURL: String
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.category = category
        self.publishedYear = publishedYear
        self.pageCount = pageCount
        self.summary = summary
        self.coverURL = coverURL
        self.pdfURL = pdfURL
    }
}

