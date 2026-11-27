//
//  PageContainerModifier.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import SwiftUI

/// Centers page content within a readable maximum width and applies device-appropriate padding.
struct PageContainerModifier: ViewModifier {
    let maxWidth: CGFloat
    let isPad: Bool
    let compactHorizontalPadding: CGFloat

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, isPad ? 32 : compactHorizontalPadding)
            .padding(.vertical, isPad ? 32 : 20)
    }
}

extension View {
    /// Applies responsive max-width constraints and horizontal/vertical margins for iPhone and iPad.
    func pageContainer(
        maxWidth: CGFloat = 1100,
        isPad: Bool,
        compactHorizontalPadding: CGFloat = 16
    ) -> some View {
        modifier(
            PageContainerModifier(
                maxWidth: maxWidth,
                isPad: isPad,
                compactHorizontalPadding: compactHorizontalPadding
            )
        )
    }
}
