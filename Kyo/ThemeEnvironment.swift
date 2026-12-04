import SwiftUI

private struct ThemeKey: EnvironmentKey {
    static let defaultValue = Theme.bedrock
}

extension EnvironmentValues {
    /// The theme every view takes its colors and header font from.
    var theme: Theme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}
