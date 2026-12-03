import UIKit
import XCTest

/// Bedrock's roles for warning and destructive text, and its card hairline, which the other themes
/// leave as they were.
final class ThemeBedrockTests: XCTestCase {
    private let styles: [UIUserInterfaceStyle] = [.light, .dark]

    private func resolved(_ color: UIColor, _ style: UIUserInterfaceStyle) -> UIColor {
        color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
    }

    /// Amber is a fill and not a text color, so Bedrock's text roles differ from its fills.
    func testBedrockDrawsWarningAndDestructiveTextInColorsOfTheirOwn() {
        for style in styles {
            let palette = Theme.bedrock.palette(for: style)
            XCTAssertNotEqual(resolved(palette.warningText, style), resolved(palette.warning, style))
            XCTAssertNotEqual(resolved(palette.destructiveText, style), resolved(palette.destructive, style))
        }
    }

    func testTheOtherThemesDrawThatTextInTheirFillColorsWithNoCardHairline() {
        for theme in Theme.all where theme.id != Theme.bedrock.id {
            for style in styles {
                let palette = theme.palette(for: style)
                XCTAssertEqual(palette.warningText, palette.warning, theme.name)
                XCTAssertEqual(palette.destructiveText, palette.destructive, theme.name)
                XCTAssertNil(palette.cardBorder, theme.name)
            }
            XCTAssertNil(theme.cardBorder, theme.name)
        }
        XCTAssertNotNil(Theme.bedrock.cardBorder)
    }

    /// Bedrock's semantic colors follow the mode they're resolved in, so each palette reads its own.
    func testBedrocksPalettesResolveToDifferentValuesInLightAndDark() {
        let light = resolved(Theme.bedrock.light.screenBackground, .light)
        let dark = resolved(Theme.bedrock.dark.screenBackground, .dark)

        XCTAssertNotEqual(light, dark)
    }
}
