import SwiftUI

extension ScheduleColor {
    // design-lint: raw-color event colors come from the user's calendars, not the theme (themes spec)
    var swiftUIColor: Color { Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha) }
}
