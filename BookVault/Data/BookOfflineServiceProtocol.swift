//
//  BookOfflineServiceProtocol.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import Foundation

/// Defines main-actor local persistence operations for caching book lists and details.
@MainActor
protocol BookOfflineServiceProtocol {
    func saveBookList(_ books: [BookListModel]) throws
    func getBookList() throws -> [BookListModel]
    func saveBookDetail(_ book: BookDetailsModel) throws
    func getBookDetail(id: Int) throws -> BookDetailsModel?
}
