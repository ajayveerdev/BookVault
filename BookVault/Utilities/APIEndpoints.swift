//
//  APIEndpoints.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation

enum APIEndpoints {

    private static let baseURL =
        "https://raw.githubusercontent.com/ajayveerdev/book-vault-data/main"

    // Book List API
    static let bookList = "\(baseURL)/books.json"

    // Book Details API
    static func bookDetails(id: Int) -> String {
        "\(baseURL)/details/\(id).json"
    }
}
