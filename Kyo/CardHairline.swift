import SwiftUI

private struct CardHairline<Card: InsettableShape>: ViewModifier {
    @Environment(\.theme) private var theme
    let shape: Card

    func body(content: Content) -> some View {
        content.overlay {
            if let border = theme.cardBorder {
                shape
                    .strokeBorder(border, lineWidth: 1)
                    .allowsHitTesting(false)
            }
        }
    }
}

extension View {
    /// Draws the theme's hairline around a card of `shape`, for the themes whose cards have one.
    func cardHairline(_ shape: some InsettableShape) -> some View {
        modifier(CardHairline(shape: shape))
    }
}
