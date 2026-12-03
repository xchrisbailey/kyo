import XCTest

/// What a `scripts/screenshot` run asks for, read from the test runner's environment. The script
/// sets each variable with the `TEST_RUNNER_` prefix, which Xcode strips on the way to the runner.
/// Without `KYO_SCREENSHOT_SCREENS` there is no plan, so an ordinary suite run skips the
/// screenshot tests and launches nothing.
struct ScreenshotPlan {
    static let screensEnvironmentKey = "KYO_SCREENSHOT_SCREENS"
    static let themesEnvironmentKey = "KYO_SCREENSHOT_THEMES"
    static let palettesEnvironmentKey = "KYO_SCREENSHOT_PALETTES"
    static let textSizesEnvironmentKey = "KYO_SCREENSHOT_TEXT_SIZES"
    static let fixtureEnvironmentKey = "KYO_SCREENSHOT_FIXTURE"

    /// Text size names the script accepts, and the content size category each launches with.
    static let contentSizeCategories: [String: String] = [
        "xs": "UICTContentSizeCategoryXS",
        "s": "UICTContentSizeCategoryS",
        "m": "UICTContentSizeCategoryM",
        "l": "UICTContentSizeCategoryL",
        "xl": "UICTContentSizeCategoryXL",
        "xxl": "UICTContentSizeCategoryXXL",
        "xxxl": "UICTContentSizeCategoryXXXL",
        "accessibility-m": "UICTContentSizeCategoryAccessibilityM",
        "accessibility-l": "UICTContentSizeCategoryAccessibilityL",
        "accessibility-xl": "UICTContentSizeCategoryAccessibilityXL",
        "accessibility-xxl": "UICTContentSizeCategoryAccessibilityXXL",
        "accessibility-xxxl": "UICTContentSizeCategoryAccessibilityXXXL",
    ]

    let screens: [String]
    let themes: [String]
    let palettes: [String]
    let textSizes: [String]
    let fixture: String

    init?(environment: [String: String] = ProcessInfo.processInfo.environment) {
        func list(_ key: String, default fallback: String) -> [String] {
            (environment[key] ?? fallback).split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }
        let screens = list(Self.screensEnvironmentKey, default: "")
        guard !screens.isEmpty else { return nil }
        self.screens = screens
        themes = list(Self.themesEnvironmentKey, default: "bedrock")
        palettes = list(Self.palettesEnvironmentKey, default: "light")
        textSizes = list(Self.textSizesEnvironmentKey, default: "l")
        fixture = environment[Self.fixtureEnvironmentKey] ?? "today"
    }

    /// The run's plan, or a skip when `scripts/screenshot` didn't start this run.
    static func required() throws -> ScreenshotPlan {
        guard let plan = ScreenshotPlan() else {
            throw XCTSkip("Screenshots run only through scripts/screenshot")
        }
        return plan
    }

    /// The file name a shot is exported under: `<screen>-<theme>-<palette>-<textsize>`.
    static func name(screen: String, theme: String, palette: String, textSize: String) -> String {
        "\(screen)-\(theme)-\(palette)-\(textSize)"
    }

    /// Keeps the whole screen, status bar included, under `name`, so the script can find it in the
    /// result bundle.
    @MainActor
    static func attachScreen(named name: String, to testCase: XCTestCase) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        testCase.add(attachment)
    }
}