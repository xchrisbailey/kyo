import SwiftUI

struct EventDetailSheet: View {
    let detail: PresentedEventDetail

    var body: some View {
        EventDetailHost(viewController: detail.viewController)
            .ignoresSafeArea()
    }
}
