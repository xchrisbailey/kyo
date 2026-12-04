import SwiftUI

/// Hosts the view controller that shows an event's details, with a Done button of its own.
struct EventDetailHost: UIViewControllerRepresentable {
    let viewController: UIViewController

    func makeUIViewController(context: Context) -> UIViewController { viewController }
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
