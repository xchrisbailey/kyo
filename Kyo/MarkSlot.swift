import SwiftUI

/// One fixed slot in a day cell. An empty slot still takes its place so the others stay put.
struct MarkSlot: View {
    @Environment(\.theme) private var theme
    let kind: MonthKind
    let mark: MonthMark

    var body: some View {
        ZStack {
            switch mark {
            case .empty: Color.clear
            case .filled: Circle().fill(kind.markColor(in: theme))
            case .hollow: Circle().strokeBorder(kind.markColor(in: theme), lineWidth: 1.5)
            case .mixed:
                Circle().strokeBorder(kind.markColor(in: theme), lineWidth: 1.5)
                Circle().fill(kind.markColor(in: theme))
                    .mask { Rectangle().frame(width: 3.5).offset(x: -1.75) }
            }
        }
        .frame(width: 7, height: 7)
    }
}
