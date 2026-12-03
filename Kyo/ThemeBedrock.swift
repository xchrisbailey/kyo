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
            kindEvents: Bedrock.Palette.teal600, kindTasks: Bedrock.Palette.indigo600,
            kindHabits: Bedrock.Palette.clay600, kindMemos: Bedrock.Palette.plum600
        ),
        dark: .bedrock(
            kindEvents: Bedrock.Palette.teal400, kindTasks: Bedrock.Palette.indigo400,
            kindHabits: Bedrock.Palette.clay400, kindMemos: Bedrock.Palette.plum400
        )
    )
}

private extension Palette {
    /// Bedrock's semantic colors resolve to their own light or dark value, so both palettes name the
    /// same ones. The Month's kind colors are tags, taken from the ramps, and so differ by mode.
    static func bedrock(kindEvents: Color, kindTasks: Color, kindHabits: Color, kindMemos: Color) -> Palette {
        Palette(
            screenBackground: UIColor(bedrock: Colors.bg),
            sheetBackground: UIColor(bedrock: Colors.bgSurface),
            card: UIColor(bedrock: Colors.bgSurface),
            cardBorder: UIColor(bedrock: Colors.border),
            listRow: UIColor(bedrock: Colors.bgSurface),
            primaryText: UIColor(bedrock: Colors.text),
            secondaryText: UIColor(bedrock: Colors.textMuted),
            rowDetailText: UIColor(bedrock: Colors.textMuted),
            tertiaryText: UIColor(bedrock: Colors.textSubtle),
            separator: UIColor(bedrock: Colors.border),
            fill: UIColor(bedrock: Colors.bgSubtle),
            accent: UIColor(bedrock: Colors.primary),
            controlTint: UIColor(bedrock: Colors.primary),
            barBackground: nil,
            onAccent: UIColor(bedrock: Colors.onPrimary),
            onAccentText: UIColor(bedrock: Colors.onPrimary),
            onControlTint: UIColor(bedrock: Colors.onPrimary),
            todayNumeral: UIColor(bedrock: Colors.onPrimary),
            warning: UIColor(bedrock: Colors.warning),
            onWarning: UIColor(bedrock: Colors.onWarning),
            warningText: UIColor(bedrock: Colors.warningText),
            destructive: UIColor(bedrock: Colors.danger),
            onDestructive: UIColor(bedrock: Colors.onDanger),
            destructiveText: UIColor(bedrock: Colors.dangerText),
            // Bedrock has no scrim token.
            scrim: UIColor(bedrock: Bedrock.Palette.graphite900).withAlphaComponent(0.6),
            onScrim: UIColor(bedrock: Bedrock.Palette.graphite50),
            kindEvents: UIColor(bedrock: kindEvents),
            kindTasks: UIColor(bedrock: kindTasks),
            kindHabits: UIColor(bedrock: kindHabits),
            kindMemos: UIColor(bedrock: kindMemos)
        )
    }
}
