import SwiftUI

/// Month in the main scroll view. On a partly folded iPhone Duo it splits at the fold instead: the
/// calendar on one side and the selected day on the other, each scrolling on its own, so the grid
/// never straddles the fold.
struct MonthTab: View {
    @Environment(\.theme) private var theme
    let month: MonthModel
    @ObservedObject var schedule: ScheduleStore
    let selection: MainView
    let addItemButton: AddItemButton
    let openSettings: () -> Void
    let openMemo: (UUID) -> Void

    var body: some View {
        GeometryReader { geometry in
            if let fold = activeFold(in: geometry) {
                foldedMonth(around: fold)
            } else {
                MainScroll(tab: .month, selection: selection, addItemButton: addItemButton) { _, _ in
                    monthContent(.all)
                }
            }
        }
        // The Schedule section, which shows these on Today, isn't on screen under Month.
        .sheet(item: Binding(
            get: { schedule.presentedDetail },
            set: { if $0 == nil { schedule.dismissDetail() } }
        )) { detail in
            EventDetailSheet(detail: detail)
        }
    }

    @ViewBuilder
    private func monthContent(_ part: MonthView.Part) -> some View {
        if part != .day {
            TopBar(openSettings: openSettings)
                .padding(.bottom, 17)
        }
        MonthView(model: month, part: part, onOpen: { target in
            switch target {
            case .memo(let id): openMemo(id)
            case .event(let id): schedule.open(id)
            }
        })
    }

    /// The fold's frame in `geometry` while iPhone Duo is partly folded. A fully open or closed Duo, and
    /// every other device, has no active fold.
    private func activeFold(in geometry: GeometryProxy) -> CGRect? {
        guard #available(iOS 27.1, *) else { return nil }
        return geometry.reservedRegions(kind: .division).first(where: \.isActive)?.frame
    }

    /// Month split at `fold`. Folded like a book, the fold runs down the middle and the calendar sits
    /// beside the day; folded like a laptop, it runs across and the calendar sits above the day.
    @ViewBuilder
    private func foldedMonth(around fold: CGRect) -> some View {
        Group {
            if fold.height > fold.width {
                HStack(spacing: 0) {
                    monthPane { monthContent(.calendar) }
                        .frame(width: max(fold.minX, 0))
                    Color.clear
                        .frame(width: fold.width)
                    monthPane(withAddButton: true) { monthContent(.day) }
                }
            } else {
                VStack(spacing: 0) {
                    monthPane { monthContent(.calendar) }
                        .frame(height: max(fold.minY, 0))
                    Color.clear
                        .frame(height: fold.height)
                    monthPane(withAddButton: true) { monthContent(.day) }
                }
            }
        }
        .background(theme.screenBackground)
    }

    /// One side of a folded Month, scrolling on its own.
    private func monthPane<Content: View>(
        withAddButton: Bool = false,
        @ViewBuilder content: () -> Content
    ) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content()
            }
            .frame(maxWidth: 680, alignment: .leading)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .themedText()
        .scrollIndicators(.hidden)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .safeAreaInset(edge: .bottom, alignment: .trailing, spacing: 0) {
            if withAddButton {
                addItemButton
                    .padding(.trailing, 20)
                    .padding(.bottom, 12)
            }
        }
    }
}
