//
//  PDFDownloadServiceProtocol.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//


import Foundation

/// Defines operations for downloading and retrieving locally stored book PDFs.
protocol PDFDownloadServiceProtocol {
    func downloadPDF(from urlString: String, bookID: Int) async throws -> URL
    func getDownloadedPDF(bookID: Int) -> URL?
}

