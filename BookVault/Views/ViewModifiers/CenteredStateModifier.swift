//
//  CenteredStateModifier.swift
//  BookVault
//
//  Created by Ajay Veer on 27/11/26.
//

import SwiftUI

/// Centers loading, empty, or error views horizontally—either full-screen or below a header.
struct CenteredStateModifier: ViewModifier {
    let topPadding: CGFloat?

    func body(content: Content) -> some View {
        if let topPadding {
            content
                .frame(maxWidth: .infinity)
                .padding(.top, topPadding)
        } else {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

extension View {
    /// Centers a state placeholder horizontally, optionally anchored with top padding
    func centeredState(topPadding: CGFloat? = nil) -> some View {
        modifier(CenteredStateModifier(topPadding: topPadding))
    }
}
