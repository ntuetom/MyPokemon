//
//  View+Shadow.swift
//  MyPokemon
//
//  Created by Hungyi Wu on 2025/11/28.
//

import SwiftUI

extension View {
    func scrollShadow(
        offset: CGFloat,
        threshold: CGFloat = -40,
        color: Color = Color.black.opacity(0.9),
        radius: CGFloat = 50,
        x: CGFloat = 0,
        y: CGFloat = 20
    ) -> some View {
        self.modifier(ConditionalScrollShadow(
            scrollOffset: offset,
            threshold: threshold,
            shadowColor: color,
            shadowRadius: radius,
            shadowX: x,
            shadowY: y
        ))
    }
}

// MARK: - Conditional Scroll Shadow Modifier

struct ConditionalScrollShadow: ViewModifier {
    let scrollOffset: CGFloat
    let threshold: CGFloat
    let shadowColor: Color
    let shadowRadius: CGFloat
    let shadowX: CGFloat
    let shadowY: CGFloat

    init(
        scrollOffset: CGFloat,
        threshold: CGFloat = -40,
        shadowColor: Color = Color.black,
        shadowRadius: CGFloat = 50,
        shadowX: CGFloat = 0,
        shadowY: CGFloat = 10
    ) {
        self.scrollOffset = scrollOffset
        self.threshold = threshold
        self.shadowColor = shadowColor
        self.shadowRadius = shadowRadius
        self.shadowX = shadowX
        self.shadowY = shadowY
    }

    func body(content: Content) -> some View {
        content
            .shadow(
                color: scrollOffset < threshold ? shadowColor : Color.clear,
                radius: scrollOffset < threshold ? shadowRadius : 0,
                x: scrollOffset < threshold ? shadowX : 0,
                y: scrollOffset < threshold ? shadowY : 0
            )
    }
}
