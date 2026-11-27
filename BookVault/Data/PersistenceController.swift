//
//  PersistenceController.swift
//  BookVault
//
//  Created by Ajay Veer on 26/11/26.
//

import SwiftData

/// Singleton managing the shared SwiftData `ModelContainer` and main-thread `ModelContext`.
@MainActor
final class PersistenceController {

    static let shared = PersistenceController()

    let container: ModelContainer

    /// Main-actor model context used for local read/write persistence operations.
    var context: ModelContext {
        container.mainContext
    }

    private init() {
        do {
            // Register SwiftData schema entities for catalog list and book details
            container = try ModelContainer(
                for: BookListEntity.self,
                BookDetailEntity.self
            )
        } catch {
            fatalError("SwiftData initialization failed: \(error)")
        }
    }
}

