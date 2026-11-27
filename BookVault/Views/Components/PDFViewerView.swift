//
//  PDFViewerView.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import SwiftUI
import PDFKit

/// Modal sheet container displaying a locally downloaded PDF with an inline title bar.
struct PDFViewerView: View {

    let url: URL
    let title: String

    var body: some View {
        NavigationStack {
            PDFKitView(url: url)
                .inlineNavigationTitle(title)
        }
    }
}

/// SwiftUI bridge wrapping `PDFKit`'s `PDFView` for continuous vertical scrolling.
struct PDFKitView: UIViewRepresentable {

    let url: URL

    func makeUIView(context: Context) -> PDFView {

        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.document = PDFDocument(url: url)

        return pdfView
    }

    func updateUIView(_ pdfView: PDFView, context: Context) {
        // Reload document if the file URL changes
        pdfView.document = PDFDocument(url: url)
    }
}
