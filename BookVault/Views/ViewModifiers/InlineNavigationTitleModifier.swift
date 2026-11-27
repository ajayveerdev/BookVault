//
//  InlineNavigationTitleModifier.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import SwiftUI

/// Configures a compact inline navigation bar title across detail screens.
struct InlineNavigationTitleModifier: ViewModifier {
    let title: String

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}

extension View {
    /// Sets the navigation title and forces inline display mode.
    func inlineNavigationTitle(_ title: String) -> some View {
        modifier(InlineNavigationTitleModifier(title: title))
    }
}
