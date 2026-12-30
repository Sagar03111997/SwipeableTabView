#if canImport(UIKit)
import UIKit

/// Displays child view controllers in horizontally swipeable pages with
/// a separately scrollable tab bar.
@MainActor
public final class SwipeableTabViewController: UIViewController, UIScrollViewDelegate {
    public struct Tab {
        public let title: String
        public let viewController: UIViewController

        public init(_ title: String, viewController: UIViewController) {
            self.title = title
            self.viewController = viewController
        }
    }

    public struct Appearance {
        public var selectedColor: UIColor
        public var normalColor: UIColor
        public var indicatorColor: UIColor
        public var backgroundColor: UIColor
        public var indicatorHeight: CGFloat
        public var tabSpacing: CGFloat
        public var horizontalPadding: CGFloat

        public init(
            selectedColor: UIColor = .systemBlue,
            normalColor: UIColor = .secondaryLabel,
            indicatorColor: UIColor = .systemBlue,
            backgroundColor: UIColor = .systemBackground,
            indicatorHeight: CGFloat = 3,
            tabSpacing: CGFloat = 8,
            horizontalPadding: CGFloat = 16
        ) {
            self.selectedColor = selectedColor
            self.normalColor = normalColor
            self.indicatorColor = indicatorColor
            self.backgroundColor = backgroundColor
            self.indicatorHeight = max(0, indicatorHeight)
            self.tabSpacing = max(0, tabSpacing)
            self.horizontalPadding = max(0, horizontalPadding)
        }
    }

    public let tabs: [Tab]
    public let appearance: Appearance
    public var selectedIndex: Int? { selection.index }
    /// Invoked once per changed selection, whether selected by tapping,
    /// swiping or calling selectTab. No initial callback is sent.
    public var onSelectionChanged: ((Int) -> Void)?

    private var selection: TabSelection
    private var buttons: [UIButton] = []
    private var indicators: [UIView] = []
    private let tabScroll = UIScrollView()
    private let tabStack = UIStackView()
    private let pageScroll = UIScrollView()
    private let pageStack = UIStackView()
    private var lastPageWidth: CGFloat = 0

    /// Each tab must contain a distinct, unattached child view controller.
    public init(tabs: [Tab], initialIndex: Int = 0, appearance: Appearance = .init()) {
        precondition(Set(tabs.map { ObjectIdentifier($0.viewController) }).count == tabs.count,
                     "Each tab must use a distinct view controller.")
        precondition(tabs.allSatisfy { $0.viewController.parent == nil },
                     "Tab view controllers must not have another parent.")
        self.tabs = tabs
        self.appearance = appearance
        self.selection = TabSelection(count: tabs.count, initialIndex: initialIndex)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable, message: "Use init(tabs:initialIndex:appearance:) instead.")
    public required init?(coder: NSCoder) { fatalError("Storyboard construction is unsupported.") }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = appearance.backgroundColor
        configureLayout()
        addTabsAndPages()
        renderSelection()
    }

    public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let width = pageScroll.bounds.width
        guard width > 0, width != lastPageWidth else { return }
        lastPageWidth = width
        // Rotation and split-view resizing should keep the current page.
        positionSelectedPage(animated: false)
        revealSelectedTab(animated: false)
    }

    /// Selects a valid tab, including before the view is loaded.
    /// Returns false for an invalid index. Re-selecting does not fire the callback.
    @discardableResult
    public func selectTab(at index: Int, animated: Bool = true) -> Bool {
        guard tabs.indices.contains(index) else { return false }
        let changed = selection.select(index)
        if isViewLoaded {
            view.layoutIfNeeded()
            renderSelection()
            positionSelectedPage(animated: animated)
            revealSelectedTab(animated: animated)
        }
        if changed { onSelectionChanged?(index) }
        return true
    }

    private func configureLayout() {
        let column = UIStackView(arrangedSubviews: [tabScroll, pageScroll])
        column.axis = .vertical
        column.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(column)

        tabScroll.showsHorizontalScrollIndicator = false
        tabScroll.contentInsetAdjustmentBehavior = .never
        tabScroll.semanticContentAttribute = .forceLeftToRight
        tabStack.axis = .horizontal
        tabStack.alignment = .fill
        tabStack.spacing = appearance.tabSpacing
        tabStack.isLayoutMarginsRelativeArrangement = true
        tabStack.directionalLayoutMargins = NSDirectionalEdgeInsets(
            top: 0, leading: appearance.horizontalPadding,
            bottom: 0, trailing: appearance.horizontalPadding
        )
        tabStack.translatesAutoresizingMaskIntoConstraints = false
        tabScroll.addSubview(tabStack)

        pageScroll.isPagingEnabled = true
        pageScroll.showsHorizontalScrollIndicator = false
        pageScroll.bounces = false
        pageScroll.contentInsetAdjustmentBehavior = .never
        pageScroll.semanticContentAttribute = .forceLeftToRight
        pageScroll.delegate = self
        pageStack.axis = .horizontal
        pageStack.spacing = 0
        pageStack.alignment = .fill
        pageStack.translatesAutoresizingMaskIntoConstraints = false
        pageScroll.addSubview(pageStack)

        NSLayoutConstraint.activate([
            column.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            column.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            column.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            column.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            tabStack.leadingAnchor.constraint(equalTo: tabScroll.contentLayoutGuide.leadingAnchor),
            tabStack.trailingAnchor.constraint(equalTo: tabScroll.contentLayoutGuide.trailingAnchor),
            tabStack.topAnchor.constraint(equalTo: tabScroll.contentLayoutGuide.topAnchor),
            tabStack.bottomAnchor.constraint(equalTo: tabScroll.contentLayoutGuide.bottomAnchor),
            tabStack.heightAnchor.constraint(equalTo: tabScroll.frameLayoutGuide.heightAnchor),

            pageStack.leadingAnchor.constraint(equalTo: pageScroll.contentLayoutGuide.leadingAnchor),
            pageStack.trailingAnchor.constraint(equalTo: pageScroll.contentLayoutGuide.trailingAnchor),
            pageStack.topAnchor.constraint(equalTo: pageScroll.contentLayoutGuide.topAnchor),
            pageStack.bottomAnchor.constraint(equalTo: pageScroll.contentLayoutGuide.bottomAnchor),
            pageStack.heightAnchor.constraint(equalTo: pageScroll.frameLayoutGuide.heightAnchor)
        ])
        // The header height follows its largest button, including Dynamic Type.
        tabScroll.heightAnchor.constraint(equalTo: tabStack.heightAnchor).isActive = true
        tabScroll.setContentHuggingPriority(.required, for: .vertical)
    }

    private func addTabsAndPages() {
        if tabs.isEmpty {
            tabScroll.isHidden = true
            pageStack.widthAnchor.constraint(equalTo: pageScroll.frameLayoutGuide.widthAnchor).isActive = true
            return
        }
        for (index, tab) in tabs.enumerated() {
            let button = UIButton(type: .system)
            button.setTitle(tab.title, for: .normal)
            button.titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
            button.titleLabel?.adjustsFontForContentSizeCategory = true
            button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
            button.tag = index
            button.accessibilityLabel = tab.title
            button.accessibilityIdentifier = "swipeableTab-\(index)"
            button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
            button.setContentCompressionResistancePriority(.required, for: .horizontal)
            button.setContentHuggingPriority(.required, for: .vertical)

            let indicator = UIView()
            indicator.isAccessibilityElement = false
            indicator.layer.cornerRadius = appearance.indicatorHeight / 2
            let item = UIStackView(arrangedSubviews: [button, indicator])
            item.axis = .vertical
            tabStack.addArrangedSubview(item)
            NSLayoutConstraint.activate([
                button.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
                button.widthAnchor.constraint(greaterThanOrEqualToConstant: 44),
                indicator.heightAnchor.constraint(equalToConstant: appearance.indicatorHeight)
            ])
            buttons.append(button)
            indicators.append(indicator)

            addChild(tab.viewController)
            let page = tab.viewController.view!
            page.translatesAutoresizingMaskIntoConstraints = false
            pageStack.addArrangedSubview(page)
            page.widthAnchor.constraint(equalTo: pageScroll.frameLayoutGuide.widthAnchor).isActive = true
            tab.viewController.didMove(toParent: self)
        }
    }

    @objc private func tabTapped(_ sender: UIButton) {
        selectTab(at: sender.tag)
    }

    private func renderSelection() {
        for index in buttons.indices {
            let active = index == selectedIndex
            buttons[index].setTitleColor(active ? appearance.selectedColor : appearance.normalColor, for: .normal)
            indicators[index].backgroundColor = active ? appearance.indicatorColor : .clear
            if active {
                buttons[index].accessibilityTraits.insert(.selected)
            } else {
                buttons[index].accessibilityTraits.remove(.selected)
            }
            // Do not let VoiceOver focus off-screen page contents.
            tabs[index].viewController.view.accessibilityElementsHidden = !active
        }
    }

    private func positionSelectedPage(animated: Bool) {
        guard let index = selectedIndex, pageScroll.bounds.width > 0 else { return }
        pageScroll.setContentOffset(
            CGPoint(x: CGFloat(index) * pageScroll.bounds.width, y: 0),
            animated: animated && !UIAccessibility.isReduceMotionEnabled
        )
    }

    private func revealSelectedTab(animated: Bool) {
        guard let index = selectedIndex, buttons.indices.contains(index) else { return }
        let rect = buttons[index].convert(buttons[index].bounds, to: tabScroll).insetBy(dx: -4, dy: 0)
        tabScroll.scrollRectToVisible(rect, animated: animated && !UIAccessibility.isReduceMotionEnabled)
    }

    private func settlePage() {
        guard let index = selection.nearestIndex(
            offset: Double(pageScroll.contentOffset.x), pageWidth: Double(pageScroll.bounds.width)
        ) else { return }
        let changed = selection.select(index)
        renderSelection()
        revealSelectedTab(animated: true)
        if changed { onSelectionChanged?(index) }
    }

    public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if scrollView === pageScroll { settlePage() }
    }

    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if scrollView === pageScroll && !decelerate { settlePage() }
    }

    public func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        if scrollView === pageScroll { settlePage() }
    }
}
#endif
