import XCTest

/// Whether a theme draws a pinned bar, such as the audio player's, on a color of its own.
final class ThemeBarBackgroundTests: XCTestCase {
    /// Neither the Kyo theme nor Bedrock names a bar color: both keep the system's Liquid Glass.
    private let systemBarThemes = [Theme.kyo, Theme.bedrock]

    func testTheKyoAndBedrockThemesKeepTheSystemBar() {
        for theme in systemBarThemes {
            XCTAssertNil(theme.barBackground, theme.name)
            XCTAssertNil(theme.light.barBackground, "\(theme.name) light")
            XCTAssertNil(theme.dark.barBackground, "\(theme.name) dark")
        }
    }

    func testEveryOtherThemeSetsABarBackgroundInBothModes() {
        let systemBarIDs = systemBarThemes.map(\.id)
        for theme in Theme.all where !systemBarIDs.contains(theme.id) {
            XCTAssertNotNil(theme.light.barBackground, "\(theme.name) light")
            XCTAssertNotNil(theme.dark.barBackground, "\(theme.name) dark")
            XCTAssertNotNil(theme.barBackground, theme.name)
        }
    }
}
