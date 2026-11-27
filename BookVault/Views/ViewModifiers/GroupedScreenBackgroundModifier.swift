//
//  GroupedScreenBackgroundModifier.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import SwiftUI

/// Applies the standard system grouped background color to top-level screens.
struct GroupedScreenBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color(.systemGroupedBackground))
    }
}

extension View {
    /// Sets the view's background to `systemGroupedBackground`.
    func groupedScreenBackground() -> some View {
        modifier(GroupedScreenBackgroundModifier())
    }
}
