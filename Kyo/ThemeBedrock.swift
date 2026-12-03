import Bedrock
import SwiftUI
import UIKit

extension HeaderFont.Face {
    /// Katagami Sans, a variable font bundled in `Kyo/Fonts` and registered in
    /// `Config/Kyo-Info.plist`. Its named instances resolve by PostScript name.
    static let katagamiSans = HeaderFont.Face.bundled(semibold: "KatagamiSans-SemiBold", bold: "KatagamiSans-Bold")
}

extension Theme {
    /// The look of Bedrock, the design system Chris's apps share, and the default. Every color is a
    /// Bedrock token (`docs/specs/bedrock-theme.md`), with Katagami Sans for headers. It reads about
    /// the size of the system font at the same point size, so its headers aren't scaled.
    static let bedrock = Theme(
        id: "bedrock",
        name: "Bedrock",
        headerFont: HeaderFont(face: .katagamiSans, sectionTracking: 0, largeTitleTracking: 0),
        light: .bedrock(
            .light,
            kindEvents: Bedrock.Palette.teal600, kindTasks: Bedrock.Palette.indigo600,
            kindHabits: Bedrock.Palette.clay600, kindMemos: Bedrock.Palette.plum600
        ),
        dark: .bedrock(
            .dark,
            kindEvents: Bedrock.Palette.teal400, kindTasks: Bedrock.Palette.indigo400,
            kindHabits: Bedrock.Palette.clay400, kindMemos: Bedrock.Palette.plum400
        )
    )
}

private extension Palette {
    /// One of Bedrock's palettes. Its semantic colors follow whatever mode they're resolved in, so
    /// each is resolved in `style` here: a palette holds its own mode's values. The Month's kind colors
    /// are tags, taken from the ramps, so the caller picks them per mode.
    static func bedrock(
        _ style: UIUserInterfaceStyle,
        kindEvents: Color, kindTasks: Color, kindHabits: Color, kindMemos: Color
    ) -> Palette {
        let traits = UITraitCollection(userInterfaceStyle: style)
        func token(_ color: Color) -> UIColor {
            UIColor(bedrock: color).resolvedColor(with: traits)
        }
        return Palette(
            screenBackground: token(Colors.bg),
            sheetBackground: token(Colors.bgSurface),
            card: token(Colors.bgSurface),
            cardBorder: token(Colors.border),
            listRow: token(Colors.bgSurface),
            primaryText: token(Colors.text),
            secondaryText: token(Colors.textMuted),
            rowDetailText: token(Colors.textMuted),
            tertiaryText: token(Colors.textSubtle),
            separator: token(Colors.border),
            fill: token(Colors.bgSubtle),
            accent: token(Colors.primary),
            controlTint: token(Colors.primary),
            barBackground: nil,
            onAccent: token(Colors.onPrimary),
            onAccentText: token(Colors.onPrimary),
            onControlTint: token(Colors.onPrimary),
            todayNumeral: token(Colors.onPrimary),
            warning: token(Colors.warning),
            onWarning: token(Colors.onWarning),
            warningText: token(Colors.warningText),
            destructive: token(Colors.danger),
            onDestructive: token(Colors.onDanger),
            destructiveText: token(Colors.dangerText),
            // Bedrock has no scrim token.
            scrim: token(Bedrock.Palette.graphite900).withAlphaComponent(0.6),
            onScrim: token(Bedrock.Palette.graphite50),
            kindEvents: token(kindEvents),
            kindTasks: token(kindTasks),
            kindHabits: token(kindHabits),
            kindMemos: token(kindMemos)
        )
    }
}
