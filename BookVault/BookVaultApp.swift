//
//  BookVaultApp.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//


import SwiftUI
import SwiftData

@main
struct BookVaultApp: App {

    private let persistence = PersistenceController.shared

    var body: some Scene {

        WindowGroup {

            BookListView(
                bookManager: BookAPIService(),
                offlineService: BookOfflineService(
                    context: persistence.context
                ),
                pdfDownloadService: PDFDownloadService()
            )
        }
        .modelContainer(persistence.container)
    }
}

