//
//  VaultCardModifier.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import SwiftUI

/// Applies a consistent rounded card surface with optional drop shadow.
struct VaultCardModifier: ViewModifier {
    let cornerRadius: CGFloat
    let shadowRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            // Apply subtle drop shadow only when a positive shadow radius is requested
            .shadow(
                color: .black.opacity(shadowRadius > 0 ? 0.06 : 0),
                radius: shadowRadius,
                x: 0,
                y: shadowRadius > 0 ? 4 : 0
            )
    }
}

extension View {
    /// Wraps the view in a styled BookVault card container.
    func vaultCard(
        cornerRadius: CGFloat = 16,
        shadowRadius: CGFloat = 0
    ) -> some View {
        modifier(
            VaultCardModifier(
                cornerRadius: cornerRadius,
                shadowRadius: shadowRadius
            )
        )
    }
}
