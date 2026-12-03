import Bedrock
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

    /// Bedrock's semantic colors follow the mode they're resolved in, but a palette's colors are its
    /// own mode's, so one read in the other mode, as a preview card does, still gives that value.
    func testEachBedrockPaletteHoldsItsOwnModesValues() {
        assertSameColor(
            resolved(Theme.bedrock.light.screenBackground, .dark), UIColor(bedrock: Bedrock.Palette.paper50),
            "light screenBackground read in dark"
        )
        assertSameColor(
            resolved(Theme.bedrock.dark.screenBackground, .light), UIColor(bedrock: Bedrock.Palette.graphite900),
            "dark screenBackground read in light"
        )
        for (mode, palette) in [("light", Theme.bedrock.light), ("dark", Theme.bedrock.dark)] {
            // Every color role, so one added later is covered too.
            for role in Mirror(reflecting: palette).children {
                guard let color = role.value as? UIColor else { continue }
                assertSameColor(resolved(color, .light), resolved(color, .dark), "\(mode) \(role.label ?? "?")")
            }
        }
    }

    private func assertSameColor(
        _ first: UIColor, _ second: UIColor, _ message: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        let (a, b) = (RGBA(first), RGBA(second))
        XCTAssertEqual(
            [a.red, a.green, a.blue, a.alpha], [b.red, b.green, b.blue, b.alpha], message, file: file, line: line
        )
    }
}
