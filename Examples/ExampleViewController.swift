import UIKit
import SwipeableTabView

/// Add this file to an iOS app target that imports the package.
@MainActor
final class ExampleViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        func page(_ title: String, color: UIColor) -> UIViewController {
            let controller = UIViewController()
            controller.view.backgroundColor = color
            let label = UILabel()
            label.text = title
            label.font = .preferredFont(forTextStyle: .title1)
            label.adjustsFontForContentSizeCategory = true
            label.translatesAutoresizingMaskIntoConstraints = false
            controller.view.addSubview(label)
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: controller.view.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: controller.view.centerYAnchor)
            ])
            return controller
        }
        let tabs = SwipeableTabViewController(
            tabs: [
                .init("Explore", viewController: page("Explore", color: .systemBackground)),
                .init("Favorites", viewController: page("Favorites", color: .secondarySystemBackground)),
                .init("Recently Viewed", viewController: page("Recently Viewed", color: .systemBackground))
            ],
            appearance: .init(selectedColor: .systemIndigo, indicatorColor: .systemIndigo)
        )
        addChild(tabs)
        tabs.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tabs.view)
        NSLayoutConstraint.activate([
            tabs.view.topAnchor.constraint(equalTo: view.topAnchor),
            tabs.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tabs.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tabs.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        tabs.didMove(toParent: self)
    }
}
