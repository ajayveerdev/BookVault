//
//  BookServiceProtocol.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation

/// Defines remote API operations for fetching the book catalog and individual book details.
protocol BookServiceProtocol {
    func getBookList() async throws -> [BookListModel]
    func getBookDetail(id: Int) async throws -> BookDetailsModel
}
