//
//  BookListModel.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation

struct BookListModel: Codable, Identifiable {
    let id: Int
    let title: String
    let author: String
    let category: String
    let coverUrl: String
}
