import Bedrock
import SwiftUI

/// The scroll view each tab shows its content in, with the Add button floating over its bottom
/// trailing corner, clear of the tab bar or sidebar wherever iOS puts it. The tab opens at its top
/// each time it's shown, except that + → Task from Month lands Today on the task draft.
struct MainScroll<Content: View>: View {
    @Environment(\.theme) private var theme
    /// The width class the scroll view last measured. Views read this, not the raw width, so a
    /// resize, fold or rotation re-evaluates Today only when the class changes.
    @State private var width = MainScrollWidth.regular
    let tab: MainView
    let selection: MainView
    let addItemButton: AddItemButton
    /// Today only: TodayView's size class, read above the tab view as it was before the split, so
    /// two columns turn on exactly when they did.
    var horizontalSizeClass: UserInterfaceSizeClass?
    /// Today only: whether the task draft row is showing, so a new draft scrolls into view.
    var isShowingTaskDraft = false
    /// Today only: takes a pending reveal of the task draft as Today is shown again, returning
    /// whether there was one to scroll to.
    var takeTaskDraftReveal: () -> Bool = { false }
    /// The content, given the scroll proxy and whether there's room for two columns.
    @ViewBuilder let content: (ScrollViewProxy, Bool) -> Content

    var body: some View {
        ScrollViewReader { scrollProxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    content(scrollProxy, showsTwoColumns)
                }
                .frame(maxWidth: tab == .today && showsTwoColumns ? 1120 : 680, alignment: .leading)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, width.horizontalPadding)
                .padding(.top, Space.s3)
                .padding(.bottom, Space.s6)
                .id("main-top")
            }
            .themedText()
            .background(theme.screenBackground)
            .scrollIndicators(.hidden)
            // The tab bar stays under the keyboard, so dragging the content down puts the keyboard away.
            .scrollDismissesKeyboard(.interactively)
            // Content fades softly under the tab bar. At the top it gets the firmer edge, so text
            // scrolled under the status bar stays out from behind it. On iPhone Duo's outer display that
            // status bar is a tall cluster of time, signal and battery.
            .scrollEdgeEffectStyle(.soft, for: .bottom)
            .scrollEdgeEffectStyle(.hard, for: .top)
            .safeAreaInset(edge: .bottom, alignment: .trailing, spacing: 0) {
                addItemButton
                    .padding(.trailing, width.horizontalPadding)
                    .padding(.bottom, Space.s3)
            }
            // The width inside the side safe areas, as the GeometryReader this replaced measured it, so
            // the bands switch at the same widths in landscape.
            .onGeometryChange(for: MainScrollWidth.self) { geometry in
                MainScrollWidth(geometry.size.width - geometry.safeAreaInsets.leading - geometry.safeAreaInsets.trailing)
            } action: { width = $0 }
            .onChange(of: isShowingTaskDraft) { _, isShowing in
                guard tab == .today, isShowing else { return }
                withAnimation { scrollProxy.scrollTo("task-draft", anchor: .center) }
            }
            .onChange(of: selection) { _, shown in
                guard shown == tab else { return }
                // + → Task from Month comes back to a draft row that may not appear again by itself.
                if tab == .today, takeTaskDraftReveal() {
                    withAnimation { scrollProxy.scrollTo("task-draft", anchor: .center) }
                } else {
                    scrollProxy.scrollTo("main-top", anchor: .top)
                }
            }
        }
    }

    /// Two columns once Today has a regular width and room for two readable columns.
    private var showsTwoColumns: Bool {
        horizontalSizeClass == .regular && width == .twoColumn
    }
}
