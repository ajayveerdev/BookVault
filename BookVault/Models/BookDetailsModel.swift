//
//  BookDetailsModel.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import Foundation

struct BookDetailsModel: Codable {
    let id: Int
    let title: String
    let author: String
    let category: String
    let publishedYear: Int
    let pageCount: Int
    let summary: String
    let coverUrl: String
    let pdfUrl: String

}
