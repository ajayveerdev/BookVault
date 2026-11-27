//
//  BookListEntity.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//
import Foundation
import SwiftData

@Model
final class BookListEntity {

    @Attribute(.unique)
    var id: Int

    var title: String
    var author: String
    var category: String
    var coverUrl: String

    init(
        id: Int,
        title: String,
        author: String,
        category: String,
        coverUrl: String
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.category = category
        self.coverUrl = coverUrl
    }
}
